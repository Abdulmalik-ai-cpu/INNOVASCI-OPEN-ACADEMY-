-- Migration 0012: Finance completion (SM-F)
-- InnovaSci Open Academy
-- Completes the SM-F money system: Paystack-shaped webhook payloads, the fixed
-- USD quote rate, repeat-fee invoices, the course build fee in run costs and the
-- finance reports that SM-H consumes.

-- ============================================================
-- PAYSTACK WEBHOOK PAYLOADS
-- ============================================================
CREATE OR REPLACE FUNCTION finance.safe_event_payload(p_payload jsonb)
RETURNS jsonb
LANGUAGE sql
IMMUTABLE
SET search_path = ''
AS $$
  SELECT jsonb_strip_nulls(jsonb_build_object(
    'event', p_payload ->> 'event',
    'reference', COALESCE(p_payload ->> 'reference', p_payload -> 'data' ->> 'reference'),
    'amount', COALESCE(p_payload -> 'amount', p_payload -> 'data' -> 'amount'),
    'currency', COALESCE(p_payload ->> 'currency', p_payload -> 'data' ->> 'currency'),
    'status', COALESCE(p_payload ->> 'status', p_payload -> 'data' ->> 'status'),
    'channel', COALESCE(p_payload ->> 'channel', p_payload -> 'data' ->> 'channel'),
    'paid_at', COALESCE(p_payload ->> 'paid_at', p_payload -> 'data' ->> 'paid_at')
  ));
$$;

