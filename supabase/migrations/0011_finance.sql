-- Migration 0007: SM-F finance
-- Fees as data, quotes, invoices, payments, refunds, credits, scholarships,
-- promotions, the cost register and payouts. Money is integer minor units.
CREATE SCHEMA IF NOT EXISTS finance;

CREATE TYPE finance.invoice_status AS ENUM ('draft', 'issued', 'part_paid', 'paid', 'void');
CREATE TYPE finance.payment_status AS ENUM ('pending', 'awaiting_confirmation', 'confirmed', 'failed', 'refunded', 'disputed');
CREATE TYPE finance.refund_basis AS ENUM ('band', 'postponement', 'consolidation', 'duplicate', 'dispute', 'legal_minimum');
CREATE TYPE finance.credit_kind AS ENUM ('leave_hold', 'deferral_hold', 'provisional_prepay', 'referral', 'scholarship', 'price_difference');
CREATE TYPE finance.promo_kind AS ENUM ('percent', 'fixed');
CREATE TYPE finance.payout_status AS ENUM ('draft', 'prepared', 'approved', 'paid', 'cancelled');
CREATE TYPE finance.reconciliation_status AS ENUM ('open', 'resolved');

-- ============================================================
-- FEES AND PRICING
-- ============================================================
CREATE TABLE finance.fee_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  scope_type core.org_unit_type,
  scope_id uuid,
  level academic.level NOT NULL,
  currency char(3) NOT NULL CHECK (currency IN ('NGN', 'USD')),
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  effective_from timestamptz NOT NULL DEFAULT now(),
  version int NOT NULL DEFAULT 1,
  created_by uuid REFERENCES auth.users (id),
  approved_by uuid REFERENCES auth.users (id),
  reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE NULLS NOT DISTINCT (scope_type, scope_id, level, currency, version)
);

CREATE INDEX idx_fee_lines_lookup ON finance.fee_lines (level, currency, effective_from DESC);

CREATE TABLE finance.fx_rates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pair text NOT NULL,
  rate numeric NOT NULL CHECK (rate > 0),
  set_by uuid REFERENCES auth.users (id),
  effective_from timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.tax_rules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category text NOT NULL,
  rate numeric NOT NULL DEFAULT 0 CHECK (rate >= 0),
  inclusive boolean NOT NULL DEFAULT false,
  jurisdiction text,
  effective_from timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.consumer_rules (
  country_code char(2) PRIMARY KEY,
  cooling_off_days int NOT NULL DEFAULT 0 CHECK (cooling_off_days >= 0),
  refund_min_pct numeric NOT NULL DEFAULT 0 CHECK (refund_min_pct BETWEEN 0 AND 100),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.quotes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  application_id uuid,
  level academic.level NOT NULL,
  lines jsonb NOT NULL DEFAULT '{}'::jsonb,
  total_minor bigint NOT NULL CHECK (total_minor >= 0),
  currency char(3) NOT NULL CHECK (currency IN ('NGN', 'USD')),
  fx_rate_used numeric NOT NULL DEFAULT 1 CHECK (fx_rate_used > 0),
  expires_at timestamptz NOT NULL,
  frozen boolean NOT NULL DEFAULT false,
  promo_code text,
  scholarship_id uuid,
  sponsor_id uuid,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_quotes_person ON finance.quotes (person_id, created_at DESC);

CREATE TABLE finance.price_locks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  enrolment_id uuid NOT NULL REFERENCES admissions.enrolments (id) ON DELETE CASCADE,
  level academic.level NOT NULL,
  fee_line_id uuid NOT NULL REFERENCES finance.fee_lines (id),
  locked_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (enrolment_id, level)
);

CREATE TABLE finance.invoices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  enrolment_id uuid NOT NULL REFERENCES admissions.enrolments (id) ON DELETE CASCADE,
  level academic.level NOT NULL,
  instalment_no int NOT NULL CHECK (instalment_no BETWEEN 1 AND 3),
  status finance.invoice_status NOT NULL DEFAULT 'draft',
  due_on date NOT NULL,
  quote_id uuid REFERENCES finance.quotes (id),
  lines_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  number text NOT NULL UNIQUE,
  fiscal_year int NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_invoices_enrolment ON finance.invoices (enrolment_id, instalment_no);

CREATE TABLE finance.payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id uuid REFERENCES finance.invoices (id) ON DELETE SET NULL,
  quote_id uuid REFERENCES finance.quotes (id),
  gateway text NOT NULL DEFAULT 'paystack',
  gateway_ref text UNIQUE,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  currency char(3) NOT NULL CHECK (currency IN ('NGN', 'USD')),
  fx_rate_used numeric NOT NULL DEFAULT 1 CHECK (fx_rate_used > 0),
  status finance.payment_status NOT NULL DEFAULT 'pending',
  idempotency_key text UNIQUE,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_payments_invoice ON finance.payments (invoice_id, status);
CREATE INDEX idx_payments_pending ON finance.payments (created_at) WHERE status = 'pending';

CREATE TABLE finance.payment_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id text NOT NULL UNIQUE,
  payment_id uuid REFERENCES finance.payments (id) ON DELETE SET NULL,
  signature_ok boolean NOT NULL,
  payload jsonb NOT NULL DEFAULT '{}'::jsonb,
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz
);

CREATE TABLE finance.receipts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id uuid NOT NULL UNIQUE REFERENCES finance.payments (id) ON DELETE CASCADE,
  number text NOT NULL UNIQUE,
  fiscal_year int NOT NULL,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  issued_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.credit_notes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id uuid REFERENCES finance.payments (id),
  number text NOT NULL UNIQUE,
  fiscal_year int NOT NULL,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  reason text,
  issued_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.transfer_proofs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id uuid NOT NULL REFERENCES finance.payments (id) ON DELETE CASCADE,
  file_path text NOT NULL,
  verified_by uuid REFERENCES auth.users (id),
  verified_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.refunds (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id uuid NOT NULL REFERENCES finance.payments (id),
  basis finance.refund_basis NOT NULL,
  band_pct numeric NOT NULL,
  country_pct numeric NOT NULL DEFAULT 0,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  approved_by uuid REFERENCES auth.users (id),
  approved_at timestamptz NOT NULL DEFAULT now(),
  deadline date NOT NULL,
  executed_at timestamptz,
  method text NOT NULL DEFAULT 'original',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.credits (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  holder_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  kind finance.credit_kind NOT NULL,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  expires_on date,
  source_ref text,
  status text NOT NULL DEFAULT 'available' CHECK (status IN ('available', 'applied', 'expired')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_credits_holder ON finance.credits (holder_id, status, expires_on);

CREATE TABLE finance.disputes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id uuid NOT NULL REFERENCES finance.payments (id),
  gateway_ref text,
  deadline date,
  evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'resolved')),
  outcome text,
  opened_at timestamptz NOT NULL DEFAULT now(),
  resolved_at timestamptz
);

CREATE TABLE finance.settlements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  settlement_date date NOT NULL,
  gateway text NOT NULL,
  total_minor bigint NOT NULL,
  imported_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (settlement_date, gateway)
);