CREATE OR REPLACE FUNCTION finance.process_payment_event(
  p_event_id text,
  p_gateway text,
  p_signature_ok boolean,
  p_payload jsonb
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_reference text;
  v_payment finance.payments;
  v_status text;
  v_data jsonb;
  v_amount bigint;
  v_currency char(3);
BEGIN
  IF auth.uid() IS NOT NULL AND NOT finance.is_finance_officer() THEN
    RAISE EXCEPTION 'Only the gateway or the Finance Officer processes a payment event'
      USING ERRCODE = 'insufficient_privilege';
  END IF;

  IF EXISTS (SELECT 1 FROM finance.payment_events WHERE event_id = p_event_id) THEN
    RETURN 'duplicate';
  END IF;

  INSERT INTO finance.payment_events (gateway, event_id, signature_ok, payload, processed_at)
  VALUES (p_gateway, p_event_id, p_signature_ok, finance.safe_event_payload(p_payload), now());

  IF NOT p_signature_ok THEN
    UPDATE finance.payment_events SET outcome = 'rejected_bad_signature' WHERE event_id = p_event_id;
    RETURN 'rejected';
  END IF;

  v_data := COALESCE(p_payload -> 'data', p_payload);
  v_reference := COALESCE(v_data ->> 'reference', p_payload ->> 'reference');
  v_status := lower(COALESCE(v_data ->> 'status', p_payload ->> 'status', 'success'));

  SELECT * INTO v_payment FROM finance.payments
  WHERE gateway_ref = v_reference OR id::text = v_reference
  FOR UPDATE;

  IF NOT FOUND THEN
    UPDATE finance.payment_events SET outcome = 'unknown_reference' WHERE event_id = p_event_id;
    RETURN 'unknown_reference';
  END IF;

  IF v_payment.status = 'confirmed' THEN
    UPDATE finance.payment_events SET outcome = 'already_processed' WHERE event_id = p_event_id;
    RETURN 'already_processed';
  END IF;

  IF v_status NOT IN ('success', 'successful', 'confirmed') THEN
    UPDATE finance.payments SET status = 'failed', failed_at = now() WHERE id = v_payment.id;
    UPDATE finance.payment_events SET outcome = 'failed' WHERE event_id = p_event_id;
    RETURN 'failed';
  END IF;

  v_amount := NULLIF(v_data ->> 'amount', '')::bigint;
  v_currency := NULLIF(upper(v_data ->> 'currency'), '')::char(3);
  IF v_amount IS NULL OR v_currency IS NULL THEN
    UPDATE finance.payment_events SET outcome = 'invalid_payload' WHERE event_id = p_event_id;
    RETURN 'invalid_payload';
  END IF;

  IF v_amount <> v_payment.amount_minor THEN
    UPDATE finance.payment_events SET outcome = 'amount_mismatch' WHERE event_id = p_event_id;
    RETURN 'amount_mismatch';
  END IF;

  IF v_currency <> v_payment.currency THEN
    UPDATE finance.payment_events SET outcome = 'currency_mismatch' WHERE event_id = p_event_id;
    RETURN 'currency_mismatch';
  END IF;

  PERFORM finance.confirm_payment(
    v_payment.id,
    v_reference,
    v_amount,
    v_currency,
    NULL
  );

  UPDATE finance.payment_events SET outcome = 'confirmed' WHERE event_id = p_event_id;
  RETURN 'confirmed';
END;
$$;

-- ============================================================
-- QUOTES: FIXED USD FX AND REPEAT FEES
-- ============================================================
CREATE OR REPLACE FUNCTION finance.quote(
  p_person_id uuid,
  p_application_id uuid DEFAULT NULL,
  p_level academic.level DEFAULT 'beginner',
  p_promo_code text DEFAULT NULL,
  p_sponsor_seat_id uuid DEFAULT NULL,
  p_currency char(3) DEFAULT 'NGN',
  p_fx_rate numeric DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_currency char(3) := upper(p_currency);
  v_family_id uuid;
  v_domain_id uuid;
  v_intake_id uuid;
  v_programme_id uuid;
  v_country char(2);
  v_fee_ngn uuid;
  v_fee uuid;
  v_fee_row finance.fee_lines;
  v_base bigint;
  v_fixed_usd boolean := false;
  v_repeat boolean := false;
  v_repeat_pct int := finance.setting_int('finance.repeat.fee_pct', 50);
  v_fx numeric;
  v_pair text := 'USD/NGN';
  v_indicative boolean := false;
  v_scholarship bigint := 0;
  v_promo bigint := 0;
  v_referral bigint := 0;
  v_sponsor bigint := 0;
  v_tax bigint := 0;
  v_tax_rule finance.tax_rules;
  v_total bigint;
  v_promo_row finance.promo_codes;
  v_credit record;
  v_award bigint;
  v_quote_id uuid;
  v_expiry_hours int := finance.setting_int('finance.quote.expiry_hours', 24);
  v_lines jsonb;
BEGIN
  IF auth.uid() IS NOT NULL AND auth.uid() <> p_person_id AND NOT (
    finance.is_finance_officer() OR core.has_role('AdmissionOfficer') OR core.has_role('SystemAdmin')
  ) THEN
    RAISE EXCEPTION 'A quote is requested only for yourself or by Finance'
      USING ERRCODE = 'insufficient_privilege';
  END IF;

  IF p_fx_rate IS NOT NULL AND auth.uid() IS NOT NULL
     AND NOT (finance.is_finance_officer() OR core.has_role('SystemAdmin')) THEN
    RAISE EXCEPTION 'Only the Finance Officer sets the exchange rate'
      USING ERRCODE = 'insufficient_privilege';
  END IF;

  IF p_application_id IS NOT NULL THEN
    SELECT a.family_id, f.domain_id, r.intake_id, c.programme_id, a.country_code
    INTO v_family_id, v_domain_id, v_intake_id, v_programme_id, v_country
    FROM admissions.applications a
    JOIN org.programme_families f ON f.id = a.family_id
    JOIN academic.level_runs r ON r.id = a.level_run_id
    JOIN academic.cohorts c ON c.id = r.cohort_id
    WHERE a.id = p_application_id;
  END IF;

  v_fee_ngn := finance.fee_line_for(p_level, 'NGN', v_family_id, v_domain_id, v_intake_id, v_programme_id);
  IF v_fee_ngn IS NULL THEN
    RAISE EXCEPTION 'No NGN fee line is set for %', p_level
      USING ERRCODE = 'no_data_found';
  END IF;
  SELECT * INTO v_fee_row FROM finance.fee_lines WHERE id = v_fee_ngn;

  IF v_currency = 'NGN' THEN
    v_fee := v_fee_ngn;
    v_base := v_fee_row.amount_minor;
    v_fx := 1;
    v_pair := 'NGN/NGN';
  ELSIF v_currency = 'USD' THEN
    v_fee := finance.fee_line_for(p_level, 'USD', v_family_id, v_domain_id, v_intake_id, v_programme_id);
    IF v_fee IS NOT NULL THEN
      SELECT * INTO v_fee_row FROM finance.fee_lines WHERE id = v_fee;
      v_base := v_fee_row.amount_minor;
      v_fx := COALESCE(p_fx_rate, finance.fx_rate('USD/NGN'));
      IF v_fx IS NULL OR v_fx <= 0 THEN
        RAISE EXCEPTION 'No USD/NGN exchange rate is set' USING ERRCODE = 'no_data_found';
      END IF;
      v_pair := 'USD/NGN';
      v_fixed_usd := true;
    ELSE
      v_fx := COALESCE(p_fx_rate, finance.fx_rate('USD/NGN'));
      IF v_fx IS NULL OR v_fx <= 0 THEN
        RAISE EXCEPTION 'No USD/NGN exchange rate is set' USING ERRCODE = 'no_data_found';
      END IF;
      v_base := round(v_fee_row.amount_minor / v_fx)::bigint;
      v_pair := 'USD/NGN';
    END IF;
  ELSE
    v_fx := COALESCE(p_fx_rate, finance.fx_rate('USD/NGN'));
    IF v_fx IS NULL OR v_fx <= 0 THEN
      RAISE EXCEPTION 'An indicative quote needs an exchange rate' USING ERRCODE = 'no_data_found';
    END IF;
    v_base := round(v_fee_row.amount_minor / v_fx)::bigint;
    v_pair := v_currency || '/NGN';
    v_indicative := true;
  END IF;

  -- A repeat of a failed level pays the repeat fee percentage of the level fee.
  IF p_application_id IS NOT NULL AND EXISTS (
    SELECT 1 FROM academic.student_level_progress slp
    WHERE slp.student_id = p_person_id
      AND slp.programme_id = v_programme_id
      AND slp.level = p_level
      AND slp.result = 'failed'
  ) THEN
    v_repeat := true;
    v_base := round(v_base * v_repeat_pct / 100)::bigint;
  END IF;

  -- Scholarships reduce the price. Awards are held in NGN.
  SELECT COALESCE(SUM(a.amount_minor), 0) INTO v_award
  FROM finance.awards a
  WHERE a.person_id = p_person_id
    AND a.status IN ('pending_ratification', 'ratified')
    AND (a.programme_id IS NULL OR a.programme_id = v_programme_id)
    AND (a.intake_id IS NULL OR a.intake_id = v_intake_id)
    AND (a.level IS NULL OR a.level = p_level);
  IF v_award > 0 THEN
    v_scholarship := CASE WHEN v_currency = 'NGN' THEN v_award
                          ELSE round(v_award / v_fx)::bigint END;
  END IF;

  IF p_promo_code IS NOT NULL AND p_promo_code <> '' THEN
    SELECT * INTO v_promo_row
    FROM finance.active_promo(p_promo_code, v_family_id, v_domain_id, v_intake_id, p_level);

    IF FOUND THEN
      IF v_promo_row.kind = 'percent' THEN
        v_promo := round(v_base * v_promo_row.percent / 100)::bigint;
      ELSE
        v_promo := CASE WHEN v_currency = 'NGN' THEN v_promo_row.amount_minor
                        ELSE round(v_promo_row.amount_minor / v_fx)::bigint END;
      END IF;
    END IF;
  END IF;

  -- A referral credit never stacks with a promotion on one invoice.
  IF v_promo = 0 THEN
    FOR v_credit IN
      SELECT c.id, c.amount_minor - c.applied_minor AS available
      FROM finance.credits c
      WHERE c.holder_id = p_person_id
        AND c.kind = 'referral'
        AND c.status = 'issued'
        AND (c.expires_on IS NULL OR c.expires_on >= CURRENT_DATE)
        AND c.amount_minor > c.applied_minor
      ORDER BY c.created_at
    LOOP
      v_referral := v_referral + v_credit.available;
    END LOOP;
    IF v_currency <> 'NGN' AND v_referral > 0 THEN
      v_referral := round(v_referral / v_fx)::bigint;
    END IF;
  END IF;

  -- Promotions and scholarships together never exceed the fee.
  IF v_scholarship + v_promo > v_base THEN
    v_promo := GREATEST(v_base - v_scholarship, 0);
    v_scholarship := v_base - v_promo;
  END IF;

  -- A referral credit covers only what scholarship and promotion leave.
  v_referral := LEAST(v_referral, GREATEST(v_base - v_scholarship - v_promo, 0));

  -- A sponsor seat covers what is left after scholarship and promotion.
  IF p_sponsor_seat_id IS NOT NULL THEN
    IF NOT EXISTS (
      SELECT 1 FROM admissions.sponsor_seats s
      WHERE s.id = p_sponsor_seat_id AND s.status IN ('open', 'paid')
    ) THEN
      RAISE EXCEPTION 'Sponsor seat % is not available', p_sponsor_seat_id
        USING ERRCODE = 'check_violation';
    END IF;
    IF auth.uid() IS NOT NULL AND auth.uid() = p_person_id AND NOT EXISTS (
      SELECT 1 FROM admissions.sponsor_nominations n
      WHERE n.sponsor_seat_id = p_sponsor_seat_id
        AND n.nominee_user_id = p_person_id
        AND n.status = 'accepted'
    ) THEN
      RAISE EXCEPTION 'A sponsor seat covers only its accepted nominee'
        USING ERRCODE = 'insufficient_privilege';
    END IF;
    v_sponsor := GREATEST(v_base - v_scholarship - v_promo - v_referral, 0);
  END IF;

  SELECT * INTO v_tax_rule
  FROM finance.tax_rules tr
  WHERE tr.fee_line_id = v_fee
    AND tr.effective_from <= now()
    AND tr.jurisdiction = COALESCE(v_country, 'NG')
  ORDER BY tr.effective_from DESC
  LIMIT 1;

  IF FOUND THEN
    IF v_tax_rule.inclusive THEN
      v_tax := round(GREATEST(v_base - v_scholarship - v_promo, 0) * v_tax_rule.rate / (100 + v_tax_rule.rate))::bigint;
    ELSE
      v_tax := round(GREATEST(v_base - v_scholarship - v_promo - v_referral - v_sponsor, 0) * v_tax_rule.rate / 100)::bigint;
    END IF;
  END IF;

  v_total := GREATEST(v_base - v_scholarship - v_promo - v_referral - v_sponsor + (
    CASE WHEN v_tax_rule.inclusive THEN 0 ELSE v_tax END
  ), 0);

  v_lines := jsonb_build_object(
    'fee_line_id', v_fee,
    'fee_version', v_fee_row.version,
    'fee_amount_minor', v_fee_row.amount_minor,
    'currency', v_currency,
    'fx_pair', v_pair,
    'fx_rate', v_fx,
    'fixed_usd', v_fixed_usd,
    'repeat', v_repeat,
    'repeat_fee_pct', CASE WHEN v_repeat THEN v_repeat_pct ELSE NULL END,
    'base_minor', v_base,
    'scholarship_minor', v_scholarship,
    'promotion_minor', v_promo,
    'promo_code', CASE WHEN v_promo > 0 THEN upper(p_promo_code) ELSE NULL END,
    'referral_minor', v_referral,
    'sponsor_minor', v_sponsor,
    'tax_minor', v_tax,
    'tax_inclusive', COALESCE(v_tax_rule.inclusive, false),
    'tax_rate', COALESCE(v_tax_rule.rate, 0),
    'total_minor', v_total,
    'indicative', v_indicative
  );

  INSERT INTO finance.quotes (
    person_id, application_id, level, fee_line_id, currency, base_minor,
    scholarship_minor, sponsor_minor, referral_minor, promo_minor, tax_minor,
    total_minor, fx_rate, fx_pair, indicative, lines, expires_at, created_by
  ) VALUES (
    p_person_id, p_application_id, p_level, v_fee, v_currency, v_base,
    v_scholarship, v_sponsor, v_referral, v_promo, v_tax,
    v_total, v_fx, v_pair, v_indicative, v_lines,
    now() + make_interval(hours => v_expiry_hours), auth.uid()
  ) RETURNING id INTO v_quote_id;

  PERFORM core.audit('QUOTE_CREATED', 'finance.quotes', v_quote_id, NULL,
    jsonb_build_object('person_id', p_person_id, 'level', p_level,
                       'currency', v_currency, 'total_minor', v_total));

  RETURN v_quote_id;
END;
$$;

-- ============================================================
-- COST REGISTER: COURSE BUILD FEE
-- ============================================================
CREATE OR REPLACE FUNCTION finance.compute_run_cost(p_run_id uuid)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_students int;
  v_total bigint := 0;
  v_row record;
  v_amount bigint;
  v_section_students int;
  v_premium numeric;
  v_course record;
BEGIN
  IF auth.uid() IS NOT NULL AND NOT (
    finance.is_finance_officer() OR core.has_role('AcademicDirector')
  ) THEN
    RAISE EXCEPTION 'Only Finance or the Academic Director computes a run cost'
      USING ERRCODE = 'insufficient_privilege';
  END IF;

  SELECT COUNT(*) INTO v_students
  FROM academic.student_level_progress
  WHERE level_run_id = p_run_id AND access IN ('fee_cleared', 'full');

  -- approved: recomputing a run cost replaces the previous computation
  DELETE FROM finance.run_costs WHERE level_run_id = p_run_id;

  FOR v_row IN
    SELECT a.user_id, a.role::text AS role, a.course_id,
           COUNT(DISTINCT a.section_id) AS sections,
           MAX(a.premium_pct) AS premium_pct
    FROM delivery.assignments a
    WHERE a.level_run_id = p_run_id
      AND a.status IN ('accepted', 'confirmed')
    GROUP BY a.user_id, a.role, a.course_id
  LOOP
    IF v_row.role = 'instructor' THEN
      v_amount := finance.rate_for('instructor', v_students, v_row.sections::int, v_students < 8, v_row.premium_pct);
      v_total := v_total + v_amount;
      INSERT INTO finance.run_costs (level_run_id, user_id, role, item, amount_minor, detail)
      VALUES (p_run_id, v_row.user_id, 'instructor', 'course_delivery', v_amount,
              jsonb_build_object('course_id', v_row.course_id, 'students', v_students,
                                 'sections', v_row.sections, 'premium_pct', v_row.premium_pct));
    ELSIF v_row.role = 'mentor' THEN
      SELECT COUNT(*) INTO v_section_students
      FROM academic.student_level_progress slp
      JOIN delivery.assignments a ON a.section_id = slp.section_id
      WHERE a.level_run_id = p_run_id AND a.user_id = v_row.user_id
        AND slp.access IN ('fee_cleared', 'full');
      v_amount := finance.rate_for('mentor', v_section_students, 1, false, v_row.premium_pct);
      v_total := v_total + v_amount;
      INSERT INTO finance.run_costs (level_run_id, user_id, role, item, amount_minor, detail)
      VALUES (p_run_id, v_row.user_id, 'mentor', 'section_mentoring', v_amount,
              jsonb_build_object('course_id', v_row.course_id, 'students', v_section_students));
    END IF;
  END LOOP;

  -- The build fee is paid once per course, with the first completed run's pay.
  FOR v_course IN
    SELECT c.id AS course_id, c.owner_id
    FROM delivery.courses c
    WHERE EXISTS (
      SELECT 1 FROM delivery.assignments a
      WHERE a.level_run_id = p_run_id AND a.course_id = c.id
        AND a.role = 'instructor' AND a.status IN ('accepted', 'confirmed')
    )
  LOOP
    IF EXISTS (
      SELECT 1 FROM assessment.level_results
      WHERE level_run_id = p_run_id AND final_at IS NOT NULL
    ) AND NOT EXISTS (
      SELECT 1
      FROM delivery.assignments prior_a
      JOIN assessment.level_results prior_lr ON prior_lr.level_run_id = prior_a.level_run_id
      WHERE prior_a.course_id = v_course.course_id
        AND prior_a.level_run_id <> p_run_id
        AND prior_lr.final_at IS NOT NULL
    ) THEN
      v_amount := finance.rate_for('build_fee', 0);
      INSERT INTO finance.run_costs (level_run_id, user_id, role, item, amount_minor, detail)
      VALUES (p_run_id, v_course.owner_id, 'instructor', 'build_fee', v_amount,
              jsonb_build_object('course_id', v_course.course_id, 'first_run', true));
      v_total := v_total + v_amount;
    END IF;
  END LOOP;

  FOR v_row IN
    SELECT a.user_id, COUNT(*) AS projects
    FROM delivery.assignments a
    WHERE a.level_run_id = p_run_id AND a.role = 'marker'
      AND a.status IN ('accepted', 'confirmed')
    GROUP BY a.user_id
  LOOP
    v_amount := finance.rate_for('marker', v_row.projects::int);
    v_total := v_total + v_amount;
    INSERT INTO finance.run_costs (level_run_id, user_id, role, item, amount_minor, detail)
    VALUES (p_run_id, v_row.user_id, 'marker', 'project_marking', v_amount,
            jsonb_build_object('projects', v_row.projects));
  END LOOP;

  FOR v_row IN
    SELECT ma.moderator_id AS user_id, COUNT(ms.id) AS remarks
    FROM assessment.moderator_assignments ma
    LEFT JOIN assessment.moderation_samples ms
      ON ms.level_run_id = ma.level_run_id AND ms.section_id = ma.section_id
    WHERE ma.level_run_id = p_run_id
    GROUP BY ma.moderator_id
  LOOP
    v_amount := finance.rate_for('moderator', v_row.remarks::int);
    v_total := v_total + v_amount;
    INSERT INTO finance.run_costs (level_run_id, user_id, role, item, amount_minor, detail)
    VALUES (p_run_id, v_row.user_id, 'moderator', 'blind_remark', v_amount,
            jsonb_build_object('remarks', v_row.remarks));
  END LOOP;

  RETURN v_total;
END;
$$;

-- ============================================================
-- REPEAT FEES
-- ============================================================
CREATE OR REPLACE FUNCTION finance.issue_repeat_invoice(
  p_application_id uuid,
  p_level academic.level,
  p_due_on date DEFAULT CURRENT_DATE
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_app admissions.applications;
  v_enrol admissions.enrolments;
  v_existing uuid;
  v_quote uuid;
  v_invoice uuid;
  v_credit record;
BEGIN
  IF auth.uid() IS NOT NULL AND NOT finance.is_finance_officer() THEN
    RAISE EXCEPTION 'Only the Finance Officer issues a repeat invoice'
      USING ERRCODE = 'insufficient_privilege';
  END IF;

  SELECT * INTO v_app FROM admissions.applications WHERE id = p_application_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Application % not found', p_application_id;
  END IF;

  SELECT * INTO v_enrol FROM admissions.enrolments WHERE application_id = p_application_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'The repeat application has no enrolment'
      USING ERRCODE = 'check_violation';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM academic.student_level_progress slp
    WHERE slp.student_id = v_app.applicant_id
      AND slp.programme_id = v_enrol.programme_id
      AND slp.level = p_level
      AND slp.result = 'failed'
  ) THEN
    RAISE EXCEPTION 'A repeat fee needs a failed attempt at this level'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_repeat_failed';
  END IF;

  SELECT id INTO v_existing
  FROM finance.invoices
  WHERE application_id = p_application_id
    AND level = p_level
    AND instalment_no = 1
    AND lines_snapshot ->> 'repeat' = 'true'
  LIMIT 1;

  IF v_existing IS NOT NULL THEN
    RETURN v_existing;
  END IF;

  IF EXISTS (
    SELECT 1 FROM finance.invoices
    WHERE application_id = p_application_id
      AND level = p_level
      AND instalment_no = 1
  ) THEN
    RAISE EXCEPTION 'The repeat application already has an invoice for this level'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_repeat_existing_invoice';
  END IF;

  v_quote := finance.quote(
    v_app.applicant_id, p_application_id, p_level, NULL, NULL, 'NGN', NULL
  );
  v_invoice := finance._issue_invoice(v_quote, 1, p_due_on);

  IF (SELECT total_minor FROM finance.invoices WHERE id = v_invoice) = 0 THEN
    UPDATE finance.invoices SET status = 'paid', amount_paid_minor = 0 WHERE id = v_invoice;
    PERFORM finance._on_invoice_paid(v_invoice);
  END IF;

  FOR v_credit IN
    SELECT id
    FROM finance.credits
    WHERE holder_id = v_app.applicant_id
      AND kind = 'provisional_prepay'
      AND status = 'issued'
      AND currency = 'NGN'
      AND (expires_on IS NULL OR expires_on >= CURRENT_DATE)
      AND amount_minor > applied_minor
    ORDER BY created_at
  LOOP
    PERFORM finance.apply_credit(v_invoice, v_credit.id);
  END LOOP;

  PERFORM core.audit('REPEAT_INVOICE_ISSUED', 'finance.invoices', v_invoice, NULL,
    jsonb_build_object('application_id', p_application_id, 'level', p_level,
                       'quote_id', v_quote));

  RETURN v_invoice;
END;
$$;

-- ============================================================
-- REPORTING VIEWS (SM-F section 10, consumed by SM-H)
-- ============================================================
CREATE OR REPLACE VIEW reporting.finance_revenue_by_intake WITH (security_invoker = true) AS
WITH paid AS (
  SELECT r.intake_id,
         SUM(round(p.amount_minor * COALESCE(p.fx_rate_used, 1)))::bigint AS revenue_minor,
         COUNT(DISTINCT p.id)::int AS payment_count
  FROM finance.payments p
  JOIN finance.invoices i ON i.id = p.invoice_id
  LEFT JOIN admissions.enrolments e ON e.id = i.enrolment_id
  LEFT JOIN admissions.applications a ON a.id = COALESCE(i.application_id, e.application_id)
  JOIN academic.level_runs r ON r.id = COALESCE(e.level_run_id, a.level_run_id)
  WHERE p.status = 'confirmed'
  GROUP BY r.intake_id
), refunded AS (
  SELECT r.intake_id,
         SUM(round(rf.amount_minor * COALESCE(p.fx_rate_used, 1)))::bigint AS refunds_minor
  FROM finance.refunds rf
  JOIN finance.payments p ON p.id = rf.payment_id
  JOIN finance.invoices i ON i.id = p.invoice_id
  LEFT JOIN admissions.enrolments e ON e.id = i.enrolment_id
  LEFT JOIN admissions.applications a ON a.id = COALESCE(i.application_id, e.application_id)
  JOIN academic.level_runs r ON r.id = COALESCE(e.level_run_id, a.level_run_id)
  WHERE rf.executed_at IS NOT NULL
  GROUP BY r.intake_id
)
SELECT i.id AS intake_id,
       i.label AS intake_label,
       i.starts_on,
       COALESCE(p.revenue_minor, 0)::bigint AS revenue_minor,
       COALESCE(r.refunds_minor, 0)::bigint AS refunds_minor,
       (COALESCE(p.revenue_minor, 0) - COALESCE(r.refunds_minor, 0))::bigint AS net_revenue_minor,
       COALESCE(p.payment_count, 0)::int AS payment_count
FROM academic.intakes i
LEFT JOIN paid p ON p.intake_id = i.id
LEFT JOIN refunded r ON r.intake_id = i.id;

CREATE OR REPLACE VIEW reporting.finance_repeat_revenue WITH (security_invoker = true) AS
SELECT r.intake_id,
       i.label AS intake_label,
       COUNT(DISTINCT p.id)::int AS payment_count,
       SUM(round(p.amount_minor * COALESCE(p.fx_rate_used, 1)))::bigint AS revenue_minor
FROM finance.payments p
JOIN finance.invoices inv ON inv.id = p.invoice_id
LEFT JOIN admissions.enrolments e ON e.id = inv.enrolment_id
LEFT JOIN admissions.applications a ON a.id = COALESCE(inv.application_id, e.application_id)
JOIN academic.level_runs r ON r.id = COALESCE(e.level_run_id, a.level_run_id)
JOIN academic.intakes i ON i.id = r.intake_id
WHERE p.status = 'confirmed'
  AND inv.lines_snapshot ->> 'repeat' = 'true'
GROUP BY r.intake_id, i.label;

CREATE OR REPLACE VIEW reporting.finance_refunds_by_basis WITH (security_invoker = true) AS
SELECT rf.basis,
       COUNT(*)::int AS refund_count,
       SUM(round(rf.amount_minor * COALESCE(p.fx_rate_used, 1)))::bigint AS amount_ngn_minor
FROM finance.refunds rf
JOIN finance.payments p ON p.id = rf.payment_id
WHERE rf.executed_at IS NOT NULL
GROUP BY rf.basis;

CREATE OR REPLACE VIEW reporting.finance_credits_outstanding WITH (security_invoker = true) AS
SELECT kind,
       status,
       currency,
       COUNT(*)::int AS credit_count,
       SUM(amount_minor - applied_minor)::bigint AS outstanding_minor
FROM finance.credits
WHERE status IN ('issued', 'applied')
GROUP BY kind, status, currency;

CREATE OR REPLACE VIEW reporting.finance_reconciliation_ageing WITH (security_invoker = true) AS
SELECT CASE
         WHEN age_days <= 2 THEN '0-2 days'
         WHEN age_days <= 7 THEN '3-7 days'
         WHEN age_days <= 30 THEN '8-30 days'
         ELSE 'over 30 days'
       END AS age_bucket,
       status,
       COUNT(*)::int AS item_count,
       SUM(expected_minor)::bigint AS expected_minor,
       SUM(actual_minor)::bigint AS actual_minor
FROM (
  SELECT *, (CURRENT_DATE - created_at::date) AS age_days
  FROM finance.reconciliation_items
) x
GROUP BY age_bucket, status;

CREATE OR REPLACE VIEW reporting.finance_dispute_outcomes WITH (security_invoker = true) AS
SELECT d.status,
       COALESCE(d.outcome, 'pending') AS outcome,
       COUNT(*)::int AS dispute_count,
       SUM(round(p.amount_minor * COALESCE(p.fx_rate_used, 1)))::bigint AS amount_ngn_minor,
       round(AVG(EXTRACT(EPOCH FROM (COALESCE(d.resolved_at, now()) - d.opened_at)) / 86400), 2) AS average_age_days
FROM finance.disputes d
JOIN finance.payments p ON p.id = d.payment_id
GROUP BY d.status, d.outcome;

CREATE OR REPLACE VIEW reporting.finance_scholarship_spend WITH (security_invoker = true) AS
WITH revenue AS (
  SELECT * FROM reporting.finance_revenue_by_intake
), awarded AS (
  SELECT a.intake_id,
         SUM(a.amount_minor)::bigint AS award_minor,
         COUNT(*)::int AS award_count
  FROM finance.awards a
  WHERE a.status IN ('pending_ratification', 'ratified', 'paid')
  GROUP BY a.intake_id
)
SELECT COALESCE(a.intake_id, r.intake_id) AS intake_id,
       COALESCE(r.intake_label, 'Unassigned') AS intake_label,
       COALESCE(a.award_minor, 0)::bigint AS award_minor,
       COALESCE(r.revenue_minor, 0)::bigint AS revenue_minor,
       CASE WHEN COALESCE(r.revenue_minor, 0) > 0
            THEN round(100.0 * COALESCE(a.award_minor, 0) / r.revenue_minor, 2)
            ELSE 0::numeric END AS award_pct_of_revenue,
       COALESCE(a.award_count, 0)::int AS award_count
FROM awarded a
FULL OUTER JOIN revenue r ON r.intake_id = a.intake_id;

CREATE OR REPLACE VIEW reporting.finance_run_cost WITH (security_invoker = true) AS
SELECT rc.level_run_id,
       r.level,
       f.code AS family_code,
       rc.role,
       rc.item,
       COUNT(*)::int AS line_count,
       SUM(rc.amount_minor)::bigint AS amount_minor
FROM finance.run_costs rc
JOIN academic.level_runs r ON r.id = rc.level_run_id
JOIN org.programme_families f ON f.id = r.family_id
GROUP BY rc.level_run_id, r.level, f.code, rc.role, rc.item;

CREATE OR REPLACE VIEW reporting.finance_run_margin WITH (security_invoker = true) AS
WITH revenue AS (
  SELECT e.level_run_id,
         SUM(round(p.amount_minor * COALESCE(p.fx_rate_used, 1)))::bigint AS revenue_minor
  FROM finance.payments p
  JOIN finance.invoices i ON i.id = p.invoice_id
  JOIN admissions.enrolments e ON e.id = i.enrolment_id
  WHERE p.status = 'confirmed'
  GROUP BY e.level_run_id
), cost AS (
  SELECT level_run_id, SUM(amount_minor)::bigint AS direct_cost_minor
  FROM finance.run_costs
  GROUP BY level_run_id
)
SELECT r.id AS level_run_id,
       r.level,
       f.code AS family_code,
       COALESCE(rev.revenue_minor, 0)::bigint AS revenue_minor,
       COALESCE(c.direct_cost_minor, 0)::bigint AS direct_cost_minor,
       (COALESCE(rev.revenue_minor, 0) - COALESCE(c.direct_cost_minor, 0))::bigint AS margin_minor,
       CASE WHEN COALESCE(rev.revenue_minor, 0) > 0
            THEN round(100.0 * (COALESCE(rev.revenue_minor, 0) - COALESCE(c.direct_cost_minor, 0)) / rev.revenue_minor, 2)
            ELSE 0::numeric END AS margin_pct
FROM academic.level_runs r
JOIN org.programme_families f ON f.id = r.family_id
LEFT JOIN revenue rev ON rev.level_run_id = r.id
LEFT JOIN cost c ON c.level_run_id = r.id;

CREATE OR REPLACE VIEW reporting.finance_payout_totals WITH (security_invoker = true) AS
SELECT status,
       COUNT(*)::int AS batch_count,
       SUM(total_minor)::bigint AS total_minor,
       MIN(prepared_at) AS first_prepared_at,
       MAX(paid_at) AS last_paid_at
FROM finance.payout_batches
GROUP BY status;

GRANT SELECT ON ALL TABLES IN SCHEMA reporting TO authenticated, service_role;

CREATE OR REPLACE VIEW api.report_finance_revenue_by_intake WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_revenue_by_intake;
CREATE OR REPLACE VIEW api.report_finance_repeat_revenue WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_repeat_revenue;
CREATE OR REPLACE VIEW api.report_finance_refunds_by_basis WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_refunds_by_basis;
CREATE OR REPLACE VIEW api.report_finance_credits_outstanding WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_credits_outstanding;
CREATE OR REPLACE VIEW api.report_finance_reconciliation_ageing WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_reconciliation_ageing;
CREATE OR REPLACE VIEW api.report_finance_dispute_outcomes WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_dispute_outcomes;
CREATE OR REPLACE VIEW api.report_finance_scholarship_spend WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_scholarship_spend;
CREATE OR REPLACE VIEW api.report_finance_run_cost WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_run_cost;
CREATE OR REPLACE VIEW api.report_finance_run_margin WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_run_margin;
CREATE OR REPLACE VIEW api.report_finance_payout_totals WITH (security_invoker = true) AS
SELECT * FROM reporting.finance_payout_totals;

GRANT SELECT ON api.report_finance_revenue_by_intake TO authenticated;
GRANT SELECT ON api.report_finance_repeat_revenue TO authenticated;
GRANT SELECT ON api.report_finance_refunds_by_basis TO authenticated;
GRANT SELECT ON api.report_finance_credits_outstanding TO authenticated;
GRANT SELECT ON api.report_finance_reconciliation_ageing TO authenticated;
GRANT SELECT ON api.report_finance_dispute_outcomes TO authenticated;
GRANT SELECT ON api.report_finance_scholarship_spend TO authenticated;
GRANT SELECT ON api.report_finance_run_cost TO authenticated;
GRANT SELECT ON api.report_finance_run_margin TO authenticated;
GRANT SELECT ON api.report_finance_payout_totals TO authenticated;