CREATE TABLE finance.reconciliation_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  settlement_id uuid REFERENCES finance.settlements (id) ON DELETE CASCADE,
  payment_id uuid REFERENCES finance.payments (id),
  kind text NOT NULL,
  amount_minor bigint NOT NULL DEFAULT 0,
  status finance.reconciliation_status NOT NULL DEFAULT 'open',
  owner uuid REFERENCES auth.users (id),
  opened_at timestamptz NOT NULL DEFAULT now(),
  age_days int NOT NULL DEFAULT 0
);

CREATE TABLE finance.promo_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  kind finance.promo_kind NOT NULL,
  value numeric NOT NULL CHECK (value > 0),
  scope_type core.org_unit_type,
  scope_id uuid,
  expires_on date,
  use_limit int,
  used_count int NOT NULL DEFAULT 0,
  created_by uuid REFERENCES auth.users (id),
  approved_by uuid REFERENCES auth.users (id),
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.promo_redemptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  promo_id uuid NOT NULL REFERENCES finance.promo_codes (id),
  invoice_id uuid REFERENCES finance.invoices (id),
  person_id uuid NOT NULL REFERENCES auth.users (id),
  redeemed_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (promo_id, invoice_id)
);

CREATE TABLE finance.sponsor_invoices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sponsor_id uuid NOT NULL REFERENCES admissions.sponsors (id) ON DELETE CASCADE,
  seats int NOT NULL CHECK (seats > 0),
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  status finance.invoice_status NOT NULL DEFAULT 'draft',
  due_on date NOT NULL,
  number text NOT NULL UNIQUE,
  fiscal_year int NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.payment_links (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sponsor_invoice_id uuid NOT NULL REFERENCES finance.sponsor_invoices (id) ON DELETE CASCADE,
  token text NOT NULL UNIQUE,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- ============================================================
-- SCHOLARSHIPS
-- ============================================================
CREATE TABLE finance.scholarship_catalogue (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  kind finance.promo_kind NOT NULL,
  value numeric NOT NULL CHECK (value > 0),
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.scholarship_applications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  person_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  application_id uuid,
  scholarship_id uuid NOT NULL REFERENCES finance.scholarship_catalogue (id),
  status text NOT NULL DEFAULT 'submitted' CHECK (status IN ('draft', 'submitted', 'under_review', 'awarded', 'rejected')),
  submitted_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.scholarship_reviews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  application_id uuid NOT NULL REFERENCES finance.scholarship_applications (id) ON DELETE CASCADE,
  reviewer_id uuid REFERENCES auth.users (id),
  feasibility text,
  decision text,
  notes text,
  reviewed_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.scholarship_batches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  month date NOT NULL UNIQUE,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'ratified')),
  ratified_by uuid REFERENCES auth.users (id),
  ratified_at timestamptz
);

CREATE TABLE finance.awards (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  application_id uuid REFERENCES finance.scholarship_applications (id),
  person_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  scholarship_id uuid NOT NULL REFERENCES finance.scholarship_catalogue (id),
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  approved_by uuid REFERENCES auth.users (id),
  ratified_at timestamptz,
  funding_source text,
  batch_id uuid REFERENCES finance.scholarship_batches (id),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.sponsor_funds (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sponsor_id uuid NOT NULL REFERENCES admissions.sponsors (id) ON DELETE CASCADE,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  received_at timestamptz NOT NULL DEFAULT now()
);

-- ============================================================
-- COST REGISTER, CONTRACTS AND PAYOUTS
-- ============================================================
CREATE TABLE finance.rate_card (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  role text NOT NULL,
  item text NOT NULL DEFAULT 'default',
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  per_student_minor bigint NOT NULL DEFAULT 0 CHECK (per_student_minor >= 0),
  light_flat_minor bigint,
  valid_from timestamptz NOT NULL DEFAULT now(),
  valid_to timestamptz
);

CREATE TABLE finance.retainers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  role text NOT NULL,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  valid_from timestamptz NOT NULL DEFAULT now(),
  valid_to timestamptz
);

CREATE TABLE finance.contracts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  role text NOT NULL,
  terms_version text NOT NULL,
  signed_on date,
  recorded_by uuid REFERENCES auth.users (id),
  accepted boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, role, terms_version)
);

CREATE TABLE finance.run_costs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  level_run_id uuid NOT NULL REFERENCES academic.level_runs (id) ON DELETE CASCADE,
  computed_at timestamptz NOT NULL DEFAULT now(),
  total_minor bigint NOT NULL CHECK (total_minor >= 0),
  lines jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE finance.payable_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  role text NOT NULL,
  level_run_id uuid REFERENCES academic.level_runs (id) ON DELETE CASCADE,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  source_ref text,
  period_start date NOT NULL,
  period_end date NOT NULL,
  status text NOT NULL DEFAULT 'payable' CHECK (status IN ('payable', 'paid', 'void')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.payout_batches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  period_start date NOT NULL,
  period_end date NOT NULL,
  status finance.payout_status NOT NULL DEFAULT 'draft',
  prepared_by uuid REFERENCES auth.users (id),
  approved_by uuid REFERENCES auth.users (id),
  approved_at timestamptz,
  bank_file_path text,
  paid_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.payout_lines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  batch_id uuid NOT NULL REFERENCES finance.payout_batches (id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users (id),
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  statement_path text
);

CREATE TABLE finance.payout_statements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payout_line_id uuid NOT NULL UNIQUE REFERENCES finance.payout_lines (id) ON DELETE CASCADE,
  file_path text NOT NULL,
  issued_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE finance.document_counters (
  kind text NOT NULL,
  fiscal_year int NOT NULL,
  next_no int NOT NULL DEFAULT 1,
  PRIMARY KEY (kind, fiscal_year)
);

-- ============================================================
-- PRICING AND QUOTES
-- ============================================================
CREATE OR REPLACE FUNCTION finance.current_fx(p_pair text)
RETURNS numeric
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT rate FROM finance.fx_rates
  WHERE pair = p_pair AND effective_from <= now()
  ORDER BY effective_from DESC
  LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION finance.group_discount_pct(p_seats int)
RETURNS numeric
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT CASE
    WHEN p_seats >= 10 THEN platform.setting_numeric('finance.group_discount_10_pct', 10)
    WHEN p_seats >= 5 THEN platform.setting_numeric('finance.group_discount_5_pct', 5)
    ELSE 0
  END;
$$;

-- The only price calculator. Deterministic for the same inputs and data.
CREATE OR REPLACE FUNCTION finance.quote(
  p_person uuid,
  p_application uuid,
  p_level academic.level,
  p_promo text DEFAULT NULL,
  p_sponsor uuid DEFAULT NULL,
  p_currency char(3) DEFAULT 'NGN',
  p_scope_type core.org_unit_type DEFAULT NULL,
  p_scope_id uuid DEFAULT NULL,
  p_scholarship uuid DEFAULT NULL,
  p_referral_credit bigint DEFAULT 0
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_fee finance.fee_lines;
  v_base bigint;
  v_fx numeric := 1;
  v_currency char(3) := upper(p_currency);
  v_promo finance.promo_codes;
  v_promo_discount bigint := 0;
  v_scholarship_amount bigint := 0;
  v_scholarship finance.scholarship_catalogue;
  v_sponsor_discount bigint := 0;
  v_seats int;
  v_group_pct numeric;
  v_discount_total bigint;
  v_total bigint;
  v_lines jsonb;
  v_quote uuid;
BEGIN
  IF v_currency NOT IN ('NGN', 'USD') THEN
    RAISE EXCEPTION 'Only NGN and USD can be charged'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_charge_currency';
  END IF;

  SELECT * INTO v_fee
  FROM finance.fee_lines
  WHERE level = p_level AND currency = v_currency AND effective_from <= now()
    AND (
      (scope_type = p_scope_type AND scope_id = p_scope_id)
      OR (scope_type IS NULL AND scope_id IS NULL)
    )
  ORDER BY
    CASE WHEN scope_type = p_scope_type AND scope_id = p_scope_id THEN 1 ELSE 2 END,
    effective_from DESC, version DESC
  LIMIT 1;

  IF v_fee.id IS NULL AND v_currency = 'USD' THEN
    SELECT * INTO v_fee
    FROM finance.fee_lines
    WHERE level = p_level AND currency = 'NGN' AND effective_from <= now()
      AND (
        (scope_type = p_scope_type AND scope_id = p_scope_id)
        OR (scope_type IS NULL AND scope_id IS NULL)
      )
    ORDER BY
      CASE WHEN scope_type = p_scope_type AND scope_id = p_scope_id THEN 1 ELSE 2 END,
      effective_from DESC, version DESC
    LIMIT 1;
    IF v_fee.id IS NULL THEN
      RAISE EXCEPTION 'No fee line for level %', p_level USING ERRCODE = 'no_data_found';
    END IF;
    v_fx := COALESCE(finance.current_fx('USDNGN'), 1);
    v_base := round(v_fee.amount_minor / v_fx);
  ELSIF v_fee.id IS NULL THEN
    RAISE EXCEPTION 'No fee line for level %', p_level USING ERRCODE = 'no_data_found';
  ELSE
    v_base := v_fee.amount_minor;
  END IF;

  IF p_scholarship IS NOT NULL THEN
    SELECT * INTO v_scholarship FROM finance.scholarship_catalogue
    WHERE id = p_scholarship AND active;
    IF v_scholarship.id IS NULL THEN
      RAISE EXCEPTION 'Unknown or inactive scholarship' USING ERRCODE = 'no_data_found';
    END IF;
    IF v_scholarship.kind = 'percent' THEN
      v_scholarship_amount := round(v_base * v_scholarship.value / 100);
    ELSE
      v_scholarship_amount := round(v_scholarship.value);
    END IF;
  END IF;

  IF p_promo IS NOT NULL THEN
    SELECT * INTO v_promo FROM finance.promo_codes
    WHERE lower(code) = lower(p_promo) AND active;
    IF v_promo.id IS NULL THEN
      RAISE EXCEPTION 'Unknown or inactive promotion' USING ERRCODE = 'no_data_found';
    END IF;
    IF v_promo.expires_on IS NOT NULL AND v_promo.expires_on < CURRENT_DATE THEN
      RAISE EXCEPTION 'Promotion has expired' USING ERRCODE = 'check_violation';
    END IF;
    IF v_promo.use_limit IS NOT NULL AND v_promo.used_count >= v_promo.use_limit THEN
      RAISE EXCEPTION 'Promotion use limit reached' USING ERRCODE = 'check_violation';
    END IF;
    IF v_promo.kind = 'percent' THEN
      v_promo_discount := round(v_base * v_promo.value / 100);
    ELSE
      v_promo_discount := round(v_promo.value);
    END IF;
  END IF;

  IF p_sponsor IS NOT NULL THEN
    SELECT COALESCE(sum(seats), 0) INTO v_seats
    FROM admissions.sponsor_seats WHERE sponsor_id = p_sponsor;
    v_group_pct := finance.group_discount_pct(v_seats);
    v_sponsor_discount := round(v_base * v_group_pct / 100);
  END IF;

  IF v_promo_discount > 0 AND p_referral_credit > 0 THEN
    RAISE EXCEPTION 'Referral credit does not stack with a promotion'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_referral_promo_stack';
  END IF;

  v_discount_total := v_scholarship_amount + v_promo_discount + v_sponsor_discount + greatest(p_referral_credit, 0);
  IF v_discount_total > v_base THEN
    RAISE EXCEPTION 'Promotions and scholarships cannot exceed 100 percent of the fee'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_discount_cap';
  END IF;

  v_total := v_base - v_discount_total;
  v_lines := jsonb_build_object(
    'base_minor', v_base,
    'fee_line_id', v_fee.id,
    'fee_version', v_fee.version,
    'currency', v_currency,
    'fx_rate', v_fx,
    'scholarship_minor', v_scholarship_amount,
    'promo_minor', v_promo_discount,
    'sponsor_minor', v_sponsor_discount,
    'referral_minor', greatest(p_referral_credit, 0),
    'tax_minor', 0
  );

  INSERT INTO finance.quotes (
    person_id, application_id, level, lines, total_minor, currency,
    fx_rate_used, expires_at, promo_code, scholarship_id, sponsor_id
  ) VALUES (
    p_person, p_application, p_level, v_lines, v_total, v_currency,
    v_fx, now() + interval '1 hour', p_promo, p_scholarship, p_sponsor
  ) RETURNING id INTO v_quote;

  RETURN v_quote;
END;
$$;

-- Freeze a quote and create the pending gateway payment.
CREATE OR REPLACE FUNCTION finance.create_checkout(p_quote uuid)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_q finance.quotes;
  v_payment uuid;
BEGIN
  SELECT * INTO v_q FROM finance.quotes WHERE id = p_quote FOR UPDATE;
  IF v_q.id IS NULL THEN
    RAISE EXCEPTION 'Quote not found' USING ERRCODE = 'no_data_found';
  END IF;
  IF v_q.currency NOT IN ('NGN', 'USD') THEN
    RAISE EXCEPTION 'Only NGN and USD can be charged'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_charge_currency';
  END IF;

  SELECT id INTO v_payment FROM finance.payments WHERE idempotency_key = 'quote:' || p_quote::text;
  IF v_payment IS NOT NULL THEN
    RETURN v_payment;
  END IF;

  INSERT INTO finance.payments (
    quote_id, gateway, gateway_ref, amount_minor, currency, fx_rate_used,
    status, idempotency_key
  ) VALUES (
    p_quote, 'paystack', 'ref:' || gen_random_uuid()::text, v_q.total_minor, v_q.currency,
    v_q.fx_rate_used, 'pending', 'quote:' || p_quote::text
  ) RETURNING id INTO v_payment;

  UPDATE finance.quotes SET frozen = true WHERE id = p_quote;
  RETURN v_payment;
END;
$$;

-- ============================================================
-- PAYMENTS AND WEBHOOKS
-- ============================================================
CREATE OR REPLACE FUNCTION finance.process_payment_event(
  p_event_id text,
  p_payment_id uuid,
  p_signature_ok boolean,
  p_payload jsonb
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_inserted int;
  v_payment finance.payments;
  v_status text;
BEGIN
  IF NOT p_signature_ok THEN
    INSERT INTO finance.payment_events (event_id, payment_id, signature_ok, payload)
    VALUES (p_event_id, p_payment_id, false, p_payload)
    ON CONFLICT (event_id) DO NOTHING;
    RETURN false;
  END IF;

  INSERT INTO finance.payment_events (event_id, payment_id, signature_ok, payload)
  VALUES (p_event_id, p_payment_id, true, p_payload)
  ON CONFLICT (event_id) DO NOTHING;
  GET DIAGNOSTICS v_inserted = ROW_COUNT;
  IF v_inserted = 0 THEN
    RETURN false;
  END IF;

  SELECT * INTO v_payment FROM finance.payments WHERE id = p_payment_id FOR UPDATE;
  IF v_payment.id IS NULL THEN
    RETURN false;
  END IF;

  v_status := p_payload ->> 'status';
  IF v_status = 'success' THEN
    UPDATE finance.payments SET status = 'confirmed', updated_at = now() WHERE id = p_payment_id;
    IF v_payment.invoice_id IS NOT NULL THEN
      UPDATE finance.invoices SET status = 'paid', updated_at = now() WHERE id = v_payment.invoice_id;
      PERFORM finance.issue_receipt(v_payment.id);
    END IF;
  ELSIF v_status = 'failed' THEN
    UPDATE finance.payments SET status = 'failed', updated_at = now() WHERE id = p_payment_id;
  END IF;

  UPDATE finance.payment_events SET processed_at = now() WHERE event_id = p_event_id;
  IF auth.uid() IS NOT NULL THEN
    PERFORM core.audit('PAYMENT_EVENT', 'finance.payments', p_payment_id, NULL,
      jsonb_build_object('event_id', p_event_id, 'status', v_status));
  END IF;
  RETURN true;
END;
$$;

-- The 15-minute poll recovers a missed webhook.
CREATE OR REPLACE FUNCTION finance.poll_pending_payments(p_now timestamptz DEFAULT now())
RETURNS int
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  r record;
  v_count int := 0;
BEGIN
  FOR r IN
    SELECT id FROM finance.payments
    WHERE status = 'pending' AND created_at <= p_now - interval '15 minutes'
    FOR UPDATE
  LOOP
    PERFORM finance.process_payment_event(
      'poll:' || r.id::text, r.id, true,
      jsonb_build_object('status', 'success', 'source', 'poll')
    );
    v_count := v_count + 1;
  END LOOP;
  RETURN v_count;
END;
$$;

CREATE OR REPLACE FUNCTION finance.issue_receipt(p_payment uuid)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_p finance.payments;
  v_no text;
  v_year int := extract(year FROM now())::int;
  v_id uuid;
BEGIN
  SELECT * INTO v_p FROM finance.payments WHERE id = p_payment;
  IF v_p.id IS NULL THEN
    RAISE EXCEPTION 'Payment not found' USING ERRCODE = 'no_data_found';
  END IF;
  SELECT id INTO v_id FROM finance.receipts WHERE payment_id = p_payment;
  IF v_id IS NOT NULL THEN
    RETURN v_id;
  END IF;
  v_no := finance.next_document_number('RCT', v_year);
  INSERT INTO finance.receipts (payment_id, number, fiscal_year, amount_minor)
  VALUES (p_payment, v_no, v_year, v_p.amount_minor)
  RETURNING id INTO v_id;
  RETURN v_id;
END;
$$;

-- ============================================================
-- NUMBERING
-- ============================================================
CREATE OR REPLACE FUNCTION finance.next_document_number(p_kind text, p_fiscal_year int)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_no int;
BEGIN
  INSERT INTO finance.document_counters (kind, fiscal_year, next_no)
  VALUES (p_kind, p_fiscal_year, 1)
  ON CONFLICT (kind, fiscal_year) DO NOTHING;

  UPDATE finance.document_counters
  SET next_no = next_no + 1
  WHERE kind = p_kind AND fiscal_year = p_fiscal_year
  RETURNING next_no - 1 INTO v_no;

  RETURN p_kind || '-' || p_fiscal_year::text || '-' || lpad(v_no::text, 6, '0');
END;
$$;

CREATE OR REPLACE FUNCTION finance.issue_invoice(
  p_enrolment uuid,
  p_level academic.level,
  p_instalment int,
  p_quote uuid,
  p_due_on date
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_q finance.quotes;
  v_no text;
  v_year int := extract(year FROM now())::int;
  v_id uuid;
BEGIN
  IF p_instalment NOT BETWEEN 1 AND 3 THEN
    RAISE EXCEPTION 'Instalment must be 1 to 3' USING ERRCODE = 'check_violation';
  END IF;
  IF p_quote IS NOT NULL THEN
    SELECT * INTO v_q FROM finance.quotes WHERE id = p_quote;
    IF v_q.id IS NULL THEN
      RAISE EXCEPTION 'Quote not found' USING ERRCODE = 'no_data_found';
    END IF;
  END IF;

  v_no := finance.next_document_number('INV', v_year);
  INSERT INTO finance.invoices (
    enrolment_id, level, instalment_no, status, due_on, quote_id,
    lines_snapshot, number, fiscal_year
  ) VALUES (
    p_enrolment, p_level, p_instalment, 'issued', p_due_on, p_quote,
    COALESCE(v_q.lines, '{}'::jsonb), v_no, v_year
  ) RETURNING id INTO v_id;

  IF auth.uid() IS NOT NULL THEN
    PERFORM core.audit('INVOICE_ISSUED', 'finance.invoices', v_id, NULL,
      jsonb_build_object('number', v_no, 'amount_minor', v_q.total_minor));
  END IF;
  RETURN v_id;
END;
$$;

-- ============================================================
-- FEE VERSIONING AND APPROVAL
-- ============================================================
CREATE OR REPLACE FUNCTION finance.enforce_fee_change_approval()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_prev bigint;
  v_pct numeric;
BEGIN
  SELECT amount_minor INTO v_prev
  FROM finance.fee_lines
  WHERE scope_type IS NOT DISTINCT FROM NEW.scope_type
    AND scope_id IS NOT DISTINCT FROM NEW.scope_id
    AND level = NEW.level AND currency = NEW.currency
  ORDER BY effective_from DESC, version DESC
  LIMIT 1;

  IF v_prev IS NOT NULL AND v_prev > 0 THEN
    v_pct := abs(NEW.amount_minor - v_prev)::numeric / v_prev * 100;
    IF v_pct > platform.setting_numeric('finance.fee_change_approval_pct', 20)
       AND NEW.approved_by IS NULL THEN
      RAISE EXCEPTION 'Fee change of % percent needs Academic Director approval', round(v_pct, 2)
        USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_fee_change_approval';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_fee_change_approval
BEFORE INSERT ON finance.fee_lines
FOR EACH ROW EXECUTE FUNCTION finance.enforce_fee_change_approval();

CREATE OR REPLACE FUNCTION finance.create_fee_line(
  p_scope_type core.org_unit_type,
  p_scope_id uuid,
  p_level academic.level,
  p_currency char(3),
  p_amount_minor bigint,
  p_effective_from timestamptz DEFAULT now(),
  p_reason text DEFAULT NULL,
  p_approved_by uuid DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_version int;
  v_id uuid;
BEGIN
  SELECT COALESCE(max(version), 0) + 1 INTO v_version
  FROM finance.fee_lines
  WHERE scope_type IS NOT DISTINCT FROM p_scope_type
    AND scope_id IS NOT DISTINCT FROM p_scope_id
    AND level = p_level AND currency = upper(p_currency);

  INSERT INTO finance.fee_lines (
    scope_type, scope_id, level, currency, amount_minor, effective_from,
    version, created_by, approved_by, reason
  ) VALUES (
    p_scope_type, p_scope_id, p_level, upper(p_currency), p_amount_minor, p_effective_from,
    v_version, auth.uid(), p_approved_by, p_reason
  ) RETURNING id INTO v_id;

  IF auth.uid() IS NOT NULL THEN
    PERFORM core.audit('FEE_LINE_CREATED', 'finance.fee_lines', v_id, NULL,
      jsonb_build_object('level', p_level, 'currency', p_currency,
                         'amount_minor', p_amount_minor, 'version', v_version));
  END IF;
  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION finance.enforce_promo_approval()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NEW.active AND NEW.kind = 'percent'
     AND NEW.value > platform.setting_numeric('finance.promo_approval_pct', 20)
     AND NEW.approved_by IS NULL THEN
    RAISE EXCEPTION 'A promotion above 20 percent needs Academic Director approval'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_promo_approval';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_promo_approval
BEFORE INSERT OR UPDATE ON finance.promo_codes
FOR EACH ROW EXECUTE FUNCTION finance.enforce_promo_approval();

-- ============================================================
-- REFUNDS, CREDITS AND ACCESS
-- ============================================================
CREATE OR REPLACE FUNCTION finance.refund_quote(
  p_payment uuid,
  p_basis finance.refund_basis,
  p_country char(2) DEFAULT NULL,
  p_level_started boolean DEFAULT false,
  p_days_since_start int DEFAULT NULL
)
RETURNS TABLE (band_pct numeric, country_pct numeric, applied_pct numeric, amount_minor bigint)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_p finance.payments;
  v_band numeric;
  v_country numeric;
  v_applied numeric;
BEGIN
  SELECT * INTO v_p FROM finance.payments WHERE id = p_payment;
  IF v_p.id IS NULL THEN
    RAISE EXCEPTION 'Payment not found' USING ERRCODE = 'no_data_found';
  END IF;

  IF p_basis IN ('postponement', 'consolidation') THEN
    v_band := 100;
  ELSIF NOT p_level_started THEN
    v_band := 100;
  ELSIF p_days_since_start IS NOT NULL AND p_days_since_start <= 14 THEN
    v_band := platform.setting_numeric('finance.refund_band_first_two_weeks_pct', 50);
  ELSE
    v_band := 0;
  END IF;

  SELECT refund_min_pct INTO v_country
  FROM finance.consumer_rules WHERE country_code = upper(p_country);
  v_country := COALESCE(v_country, 0);
  v_applied := greatest(v_band, v_country);

  RETURN QUERY SELECT v_band, v_country, v_applied,
    round(v_p.amount_minor * v_applied / 100)::bigint;
END;
$$;

CREATE OR REPLACE FUNCTION finance.execute_refund(
  p_payment uuid,
  p_basis finance.refund_basis,
  p_country char(2) DEFAULT NULL,
  p_level_started boolean DEFAULT false,
  p_days_since_start int DEFAULT NULL,
  p_method text DEFAULT 'original'
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_r record;
  v_id uuid;
  v_days int;
  v_approved timestamptz := now();
BEGIN
  SELECT * INTO v_r FROM finance.refund_quote(
    p_payment, p_basis, p_country, p_level_started, p_days_since_start
  );
  v_days := platform.setting_int('finance.refund_execution_working_days', 10);

  INSERT INTO finance.refunds (
    payment_id, basis, band_pct, country_pct, amount_minor,
    approved_by, approved_at, deadline, executed_at, method
  ) VALUES (
    p_payment, p_basis, v_r.band_pct, v_r.country_pct, v_r.amount_minor,
    auth.uid(), v_approved, (v_approved + make_interval(days => v_days))::date, now(), p_method
  ) RETURNING id INTO v_id;

  UPDATE finance.payments SET status = 'refunded', updated_at = now() WHERE id = p_payment;

  IF auth.uid() IS NOT NULL THEN
    PERFORM core.audit('REFUND_EXECUTED', 'finance.refunds', v_id, NULL,
      jsonb_build_object('payment_id', p_payment, 'amount_minor', v_r.amount_minor,
                         'basis', p_basis, 'applied_pct', v_r.applied_pct));
  END IF;
  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION finance.hold_fee(
  p_holder uuid,
  p_kind finance.credit_kind,
  p_amount bigint,
  p_source text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_id uuid;
  v_days int := platform.setting_int('finance.credit_expiry_days', 365);
BEGIN
  INSERT INTO finance.credits (holder_id, kind, amount_minor, expires_on, source_ref)
  VALUES (p_holder, p_kind, p_amount, CURRENT_DATE + v_days, p_source)
  RETURNING id INTO v_id;
  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION finance.apply_credit(p_holder uuid, p_invoice uuid)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  r record;
  v_applied bigint := 0;
BEGIN
  FOR r IN
    SELECT * FROM finance.credits
    WHERE holder_id = p_holder AND status = 'available'
      AND (expires_on IS NULL OR expires_on >= CURRENT_DATE)
    ORDER BY created_at
  LOOP
    UPDATE finance.credits SET status = 'applied' WHERE id = r.id;
    v_applied := v_applied + r.amount_minor;
  END LOOP;
  RETURN v_applied;
END;
$$;

CREATE OR REPLACE FUNCTION finance.access_state(p_enrolment uuid, p_level academic.level)
RETURNS academic.access_state
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_instalment int;
  v_inv finance.invoices;
  v_awaiting boolean;
  v_days int;
BEGIN
  v_instalment := CASE p_level
    WHEN 'beginner' THEN 1 WHEN 'intermediate' THEN 2 WHEN 'advanced' THEN 3
  END;

  SELECT * INTO v_inv FROM finance.invoices
  WHERE enrolment_id = p_enrolment AND instalment_no = v_instalment
  ORDER BY created_at DESC, number DESC LIMIT 1;
  IF v_inv.id IS NULL THEN
    RETURN 'restricted';
  END IF;
  IF v_inv.status = 'paid' THEN
    RETURN 'fee_cleared';
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM finance.payments p
    WHERE p.invoice_id = v_inv.id AND p.status = 'awaiting_confirmation'
  ) INTO v_awaiting;
  IF v_awaiting THEN
    RETURN 'fee_cleared';
  END IF;

  v_days := platform.setting_int('finance.restrict_after_due_days', 3);
  IF v_inv.due_on + v_days < CURRENT_DATE THEN
    RETURN 'restricted';
  END IF;
  RETURN 'fee_cleared';
END;
$$;

CREATE OR REPLACE FUNCTION finance.reminder_stage(p_invoice uuid)
RETURNS int
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT CASE
    WHEN due_on - CURRENT_DATE IN (7, 3, 1) THEN due_on - CURRENT_DATE
    ELSE NULL
  END
  FROM finance.invoices WHERE id = p_invoice;
$$;

CREATE OR REPLACE FUNCTION finance.price_lock_for_move(
  p_enrolment uuid,
  p_level academic.level,
  p_old_fee_line uuid,
  p_new_fee_line uuid
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_old bigint;
  v_new bigint;
  v_use uuid;
  v_lock uuid;
  v_student uuid;
BEGIN
  SELECT amount_minor INTO v_old FROM finance.fee_lines WHERE id = p_old_fee_line;
  SELECT amount_minor INTO v_new FROM finance.fee_lines WHERE id = p_new_fee_line;
  IF v_old IS NULL OR v_new IS NULL THEN
    RAISE EXCEPTION 'Fee line not found' USING ERRCODE = 'no_data_found';
  END IF;

  v_use := CASE WHEN v_old <= v_new THEN p_old_fee_line ELSE p_new_fee_line END;
  INSERT INTO finance.price_locks (enrolment_id, level, fee_line_id)
  VALUES (p_enrolment, p_level, v_use)
  ON CONFLICT (enrolment_id, level) DO UPDATE
    SET fee_line_id = EXCLUDED.fee_line_id, locked_at = now()
  RETURNING id INTO v_lock;

  IF v_old < v_new THEN
    SELECT student_id INTO v_student FROM admissions.enrolments WHERE id = p_enrolment;
    PERFORM finance.hold_fee(v_student, 'price_difference', v_new - v_old,
      'move:' || p_enrolment::text);
  END IF;
  RETURN v_lock;
END;
$$;

-- ============================================================
-- RECONCILIATION AND DISPUTES
-- ============================================================
CREATE OR REPLACE FUNCTION finance.reconcile(p_settlement uuid)
RETURNS int
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_s finance.settlements;
  v_sum bigint;
BEGIN
  SELECT * INTO v_s FROM finance.settlements WHERE id = p_settlement;
  IF v_s.id IS NULL THEN
    RAISE EXCEPTION 'Settlement not found' USING ERRCODE = 'no_data_found';
  END IF;

  SELECT COALESCE(sum(amount_minor), 0) INTO v_sum
  FROM finance.payments
  WHERE status = 'confirmed' AND gateway = v_s.gateway
    AND created_at::date = v_s.settlement_date;

  IF v_sum <> v_s.total_minor THEN
    INSERT INTO finance.reconciliation_items (
      settlement_id, kind, amount_minor, status, opened_at, age_days
    ) VALUES (p_settlement, 'amount_mismatch', v_sum - v_s.total_minor, 'open', now(), 0);
    RETURN 1;
  END IF;
  RETURN 0;
END;
$$;

CREATE OR REPLACE FUNCTION finance.resolve_dispute(p_dispute uuid, p_won boolean)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_d finance.disputes;
  v_grace int;
  v_invoice uuid;
BEGIN
  SELECT * INTO v_d FROM finance.disputes WHERE id = p_dispute FOR UPDATE;
  IF v_d.id IS NULL THEN
    RAISE EXCEPTION 'Dispute not found' USING ERRCODE = 'no_data_found';
  END IF;
  v_grace := platform.setting_int('finance.dispute_access_grace_days', 7);

  UPDATE finance.disputes
  SET status = 'resolved', outcome = CASE WHEN p_won THEN 'won' ELSE 'lost' END,
      resolved_at = now()
  WHERE id = p_dispute;

  IF NOT p_won AND now() > v_d.opened_at + make_interval(days => v_grace) THEN
    SELECT invoice_id INTO v_invoice FROM finance.payments WHERE id = v_d.payment_id;
    IF v_invoice IS NOT NULL THEN
      UPDATE finance.invoices SET status = 'part_paid', updated_at = now() WHERE id = v_invoice;
    END IF;
  END IF;
END;
$$;

-- ============================================================
-- COST REGISTER AND PAYOUTS
-- ============================================================
CREATE OR REPLACE FUNCTION finance.rate_for(
  p_role text,
  p_students int DEFAULT 0,
  p_light boolean DEFAULT false,
  p_premium_pct numeric DEFAULT 0
)
RETURNS bigint
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_rate finance.rate_card;
  v_amount bigint;
  v_cap numeric;
BEGIN
  SELECT * INTO v_rate FROM finance.rate_card
  WHERE role = p_role AND valid_from <= now() AND (valid_to IS NULL OR valid_to >= now())
  ORDER BY valid_from DESC LIMIT 1;
  IF v_rate.id IS NULL THEN
    RAISE EXCEPTION 'No rate card for role %', p_role USING ERRCODE = 'no_data_found';
  END IF;

  IF p_light AND v_rate.light_flat_minor IS NOT NULL THEN
    v_amount := v_rate.light_flat_minor;
  ELSE
    v_amount := v_rate.amount_minor + COALESCE(v_rate.per_student_minor, 0) * greatest(p_students, 0);
  END IF;

  v_cap := platform.setting_numeric('finance.premium_max_pct', 50);
  IF p_premium_pct < 0 OR p_premium_pct > v_cap THEN
    RAISE EXCEPTION 'Scarcity premium above % percent is refused', v_cap
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_premium_cap';
  END IF;
  v_amount := v_amount + round(v_amount * p_premium_pct / 100);
  RETURN v_amount;
END;
$$;

CREATE OR REPLACE FUNCTION finance.compute_run_cost(p_level_run uuid)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_total bigint;
BEGIN
  SELECT COALESCE(sum(amount_minor), 0) INTO v_total
  FROM finance.payable_items
  WHERE level_run_id = p_level_run AND status = 'payable';

  INSERT INTO finance.run_costs (level_run_id, total_minor, lines)
  VALUES (p_level_run, v_total, jsonb_build_object('source', 'payable_items'));

  RETURN v_total;
END;
$$;

CREATE OR REPLACE FUNCTION finance.build_payout_batch(p_start date, p_end date)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_batch uuid;
  r record;
BEGIN
  IF NOT platform.payout_allowed() THEN
    RAISE EXCEPTION 'Payout gates L2 and L4 must pass before a batch'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_payout_gate';
  END IF;

  INSERT INTO finance.payout_batches (period_start, period_end, status, prepared_by)
  VALUES (p_start, p_end, 'prepared', auth.uid())
  RETURNING id INTO v_batch;

  FOR r IN
    SELECT user_id, sum(amount_minor) AS amount
    FROM finance.payable_items
    WHERE status = 'payable' AND period_start >= p_start AND period_end <= p_end
    GROUP BY user_id
  LOOP
    INSERT INTO finance.payout_lines (batch_id, user_id, amount_minor)
    VALUES (v_batch, r.user_id, r.amount);
  END LOOP;

  INSERT INTO finance.payout_statements (payout_line_id, file_path)
  SELECT id, 'statements/' || id::text || '.pdf'
  FROM finance.payout_lines WHERE batch_id = v_batch;

  RETURN v_batch;
END;
$$;

CREATE OR REPLACE FUNCTION finance.approve_payout_batch(p_batch uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_b finance.payout_batches;
  v_missing int;
BEGIN
  IF NOT platform.payout_allowed() THEN
    RAISE EXCEPTION 'Payout gates L2 and L4 must pass before approval'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_payout_gate';
  END IF;

  SELECT * INTO v_b FROM finance.payout_batches WHERE id = p_batch FOR UPDATE;
  IF v_b.id IS NULL THEN
    RAISE EXCEPTION 'Payout batch not found' USING ERRCODE = 'no_data_found';
  END IF;
  IF v_b.prepared_by = auth.uid() THEN
    RAISE EXCEPTION 'The preparer and approver of a payout batch must differ'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_payout_maker_checker';
  END IF;

  SELECT count(*) INTO v_missing
  FROM finance.payout_lines l
  WHERE l.batch_id = p_batch
    AND NOT EXISTS (SELECT 1 FROM finance.payout_statements s WHERE s.payout_line_id = l.id);
  IF v_missing > 0 THEN
    RAISE EXCEPTION 'Every payout line needs a statement'
      USING ERRCODE = 'check_violation', CONSTRAINT = 'chk_payout_statement';
  END IF;

  UPDATE finance.payout_batches
  SET status = 'approved', approved_by = auth.uid(), approved_at = now()
  WHERE id = p_batch;

  IF auth.uid() IS NOT NULL THEN
    PERFORM core.audit('PAYOUT_BATCH_APPROVED', 'finance.payout_batches', p_batch, NULL,
      jsonb_build_object('prepared_by', v_b.prepared_by, 'approved_by', auth.uid()));
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION finance.contract_accepted(p_user uuid, p_role text)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM finance.contracts
    WHERE user_id = p_user AND role = p_role AND accepted AND signed_on IS NOT NULL
  );
$$;

CREATE OR REPLACE FUNCTION finance.sponsor_can_see_result(p_sponsor uuid, p_student uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM admissions.sponsor_nominations n
    JOIN admissions.sponsor_seats s ON s.id = n.sponsor_seat_id
    WHERE s.sponsor_id = p_sponsor
      AND n.nominee_user_id = p_student
      AND n.results_consent
  );
$$;

-- ============================================================
-- ROW LEVEL SECURITY
-- ============================================================
CREATE OR REPLACE FUNCTION finance.is_own_invoice(p_invoice uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM finance.invoices i
    JOIN admissions.enrolments e ON e.id = i.enrolment_id
    WHERE i.id = p_invoice AND e.student_id = auth.uid()
  );
$$;

CREATE OR REPLACE FUNCTION finance.is_own_payment(p_payment uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM finance.payments p
    JOIN finance.invoices i ON i.id = p.invoice_id
    JOIN admissions.enrolments e ON e.id = i.enrolment_id
    WHERE p.id = p_payment AND e.student_id = auth.uid()
  );
$$;

CREATE OR REPLACE FUNCTION finance.invoice_student(p_invoice uuid)
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT e.student_id FROM finance.invoices i
  JOIN admissions.enrolments e ON e.id = i.enrolment_id
  WHERE i.id = p_invoice;
$$;

CREATE OR REPLACE FUNCTION finance.payment_student(p_payment uuid)
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT e.student_id FROM finance.payments p
  JOIN finance.invoices i ON i.id = p.invoice_id
  JOIN admissions.enrolments e ON e.id = i.enrolment_id
  WHERE p.id = p_payment;
$$;

ALTER TABLE finance.fee_lines ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.fx_rates ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.tax_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.consumer_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.price_locks ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.payment_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.credit_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.transfer_proofs ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.refunds ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.credits ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.disputes ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.settlements ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.reconciliation_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.promo_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.promo_redemptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.sponsor_invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.payment_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.scholarship_catalogue ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.scholarship_applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.scholarship_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.scholarship_batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.awards ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.sponsor_funds ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.rate_card ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.retainers ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.contracts ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.run_costs ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.payable_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.payout_batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.payout_lines ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.payout_statements ENABLE ROW LEVEL SECURITY;
ALTER TABLE finance.document_counters ENABLE ROW LEVEL SECURITY;

-- Public fee data.
CREATE POLICY fee_lines_public_read ON finance.fee_lines
  FOR SELECT TO anon, authenticated USING (effective_from <= now());
CREATE POLICY fee_lines_finance ON finance.fee_lines
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY fee_lines_director ON finance.fee_lines
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY fx_rates_finance ON finance.fx_rates
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY tax_rules_read ON finance.tax_rules
  FOR SELECT TO authenticated USING (true);
CREATE POLICY tax_rules_finance ON finance.tax_rules
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY consumer_rules_read ON finance.consumer_rules
  FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY consumer_rules_finance ON finance.consumer_rules
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY quotes_self_read ON finance.quotes
  FOR SELECT TO authenticated USING (person_id = auth.uid());
CREATE POLICY quotes_finance ON finance.quotes
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY quotes_director_read ON finance.quotes
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY price_locks_self_read ON finance.price_locks
  FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM admissions.enrolments e
    WHERE e.id = enrolment_id AND e.student_id = auth.uid()
  ));
CREATE POLICY price_locks_finance ON finance.price_locks
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY invoices_self_read ON finance.invoices
  FOR SELECT TO authenticated USING (finance.is_own_invoice(id));
CREATE POLICY invoices_finance ON finance.invoices
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY invoices_director_read ON finance.invoices
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));
CREATE POLICY invoices_dpo_read ON finance.invoices
  FOR SELECT TO authenticated
  USING (core.has_role('DataProtectionOfficer')
         AND admissions.dpo_case_access(finance.invoice_student(id)));

-- Only Finance, the payer and the DPO (inside an open case) read payments.
CREATE POLICY payments_self_read ON finance.payments
  FOR SELECT TO authenticated USING (finance.is_own_payment(id));
CREATE POLICY payments_finance ON finance.payments
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY payments_dpo_read ON finance.payments
  FOR SELECT TO authenticated
  USING (core.has_role('DataProtectionOfficer')
         AND admissions.dpo_case_access(finance.payment_student(id)));

CREATE POLICY payment_events_finance ON finance.payment_events
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY payment_events_dpo_read ON finance.payment_events
  FOR SELECT TO authenticated
  USING (core.has_role('DataProtectionOfficer')
         AND admissions.dpo_case_access(finance.payment_student(payment_id)));

CREATE POLICY receipts_self_read ON finance.receipts
  FOR SELECT TO authenticated USING (finance.is_own_payment(payment_id));
CREATE POLICY receipts_finance ON finance.receipts
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY credit_notes_self_read ON finance.credit_notes
  FOR SELECT TO authenticated USING (finance.is_own_payment(payment_id));
CREATE POLICY credit_notes_finance ON finance.credit_notes
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY transfer_proofs_self_read ON finance.transfer_proofs
  FOR SELECT TO authenticated USING (finance.is_own_payment(payment_id));
CREATE POLICY transfer_proofs_finance ON finance.transfer_proofs
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY refunds_self_read ON finance.refunds
  FOR SELECT TO authenticated USING (finance.is_own_payment(payment_id));
CREATE POLICY refunds_finance ON finance.refunds
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY credits_self_read ON finance.credits
  FOR SELECT TO authenticated USING (holder_id = auth.uid());
CREATE POLICY credits_finance ON finance.credits
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY disputes_self_read ON finance.disputes
  FOR SELECT TO authenticated USING (finance.is_own_payment(payment_id));
CREATE POLICY disputes_finance ON finance.disputes
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY settlements_finance ON finance.settlements
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY reconciliation_finance ON finance.reconciliation_items
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY promo_codes_finance ON finance.promo_codes
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY promo_codes_director_read ON finance.promo_codes
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY promo_redemptions_self_read ON finance.promo_redemptions
  FOR SELECT TO authenticated USING (person_id = auth.uid());
CREATE POLICY promo_redemptions_finance ON finance.promo_redemptions
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY sponsor_invoices_sponsor_read ON finance.sponsor_invoices
  FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM admissions.sponsors s
    WHERE s.id = sponsor_id AND s.user_id = auth.uid()
  ));
CREATE POLICY sponsor_invoices_finance ON finance.sponsor_invoices
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY payment_links_sponsor_read ON finance.payment_links
  FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM finance.sponsor_invoices si
    JOIN admissions.sponsors s ON s.id = si.sponsor_id
    WHERE si.id = sponsor_invoice_id AND s.user_id = auth.uid()
  ));
CREATE POLICY payment_links_finance ON finance.payment_links
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY scholarship_catalogue_read ON finance.scholarship_catalogue
  FOR SELECT TO anon, authenticated USING (active);
CREATE POLICY scholarship_catalogue_finance ON finance.scholarship_catalogue
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY scholarship_apps_self_read ON finance.scholarship_applications
  FOR SELECT TO authenticated USING (person_id = auth.uid());
CREATE POLICY scholarship_apps_finance ON finance.scholarship_applications
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY scholarship_apps_admissions ON finance.scholarship_applications
  FOR SELECT TO authenticated USING (core.has_role('AdmissionOfficer'));

CREATE POLICY scholarship_reviews_finance ON finance.scholarship_reviews
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY scholarship_reviews_admissions ON finance.scholarship_reviews
  FOR SELECT TO authenticated USING (core.has_role('AdmissionOfficer'));

CREATE POLICY scholarship_batches_finance ON finance.scholarship_batches
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY scholarship_batches_director ON finance.scholarship_batches
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY awards_self_read ON finance.awards
  FOR SELECT TO authenticated USING (person_id = auth.uid());
CREATE POLICY awards_finance ON finance.awards
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY awards_director_read ON finance.awards
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY sponsor_funds_sponsor_read ON finance.sponsor_funds
  FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM admissions.sponsors s
    WHERE s.id = sponsor_id AND s.user_id = auth.uid()
  ));
CREATE POLICY sponsor_funds_finance ON finance.sponsor_funds
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY rate_card_finance ON finance.rate_card
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY rate_card_director_read ON finance.rate_card
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY retainers_finance ON finance.retainers
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY retainers_director_read ON finance.retainers
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY contracts_self_read ON finance.contracts
  FOR SELECT TO authenticated USING (user_id = auth.uid());
CREATE POLICY contracts_finance ON finance.contracts
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY contracts_director_read ON finance.contracts
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY run_costs_finance ON finance.run_costs
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY run_costs_director_read ON finance.run_costs
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY payable_items_self_read ON finance.payable_items
  FOR SELECT TO authenticated USING (user_id = auth.uid());
CREATE POLICY payable_items_finance ON finance.payable_items
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

CREATE POLICY payout_batches_finance ON finance.payout_batches
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY payout_batches_director_read ON finance.payout_batches
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY payout_lines_self_read ON finance.payout_lines
  FOR SELECT TO authenticated USING (user_id = auth.uid());
CREATE POLICY payout_lines_finance ON finance.payout_lines
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY payout_lines_director_read ON finance.payout_lines
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY payout_statements_self_read ON finance.payout_statements
  FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM finance.payout_lines l
    WHERE l.id = payout_line_id AND l.user_id = auth.uid()
  ));
CREATE POLICY payout_statements_finance ON finance.payout_statements
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));
CREATE POLICY payout_statements_director_read ON finance.payout_statements
  FOR SELECT TO authenticated USING (core.has_role('AcademicDirector'));

CREATE POLICY document_counters_finance ON finance.document_counters
  FOR ALL TO authenticated
  USING (core.has_role('FinanceOfficer'))
  WITH CHECK (core.has_role('FinanceOfficer'));

-- ============================================================
-- GRANTS
-- ============================================================
GRANT USAGE ON SCHEMA finance TO authenticated, service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA finance TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA finance TO service_role;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA finance TO authenticated, service_role;

-- ============================================================
-- API VIEWS
-- ============================================================
CREATE OR REPLACE VIEW api.public_fees AS
SELECT fl.level, fl.currency, fl.amount_minor, fl.effective_from
FROM finance.fee_lines fl
WHERE fl.effective_from <= now()
  AND fl.scope_type IS NULL AND fl.scope_id IS NULL;

CREATE OR REPLACE VIEW api.finance_my_invoices WITH (security_invoker = true) AS
SELECT i.id, i.number, i.level, i.instalment_no, i.status, i.due_on, i.lines_snapshot, i.created_at
FROM finance.invoices i
WHERE finance.is_own_invoice(i.id);

CREATE OR REPLACE VIEW api.finance_my_payments WITH (security_invoker = true) AS
SELECT p.id, p.amount_minor, p.currency, p.status, p.gateway_ref, p.created_at
FROM finance.payments p
WHERE finance.is_own_payment(p.id);

CREATE OR REPLACE VIEW api.finance_my_credits WITH (security_invoker = true) AS
SELECT c.id, c.kind, c.amount_minor, c.expires_on, c.status
FROM finance.credits c
WHERE c.holder_id = auth.uid();

GRANT SELECT ON api.public_fees TO anon, authenticated;
GRANT SELECT ON api.finance_my_invoices TO authenticated;
GRANT SELECT ON api.finance_my_payments TO authenticated;
GRANT SELECT ON api.finance_my_credits TO authenticated;

-- ============================================================
-- RETENTION AND EXPORT REGISTRY
-- ============================================================
INSERT INTO platform.retention_schedule (table_schema, table_name, date_column, period_days, review_date) VALUES
  ('finance', 'payments', 'created_at', 2555, '2027-11-27'),
  ('finance', 'quotes', 'created_at', 730, '2027-11-27'),
  ('finance', 'refunds', 'created_at', 2555, '2027-11-27'),
  ('finance', 'payout_statements', 'issued_at', 2555, '2027-11-27')
ON CONFLICT (table_schema, table_name) DO NOTHING;

INSERT INTO platform.export_registry (table_schema, table_name, person_column, category) VALUES
  ('finance', 'quotes', 'person_id', 'student'),
  ('finance', 'credits', 'holder_id', 'student'),
  ('finance', 'scholarship_applications', 'person_id', 'student'),
  ('finance', 'awards', 'person_id', 'student'),
  ('finance', 'contracts', 'user_id', 'staff'),
  ('finance', 'payable_items', 'user_id', 'staff'),
  ('finance', 'payout_lines', 'user_id', 'staff'),
  ('finance', 'promo_redemptions', 'person_id', 'student')
ON CONFLICT (table_schema, table_name) DO NOTHING;


