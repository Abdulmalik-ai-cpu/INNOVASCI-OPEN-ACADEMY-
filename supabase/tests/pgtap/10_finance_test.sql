-- pgTAP tests for SM-F: fees as data, quotes, invoices, Paystack payments,
-- receipts, refunds, credits, scholarships, promotions, cost register, payouts,
-- reconciliation, RLS and the DPO logged read.
BEGIN;
SELECT no_plan();

CREATE OR REPLACE FUNCTION pg_temp.as_user(p_user uuid, p_staff boolean DEFAULT false, p_mfa boolean DEFAULT false)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM set_config('request.jwt.claim.sub', p_user::text, true);
  PERFORM set_config('request.jwt.claims', jsonb_build_object(
    'sub', p_user, 'staff', p_staff, 'mfa_verified', p_mfa,
    'aal', CASE WHEN p_mfa THEN 'aal2' ELSE 'aal1' END,
    'amr', CASE WHEN p_mfa THEN '{"webauthn"}'::text[] ELSE '{}'::text[] END
  )::text, true);
END;
$$;

INSERT INTO auth.users (id, instance_id, aud, role, email, email_confirmed_at, raw_app_meta_data, raw_user_meta_data)
VALUES
  ('f0000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-student1@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-student2@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000003','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-finance@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000004','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-ad1@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000005','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-ad2@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000006','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-admission@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-pl@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000008','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-dpo@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000009','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-instructor@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000010','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-mentor@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000011','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-marker@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000012','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-moderator@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000013','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-sponsor@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000014','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-other@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000015','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-registrar@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000016','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-dual@example.test',now(),'{}','{}'),
  ('f0000000-0000-0000-0000-000000000017','00000000-0000-0000-0000-000000000000','authenticated','authenticated','f-repeat@example.test',now(),'{}','{}')
ON CONFLICT (id) DO NOTHING;

INSERT INTO core.profiles (user_id, legal_name, display_name, kind, status, country_code)
VALUES
  ('f0000000-0000-0000-0000-000000000001','Fiona Student','Fiona Student','student','active','NG'),
  ('f0000000-0000-0000-0000-000000000002','Felix Student','Felix Student','student','active','GB'),
  ('f0000000-0000-0000-0000-000000000003','Femi Finance','Femi Finance','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000004','Ada Director','Ada Director','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000005','Ade Director','Ade Director','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000006','Amina Admissions','Amina Admissions','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000007','Pita Lead','Pita Lead','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000008','Dapo DPO','Dapo DPO','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000009','Ivan Instructor','Ivan Instructor','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000010','Mina Mentor','Mina Mentor','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000011','Mark Marker','Mark Marker','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000012','Modu Moderator','Modu Moderator','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000013','Sade Sponsor','Sade Sponsor','partner','active','NG'),
  ('f0000000-0000-0000-0000-000000000014','Ola Other','Ola Other','student','active','NG'),
  ('f0000000-0000-0000-0000-000000000015','Rita Registrar','Rita Registrar','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000016','Dara Dual','Dara Dual','staff','active','NG'),
  ('f0000000-0000-0000-0000-000000000017','Rita Repeat','Rita Repeat','student','active','NG')
ON CONFLICT (user_id) DO NOTHING;

SELECT pg_temp.as_user('00000000-0000-0000-0000-000000000001', true, true);
INSERT INTO core.staff_accounts (user_id, status, mfa_enrolled_at, webauthn_enrolled_at)
SELECT u, 'active', now(), now()
FROM unnest(ARRAY[
  'f0000000-0000-0000-0000-000000000003'::uuid,
  'f0000000-0000-0000-0000-000000000004'::uuid,
  'f0000000-0000-0000-0000-000000000005'::uuid,
  'f0000000-0000-0000-0000-000000000006'::uuid,
  'f0000000-0000-0000-0000-000000000007'::uuid,
  'f0000000-0000-0000-0000-000000000008'::uuid,
  'f0000000-0000-0000-0000-000000000009'::uuid,
  'f0000000-0000-0000-0000-000000000010'::uuid,
  'f0000000-0000-0000-0000-000000000011'::uuid,
  'f0000000-0000-0000-0000-000000000012'::uuid,
  'f0000000-0000-0000-0000-000000000015'::uuid,
  'f0000000-0000-0000-0000-000000000016'::uuid
]) u
ON CONFLICT (user_id) DO NOTHING;

CREATE TEMP TABLE t_family AS
SELECT f.id AS family_id, p.id AS programme_id, f.code AS family_code, f.domain_id
FROM org.programme_families f JOIN org.programmes p ON p.family_id = f.id
WHERE f.code = 'CLS-01';
CREATE TEMP TABLE t_family2 AS
SELECT f.id AS family_id, p.id AS programme_id, f.code AS family_code, f.domain_id
FROM org.programme_families f JOIN org.programmes p ON p.family_id = f.id
WHERE f.code = 'CLS-02';

INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, scope_end_date, assigned_by)
VALUES
  ('f0000000-0000-0000-0000-000000000003','FinanceOfficer',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000004','AcademicDirector',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000005','AcademicDirector',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000006','AdmissionOfficer',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000007','ProgrammeLead','ProgrammeFamily',(SELECT family_id FROM t_family),CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000008','DataProtectionOfficer',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000009','Instructor',NULL,NULL,CURRENT_DATE,CURRENT_DATE+365,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000010','MentorTA',NULL,NULL,CURRENT_DATE,CURRENT_DATE+365,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000011','Instructor',NULL,NULL,CURRENT_DATE,CURRENT_DATE+365,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000012','AssociateModerator',NULL,NULL,CURRENT_DATE,CURRENT_DATE+365,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000015','Registrar',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000016','FinanceOfficer',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('f0000000-0000-0000-0000-000000000016','AcademicDirector',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001')
ON CONFLICT DO NOTHING;

CREATE TEMP TABLE t_intake AS SELECT id FROM academic.intakes ORDER BY starts_on LIMIT 1;
CREATE TEMP TABLE t_cohort AS
WITH ins AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  VALUES ((SELECT programme_id FROM t_family),(SELECT id FROM t_intake),'active')
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_run AS
WITH ins AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, ends_on, status, kind)
  VALUES ((SELECT id FROM t_cohort),(SELECT family_id FROM t_family),(SELECT id FROM t_intake),'beginner',CURRENT_DATE+30,CURRENT_DATE+120,'planned','new_beginner')
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_run_past AS
WITH ins AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, ends_on, status, kind)
  VALUES ((SELECT id FROM t_cohort),(SELECT family_id FROM t_family),(SELECT id FROM t_intake),'beginner',CURRENT_DATE-1,CURRENT_DATE+90,'planned','new_beginner')
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_course AS
WITH ins AS (
  INSERT INTO delivery.courses (code, title, hours, owner_id, domain_id)
  VALUES ('F-B1','Finance test course',10,'f0000000-0000-0000-0000-000000000009',(SELECT domain_id FROM t_family))
  RETURNING id
) SELECT id FROM ins;

INSERT INTO admissions.applications (id, applicant_id, family_id, level_run_id, entry_level, status, country_code)
VALUES
  ('f1111111-1111-1111-1111-111111111001','f0000000-0000-0000-0000-000000000001',(SELECT family_id FROM t_family),(SELECT id FROM t_run),'beginner','admitted','NG'),
  ('f1111111-1111-1111-1111-111111111002','f0000000-0000-0000-0000-000000000002',(SELECT family_id FROM t_family),(SELECT id FROM t_run_past),'beginner','admitted','GB');

INSERT INTO admissions.offers (application_id, applicant_id, expires_at, accepted_at, terms_version, weekly_effort_hours)
VALUES
  ('f1111111-1111-1111-1111-111111111001','f0000000-0000-0000-0000-000000000001',now()+interval '7 days',now(),'v1',10),
  ('f1111111-1111-1111-1111-111111111002','f0000000-0000-0000-0000-000000000002',now()+interval '7 days',now(),'v1',10);

INSERT INTO admissions.enrolments (student_id, application_id, offer_id, programme_id, family_id, level_run_id, first_installment_paid_at)
VALUES
  ('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001',
   (SELECT id FROM admissions.offers WHERE application_id='f1111111-1111-1111-1111-111111111001'),
   (SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),(SELECT id FROM t_run),now()),
  ('f0000000-0000-0000-0000-000000000002','f1111111-1111-1111-1111-111111111002',
   (SELECT id FROM admissions.offers WHERE application_id='f1111111-1111-1111-1111-111111111002'),
   (SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),(SELECT id FROM t_run_past),now());

INSERT INTO academic.student_level_progress (student_id, programme_id, family_id, level, level_run_id, status, access)
VALUES
  ('f0000000-0000-0000-0000-000000000001',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'beginner',(SELECT id FROM t_run),'active','restricted'),
  ('f0000000-0000-0000-0000-000000000002',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'beginner',(SELECT id FROM t_run_past),'active','restricted');
UPDATE academic.student_level_progress SET result='passed'
WHERE student_id='f0000000-0000-0000-0000-000000000001' AND level='beginner';
UPDATE academic.student_level_progress SET result='passed'
WHERE student_id='f0000000-0000-0000-0000-000000000002' AND level='beginner';
INSERT INTO academic.student_level_progress (student_id, programme_id, family_id, level, level_run_id, status, access)
VALUES
  ('f0000000-0000-0000-0000-000000000001',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'intermediate',(SELECT id FROM t_run),'active','restricted');

SELECT is((SELECT count(*) FROM finance.price_locks), 6::bigint,
  'F: admission finalisation locks the three level fees for each student');

-- ============================================================
-- 1. CARD DATA NEVER LANDS IN THE DATABASE
-- ============================================================
SELECT is_empty($$
  SELECT table_schema || '.' || table_name || '.' || column_name
  FROM information_schema.columns
  WHERE table_schema = 'finance'
    AND column_name ~* '(card_number|card_no|pan|cvv|cvc|card_security)'
$$, 'F: no card number, PAN or CVV column exists in the finance schema');

-- ============================================================
-- 2. QUOTE, CHECKOUT, FX AND CHARGE CURRENCY
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000001', false, false);
CREATE TEMP TABLE t_q_ngn AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','beginner') AS id;
SELECT is((SELECT total_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_ngn)), 5000000::bigint,
  'F: the Academy-wide naira fee is NGN 50,000 per level');
SELECT is((SELECT fx_rate FROM finance.quotes WHERE id=(SELECT id FROM t_q_ngn)), 1::numeric,
  'F: a naira quote stores a rate of 1');
CREATE TEMP TABLE t_p_ngn AS
SELECT finance.checkout((SELECT id FROM t_q_ngn)) AS id;
SELECT is((SELECT amount_minor FROM finance.payments WHERE id=(SELECT id FROM t_p_ngn)),
          (SELECT total_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_ngn)),
  'F: the amount shown at checkout equals the amount stored on the payment');
SELECT is((SELECT fx_rate_used FROM finance.payments WHERE id=(SELECT id FROM t_p_ngn)),
          (SELECT fx_rate FROM finance.quotes WHERE id=(SELECT id FROM t_q_ngn)),
  'F: the payment stores the quote exchange rate');

CREATE TEMP TABLE t_q_usd AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','beginner',NULL,NULL,'USD') AS id;
SELECT is((SELECT total_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_usd)), 6000::bigint,
  'F: a fixed USD price of 60 per level applies where it is set');
SELECT is((SELECT (lines->>'fixed_usd')::boolean FROM finance.quotes WHERE id=(SELECT id FROM t_q_usd)), true,
  'F: the quote records that the USD price is fixed, not converted');
CREATE TEMP TABLE t_p_usd AS
SELECT finance.checkout((SELECT id FROM t_q_usd)) AS id;
SELECT is((SELECT currency FROM finance.payments WHERE id=(SELECT id FROM t_p_usd)), 'USD'::char(3),
  'F: a USD quote is charged in USD');

CREATE TEMP TABLE t_q_eur AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','beginner',NULL,NULL,'EUR') AS id;
SELECT is((SELECT indicative FROM finance.quotes WHERE id=(SELECT id FROM t_q_eur)), true,
  'F: a currency other than NGN or USD is marked indicative');
SELECT throws_ok(format('SELECT finance.checkout(%L)', (SELECT id FROM t_q_eur)),
  'The gateway charges in NGN or USD only; EUR is indicative',
  'F: a currency other than NGN or USD cannot be charged');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT throws_ok(format('SELECT finance.confirm_payment(%L, %L, %s, %L, 1)',
                        (SELECT id FROM t_p_usd),
                        (SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_usd)),
                        (SELECT amount_minor + 1 FROM finance.payments WHERE id=(SELECT id FROM t_p_usd)),
                        'USD'),
  'The charged amount does not match the quoted amount',
  'F: a charge that differs from the quoted amount is refused');

-- ============================================================
-- 3. WEBHOOK REPLAY, DUPLICATE, POLL AND BAD SIGNATURE
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT is(finance.process_payment_event(
  'evt-f-001','paystack',true,
  jsonb_build_object('reference',(SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_ngn)),
                     'amount',5000000,'currency','NGN')), 'confirmed'::text,
  'F: a signed Paystack event confirms the payment');
SELECT is((SELECT amount_paid_minor FROM finance.invoices WHERE id=(SELECT invoice_id FROM finance.payments WHERE id=(SELECT id FROM t_p_ngn))),
          5000000::bigint, 'F: a confirmed payment marks the invoice paid');
SELECT is((SELECT count(*) FROM finance.receipts), 1::bigint,
  'F: a confirmed payment produces one receipt');
SELECT is(finance.process_payment_event(
  'evt-f-001','paystack',true,
  jsonb_build_object('reference',(SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_ngn)),
                     'amount',5000000,'currency','NGN')), 'duplicate'::text,
  'F: a replayed event id changes nothing');
SELECT is(finance.process_payment_event(
  'evt-f-002','paystack',true,
  jsonb_build_object('reference',(SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_ngn)),
                     'amount',5000000,'currency','NGN')), 'already_processed'::text,
  'F: a duplicate reference with a new event id changes nothing');
SELECT is((SELECT count(*) FROM finance.receipts), 1::bigint,
  'F: replay and duplicate do not create a second receipt');

CREATE TEMP TABLE t_q_bad AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','beginner') AS id;
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000001', false, false);
CREATE TEMP TABLE t_p_bad AS
SELECT finance.checkout((SELECT id FROM t_q_bad)) AS id;
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT is(finance.process_payment_event('evt-f-bad','paystack',false,
  jsonb_build_object('reference',(SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_bad)))), 'rejected'::text,
  'F: a bad signature is rejected');
SELECT is((SELECT status FROM finance.payments WHERE id=(SELECT id FROM t_p_bad)), 'pending'::finance.payment_status,
  'F: a bad signature leaves the payment pending');
SELECT is((SELECT signature_ok FROM finance.payment_events WHERE event_id='evt-f-bad'), false,
  'F: a bad signature is logged with signature_ok false');
SELECT is((SELECT payload ?| ARRAY['card','authorization','cvv','pan','data'] FROM finance.payment_events LIMIT 1), false,
  'F: no card data or raw gateway payload is stored');
SELECT is(finance.setting_int('finance.payment.poll_minutes', 0), 15,
  'F: the payment poll runs every 15 minutes');
SELECT is(finance.paystack_poll((SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_bad))), 'confirmed'::text,
  'F: the 15-minute poll recovers a missed webhook');
SELECT ok((SELECT last_polled_at IS NOT NULL FROM finance.payments WHERE id=(SELECT id FROM t_p_bad)),
  'F: the poll records when the payment was checked');

-- ============================================================
-- 4. FEE CHANGES DO NOT ALTER EXISTING INVOICES OR LOCKS
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
CREATE TEMP TABLE t_q_adv AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','advanced') AS id;
CREATE TEMP TABLE t_inv_adv AS
SELECT finance.issue_invoice((SELECT id FROM t_q_adv), 1, CURRENT_DATE) AS id;
SELECT is((SELECT total_minor FROM finance.invoices WHERE id=(SELECT id FROM t_inv_adv)), 5000000::bigint,
  'F: the existing advanced invoice uses the current fee version');
SELECT throws_ok($$
  SELECT finance.create_fee_line('academy',NULL,'advanced','NGN',6500000,now(),'raise')
$$, 'A fee change over 20 percent needs Academic Director approval',
  'F: a fee change over 20% without the Academic Director is refused');
SELECT ok(finance.create_fee_line('academy',NULL,'advanced','NGN',5500000,now(),'ten percent') IS NOT NULL,
  'F: a fee change of 10% is allowed');
SELECT is((SELECT total_minor FROM finance.invoices WHERE id=(SELECT id FROM t_inv_adv)), 5000000::bigint,
  'F: a later fee line never alters an existing invoice');
SELECT is((SELECT amount_minor FROM finance.price_locks
           WHERE enrolment_id=(SELECT id FROM admissions.enrolments WHERE application_id='f1111111-1111-1111-1111-111111111001')
             AND level='advanced'), 5000000::bigint,
  'F: a later fee line never alters a locked admission');
SELECT ok(finance.create_fee_line('academy',NULL,'advanced','NGN',7000000,now(),'raise approved','f0000000-0000-0000-0000-000000000004') IS NOT NULL,
  'F: a fee change over 20% takes effect with Academic Director approval');

-- ============================================================
-- 5. ACCESS, REMINDERS AND RESTRICTION
-- ============================================================
SELECT is((SELECT access FROM academic.student_level_progress
           WHERE student_id='f0000000-0000-0000-0000-000000000001' AND level='beginner'), 'fee_cleared'::academic.access_state,
  'F: paying a level instalment clears access to that level');
SELECT is((SELECT access FROM academic.student_level_progress
           WHERE student_id='f0000000-0000-0000-0000-000000000001' AND level='intermediate'), 'restricted'::academic.access_state,
  'F: the next level stays restricted until its instalment is paid');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
CREATE TEMP TABLE t_q_rem AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','intermediate') AS id;
CREATE TEMP TABLE t_inv_rem AS
SELECT finance.issue_invoice((SELECT id FROM t_q_rem), 2, CURRENT_DATE+7) AS id;
SELECT ok(finance.job_deadline_reminders() >= 1,
  'F: the reminder job queues a reminder 7 days before the due date');
SELECT is((SELECT count(*) FROM platform.outbox
           WHERE event_type='finance.deadline.reminder'
             AND payload->>'invoice_id' = (SELECT id::text FROM t_inv_rem)), 1::bigint,
  'F: exactly one 7-day reminder is queued');
UPDATE finance.invoices SET due_on = CURRENT_DATE+3 WHERE id=(SELECT id FROM t_inv_rem);
SELECT ok(finance.job_deadline_reminders() >= 1,
  'F: the reminder job queues a reminder 3 days before the due date');
UPDATE finance.invoices SET due_on = CURRENT_DATE+1 WHERE id=(SELECT id FROM t_inv_rem);
SELECT ok(finance.job_deadline_reminders() >= 1,
  'F: the reminder job queues a reminder 1 day before the due date');
SELECT is((SELECT count(*) FROM platform.outbox
           WHERE event_type='finance.deadline.reminder'
             AND payload->>'invoice_id' = (SELECT id::text FROM t_inv_rem)), 3::bigint,
  'F: reminders go at 7, 3 and 1 days');

UPDATE finance.invoices SET due_on = CURRENT_DATE-2 WHERE id=(SELECT id FROM t_inv_rem);
SELECT is(finance.job_deadline_restrict(), 0,
  'F: restriction waits three days after the due date');
UPDATE finance.invoices SET due_on = CURRENT_DATE-4 WHERE id=(SELECT id FROM t_inv_rem);
SELECT ok(finance.job_deadline_restrict() >= 1,
  'F: the restriction job runs after the 3-day grace period');
SELECT is((SELECT access FROM academic.student_level_progress
           WHERE student_id='f0000000-0000-0000-0000-000000000001' AND level='intermediate'), 'restricted'::academic.access_state,
  'F: an overdue instalment restricts the level');
UPDATE academic.student_level_progress SET access='fee_cleared'
WHERE student_id='f0000000-0000-0000-0000-000000000001' AND level='intermediate';
INSERT INTO finance.payments (invoice_id, payer_id, gateway, gateway_ref, amount_minor, currency, status, method, idempotency_key)
VALUES ((SELECT id FROM t_inv_rem),'f0000000-0000-0000-0000-000000000001','paystack',gen_random_uuid()::text,5000000,'NGN','awaiting_confirmation','transfer','rem-awaiting');
SELECT is(finance.job_deadline_restrict(), 0,
  'F: an awaiting-confirmation payment stops the restriction');
SELECT is((SELECT access FROM academic.student_level_progress
           WHERE student_id='f0000000-0000-0000-0000-000000000001' AND level='intermediate'), 'fee_cleared'::academic.access_state,
  'F: access is unchanged while a payment awaits confirmation');

-- ============================================================
-- 6. REFUNDS: THE LONGER OF BAND AND COUNTRY MINIMUM
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
CREATE TEMP TABLE t_refund_full AS
SELECT finance.execute_refund((SELECT id FROM t_p_ngn), 'band', 'before the level starts') AS id;
SELECT is((SELECT applied_pct FROM finance.refunds WHERE id=(SELECT id FROM t_refund_full)), 100::numeric,
  'F: a refund before the level starts is 100%');
SELECT is((SELECT amount_minor FROM finance.refunds WHERE id=(SELECT id FROM t_refund_full)), 5000000::bigint,
  'F: the 100% refund returns the full payment');
SELECT is((SELECT due_by FROM finance.refunds WHERE id=(SELECT id FROM t_refund_full)),
          (SELECT finance.add_working_days(executed_at, 10)::date FROM finance.refunds WHERE id=(SELECT id FROM t_refund_full)),
  'F: a refund is due within 10 working days of approval');

INSERT INTO finance.consumer_rules (country_code, cooling_off_days, refund_min_pct, notice, effective_from)
VALUES ('GB',14,60,'Statutory cooling-off notice',now());
CREATE TEMP TABLE t_q_gb AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000002','f1111111-1111-1111-1111-111111111002','beginner') AS id;
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000002', false, false);
CREATE TEMP TABLE t_p_gb AS
SELECT finance.checkout((SELECT id FROM t_q_gb)) AS id;
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT finance.confirm_payment((SELECT id FROM t_p_gb), (SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_gb)), (SELECT amount_minor FROM finance.payments WHERE id=(SELECT id FROM t_p_gb)), (SELECT currency FROM finance.payments WHERE id=(SELECT id FROM t_p_gb)), 1);
CREATE TEMP TABLE t_refund_gb AS
SELECT finance.execute_refund((SELECT id FROM t_p_gb), 'band', 'country minimum is longer') AS id;
SELECT is((SELECT band_pct FROM finance.refunds WHERE id=(SELECT id FROM t_refund_gb)), 50::numeric,
  'F: the Academy band is 50% in the first two weeks');
SELECT is((SELECT country_min_pct FROM finance.refunds WHERE id=(SELECT id FROM t_refund_gb)), 60::numeric,
  'F: the buyer country minimum is read as data');
SELECT is((SELECT applied_pct FROM finance.refunds WHERE id=(SELECT id FROM t_refund_gb)), 60::numeric,
  'F: the longer of the band and the country minimum applies');

CREATE TEMP TABLE t_q_post AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000002','f1111111-1111-1111-1111-111111111002','beginner') AS id;
CREATE TEMP TABLE t_inv_post AS
SELECT finance.issue_invoice((SELECT id FROM t_q_post), 2, CURRENT_DATE) AS id;
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000002', false, false);
CREATE TEMP TABLE t_p_post AS
SELECT finance.checkout((SELECT id FROM t_q_post)) AS id;
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT finance.confirm_payment((SELECT id FROM t_p_post), (SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_post)), (SELECT amount_minor FROM finance.payments WHERE id=(SELECT id FROM t_p_post)), (SELECT currency FROM finance.payments WHERE id=(SELECT id FROM t_p_post)), 1);
CREATE TEMP TABLE t_refund_post AS
SELECT finance.execute_refund((SELECT id FROM t_p_post), 'postponement', 'Academy postponed the run') AS id;
SELECT is((SELECT applied_pct FROM finance.refunds WHERE id=(SELECT id FROM t_refund_post)), 100::numeric,
  'F: a postponement refund is 100% outside the bands');

-- ============================================================
-- 7. D94 MOVE: NEVER PAY MORE, DIFFERENCE AS CREDIT
-- ============================================================
INSERT INTO academic.student_moves (student_id, from_family_id, to_family_id, old_admission_number, new_admission_number, fee_before, fee_after)
VALUES ('f0000000-0000-0000-0000-000000000001',(SELECT family_id FROM t_family),(SELECT family_id FROM t_family2),
        'ACA/2027/CLS-01/0001','ACA/2027/CLS-02/0001',50000,40000);
SELECT is((SELECT count(*) FROM finance.credits
           WHERE holder_id='f0000000-0000-0000-0000-000000000001'
             AND kind='price_difference' AND source_ref LIKE 'student_move:%'), 3::bigint,
  'F: a cheaper receiving family creates a price_difference credit');
SELECT is((SELECT sum(amount_minor)::bigint FROM finance.credits
           WHERE holder_id='f0000000-0000-0000-0000-000000000001'
             AND kind='price_difference' AND source_ref LIKE 'student_move:%'), 3000000::bigint,
  'F: the difference is NGN 10,000 per locked level');
SELECT ok((SELECT max(amount_minor) FROM finance.price_locks
           WHERE enrolment_id=(SELECT id FROM admissions.enrolments WHERE application_id='f1111111-1111-1111-1111-111111111001')) <= 4000000,
  'F: a moved student never pays more than the lower fee');
INSERT INTO academic.student_moves (student_id, from_family_id, to_family_id, old_admission_number, new_admission_number, fee_before, fee_after)
VALUES ('f0000000-0000-0000-0000-000000000001',(SELECT family_id FROM t_family),(SELECT family_id FROM t_family2),
        'ACA/2027/CLS-01/0001','ACA/2027/CLS-02/0002',40000,60000);
SELECT is((SELECT count(*) FROM finance.credits
           WHERE holder_id='f0000000-0000-0000-0000-000000000001'
             AND kind='price_difference' AND source_ref LIKE 'student_move:%'), 3::bigint,
  'F: a dearer receiving family creates no extra credit');
SELECT ok((SELECT max(amount_minor) FROM finance.price_locks
           WHERE enrolment_id=(SELECT id FROM admissions.enrolments WHERE application_id='f1111111-1111-1111-1111-111111111001')) <= 4000000,
  'F: a dearer receiving family does not raise the locked fee');

-- ============================================================
-- 8. PROMOTIONS, SCHOLARSHIPS AND REFERRAL CREDITS
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT throws_ok($$
  SELECT finance.create_promo_code('BIG30','percent',30,NULL)
$$, 'A promotion over 20 percent needs the Academic Director',
  'F: a promotion over 20% cannot be created without the Academic Director');
SELECT ok(finance.create_promo_code('SAVE10','percent',10,NULL) IS NOT NULL,
  'F: the Finance Officer creates a 10% promotion');
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000001', false, false);
CREATE TEMP TABLE t_q_promo AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','beginner','SAVE10') AS id;
SELECT is((SELECT promo_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_promo)), 500000::bigint,
  'F: a 10% promotion reduces the payment');
SELECT is((SELECT total_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_promo)), 4500000::bigint,
  'F: the promotion does not change the fee line, only the payment');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000006', true, true);
CREATE TEMP TABLE t_sch_app AS
SELECT finance.submit_scholarship_application(
  'f0000000-0000-0000-0000-000000000001',
  (SELECT id FROM finance.scholarship_catalogue WHERE code='ISOA-NEED-2027'),
  'f1111111-1111-1111-1111-111111111001'
) AS id;
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
CREATE TEMP TABLE t_award AS
SELECT finance.decide_scholarship((SELECT id FROM t_sch_app), 4800000, 'beginner', 'f0000000-0000-0000-0000-000000000004') AS id;
SELECT is((SELECT amount_minor FROM finance.awards WHERE id=(SELECT id FROM t_award)), 4800000::bigint,
  'F: the committee award is recorded against the application');
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000001', false, false);
CREATE TEMP TABLE t_q_cap AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','beginner','SAVE10') AS id;
SELECT is((SELECT total_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_cap)), 0::bigint,
  'F: promotions plus scholarships never exceed 100% of the fee');
SELECT ok((SELECT scholarship_minor + promo_minor <= base_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_cap)),
  'F: the combined discount is capped at the fee');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT ok(finance.issue_credit('f0000000-0000-0000-0000-000000000002','referral',1000000,'NGN','referral-test',12) IS NOT NULL,
  'F: a referral credit is issued to the holder');
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000002', false, false);
CREATE TEMP TABLE t_q_ref_promo AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000002','f1111111-1111-1111-1111-111111111002','beginner','SAVE10') AS id;
SELECT is((SELECT referral_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_ref_promo)), 0::bigint,
  'F: a referral credit does not stack with a promotion');
CREATE TEMP TABLE t_q_ref_only AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000002','f1111111-1111-1111-1111-111111111002','beginner') AS id;
SELECT is((SELECT referral_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_ref_only)), 1000000::bigint,
  'F: the referral credit applies when no promotion is used');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT ok(finance.issue_credit('f0000000-0000-0000-0000-000000000001','referral',500000,'NGN','move-follow',12) IS NOT NULL,
  'F: a moved student keeps a referral credit');
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000001', false, false);
CREATE TEMP TABLE t_q_move_follow AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','beginner') AS id;
SELECT is((SELECT scholarship_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_move_follow)), 4800000::bigint,
  'F: a scholarship follows a moved student');
SELECT is((SELECT referral_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_move_follow)), 200000::bigint,
  'F: a referral credit follows and is capped by what remains');

INSERT INTO admissions.applications (id, applicant_id, family_id, level_run_id, entry_level, status, country_code)
VALUES ('f1111111-1111-1111-1111-111111111003','f0000000-0000-0000-0000-000000000001',
        (SELECT family_id FROM t_family),(SELECT id FROM t_run_past),'beginner','admitted','NG');
CREATE TEMP TABLE t_q_zero AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111003','beginner') AS id;
SELECT is((SELECT total_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_zero)), 0::bigint,
  'F: a fully funded quote has nothing left to pay');
CREATE TEMP TABLE t_zero_checkout AS
SELECT finance.checkout((SELECT id FROM t_q_zero)) AS id;
SELECT is((SELECT status FROM finance.invoices WHERE id=(SELECT id FROM t_zero_checkout)), 'paid'::finance.invoice_status,
  'F: a fully funded quote settles without a gateway charge');
SELECT is((SELECT count(*) FROM finance.payments WHERE quote_id=(SELECT id FROM t_q_zero)), 0::bigint,
  'F: no payment row is created for a zero-value quote');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
INSERT INTO finance.promo_codes (code, kind, percent, active, approved_by)
VALUES ('BIG30','percent',30,false,NULL);
SELECT throws_ok($$ SELECT finance.activate_promo_code('BIG30') $$,
  'A promotion over 20 percent cannot be activated without the Academic Director',
  'F: a promotion over 20% cannot be activated without the Academic Director');

-- ============================================================
-- 9. PAYOUTS: FINAL RESULT, GATE L4, MAKER-CHECKER, STATEMENTS
-- ============================================================
INSERT INTO delivery.assignments (user_id, role, level_run_id, course_id, status, proposed_by, premium_pct, accepted_at, confirmed_at)
VALUES
  ('f0000000-0000-0000-0000-000000000009','instructor',(SELECT id FROM t_run),(SELECT id FROM t_course),'confirmed','00000000-0000-0000-0000-000000000001',0,now(),now()),
  ('f0000000-0000-0000-0000-000000000011','marker',(SELECT id FROM t_run),(SELECT id FROM t_course),'confirmed','00000000-0000-0000-0000-000000000001',0,now(),now());
INSERT INTO assessment.level_results (student_id, level_run_id, result, band, final_at)
VALUES ('f0000000-0000-0000-0000-000000000001',(SELECT id FROM t_run),'passed','pass',now());

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
CREATE TEMP TABLE t_batch AS
SELECT finance.build_payout_batch((SELECT id FROM t_run)) AS id;
SELECT is((SELECT prepared_by FROM finance.payout_batches WHERE id=(SELECT id FROM t_batch)), 'f0000000-0000-0000-0000-000000000003'::uuid,
  'F: the Finance Officer prepares the payout batch');
SELECT is((SELECT count(*) FROM finance.payout_lines WHERE batch_id=(SELECT id FROM t_batch)), 2::bigint,
  'F: the batch has one line for the instructor and one for the marker');
SELECT is((SELECT count(*) FROM finance.payout_statements WHERE batch_id=(SELECT id FROM t_batch)),
          (SELECT count(*) FROM finance.payout_lines WHERE batch_id=(SELECT id FROM t_batch)),
  'F: every payout line has a statement');
SELECT throws_ok(format('SELECT finance.approve_payout_batch(%L)', (SELECT id FROM t_batch)),
  'Only the Academic Director approves a payout batch',
  'F: the Finance Officer cannot approve the batch they prepared');
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000004', true, true);
SELECT throws_ok(format('SELECT finance.approve_payout_batch(%L)', (SELECT id FROM t_batch)),
  'No payout batch can be approved before Gate L4 passes',
  'F: no payout batch is approved before Gate L4');
SELECT platform.record_gate('L4','Finance test evidence','SM-F test');
SELECT lives_ok(format('SELECT finance.approve_payout_batch(%L)', (SELECT id FROM t_batch)),
  'F: the Academic Director approves the batch after Gate L4');
SELECT is((SELECT status FROM finance.payout_batches WHERE id=(SELECT id FROM t_batch)), 'approved'::finance.payout_status,
  'F: the approved batch records its status');

UPDATE finance.payout_batches
SET prepared_by='f0000000-0000-0000-0000-000000000016', status='prepared', approved_by=NULL
WHERE id=(SELECT id FROM t_batch);
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000016', true, true);
SELECT throws_ok(format('SELECT finance.approve_payout_batch(%L)', (SELECT id FROM t_batch)),
  'The same person cannot prepare and approve a payout batch',
  'F: one person cannot prepare and approve the same batch even with both roles');

-- ============================================================
-- 10. GAP-FREE NUMBERING
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
CREATE TEMP TABLE t_num AS
SELECT finance.next_document_number('concurrency','TST',now()) AS number
FROM generate_series(1,50);
SELECT is((SELECT count(*) FROM t_num), 50::bigint,
  'F: 50 sequential numbers are issued');
SELECT is((SELECT count(DISTINCT number) FROM t_num), 50::bigint,
  'F: no number repeats');
SELECT is((SELECT min(split_part(number,'/',3)::int) FROM t_num), 1,
  'F: numbering starts at 1 for the fiscal year and document type');
SELECT is((SELECT max(split_part(number,'/',3)::int) FROM t_num), 50,
  'F: numbering reaches 50 without a gap');
SELECT is((SELECT count(*) - count(DISTINCT number) FROM finance.invoices), 0::bigint,
  'F: invoice numbers have no duplicates');
SELECT is((SELECT count(*) - count(DISTINCT number) FROM finance.receipts), 0::bigint,
  'F: receipt numbers have no duplicates');
SELECT is(
  (SELECT max(split_part(number,'/',3)::int) - min(split_part(number,'/',3)::int) + 1
   FROM finance.invoices WHERE number LIKE 'INV/%'),
  (SELECT count(*)::int FROM finance.invoices WHERE number LIKE 'INV/%'),
  'F: invoice numbers run without a gap');
SELECT is(
  (SELECT max(split_part(number,'/',3)::int) - min(split_part(number,'/',3)::int) + 1
   FROM finance.receipts WHERE number LIKE 'RCP/%'),
  (SELECT count(*)::int FROM finance.receipts WHERE number LIKE 'RCP/%'),
  'F: receipt numbers run without a gap');

-- ============================================================
-- 11. RECONCILIATION AND DISPUTE WINDOW
-- ============================================================
INSERT INTO finance.settlements (gateway, settlement_date, expected_minor, settled_minor, currency)
VALUES ('paystack', CURRENT_DATE, 1000000, 900000, 'NGN');
SELECT ok(finance.daily_reconcile() >= 1,
  'F: daily reconciliation raises a case for a mismatch');
SELECT is((SELECT count(*) FROM finance.reconciliation_items WHERE status='open'), 1::bigint,
  'F: the mismatch is an open case owned by Finance');

CREATE TEMP TABLE t_q_dispute AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000002','f1111111-1111-1111-1111-111111111002','intermediate') AS id;
CREATE TEMP TABLE t_inv_dispute AS
SELECT finance.issue_invoice((SELECT id FROM t_q_dispute), 1, CURRENT_DATE) AS id;
INSERT INTO academic.student_level_progress (student_id, programme_id, family_id, level, level_run_id, status, access)
VALUES ('f0000000-0000-0000-0000-000000000002',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'intermediate',(SELECT id FROM t_run_past),'active','restricted');
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000002', false, false);
CREATE TEMP TABLE t_p_dispute AS
SELECT finance.checkout((SELECT id FROM t_q_dispute)) AS id;
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT finance.confirm_payment((SELECT id FROM t_p_dispute), (SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_dispute)), (SELECT amount_minor FROM finance.payments WHERE id=(SELECT id FROM t_p_dispute)), (SELECT currency FROM finance.payments WHERE id=(SELECT id FROM t_p_dispute)), 1);
CREATE TEMP TABLE t_dispute AS
SELECT finance.record_dispute((SELECT id FROM t_p_dispute), (SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_dispute))) AS id;
SELECT ok((SELECT access_unchanged_until > now() FROM finance.disputes WHERE id=(SELECT id FROM t_dispute)),
  'F: an open dispute leaves access unchanged for 7 days');
SELECT finance.resolve_dispute((SELECT id FROM t_dispute), 'lost');
UPDATE academic.student_level_progress SET access='fee_cleared'
WHERE student_id='f0000000-0000-0000-0000-000000000002' AND level='intermediate';
SELECT is(finance.job_apply_dispute_restrictions(), 0,
  'F: a lost dispute does not restrict access inside the 7-day window');
SELECT is((SELECT access FROM academic.student_level_progress
           WHERE student_id='f0000000-0000-0000-0000-000000000002' AND level='intermediate'), 'fee_cleared'::academic.access_state,
  'F: access is unchanged while the dispute window is open');
UPDATE finance.disputes SET access_unchanged_until = now() - interval '1 day' WHERE id=(SELECT id FROM t_dispute);
SELECT ok(finance.job_apply_dispute_restrictions() >= 1,
  'F: a lost dispute restricts access after the 7-day window');
SELECT is((SELECT access FROM academic.student_level_progress
           WHERE student_id='f0000000-0000-0000-0000-000000000002' AND level='intermediate'), 'restricted'::academic.access_state,
  'F: the unpaid level is restricted once the dispute is lost and the window closes');

-- ============================================================
-- 12. SPONSOR RESULTS, CONSENT AND GROUP RATES
-- ============================================================
INSERT INTO admissions.sponsors (id, name, kind, contact_email, user_id)
VALUES ('f3333333-3333-3333-3333-333333333001','Sade Sponsor Ltd','employer','sponsor@example.test','f0000000-0000-0000-0000-000000000013');
INSERT INTO admissions.sponsor_seats (id, sponsor_id, family_id, intake_id, seats, status)
VALUES
  ('f4444444-4444-4444-4444-444444444001','f3333333-3333-3333-3333-333333333001',(SELECT family_id FROM t_family),(SELECT id FROM t_intake),5,'open'),
  ('f4444444-4444-4444-4444-444444444002','f3333333-3333-3333-3333-333333333001',(SELECT family_id FROM t_family2),(SELECT id FROM t_intake),10,'open');
INSERT INTO admissions.sponsor_nominations (sponsor_seat_id, email, nominee_user_id, status, results_consent, accepted_at, expires_on)
VALUES
  ('f4444444-4444-4444-4444-444444444001','f-student1@example.test','f0000000-0000-0000-0000-000000000001','accepted',true,now(),CURRENT_DATE+30),
  ('f4444444-4444-4444-4444-444444444002','f-student2@example.test','f0000000-0000-0000-0000-000000000002','accepted',false,now(),CURRENT_DATE+30);
INSERT INTO assessment.level_results (student_id, level_run_id, result, band, published_at)
VALUES ('f0000000-0000-0000-0000-000000000002',(SELECT id FROM t_run_past),'passed','pass',now());

SELECT is(finance.group_rate_pct(4), 0::numeric, 'F: a block of 4 seats gets no group rate');
SELECT is(finance.group_rate_pct(5), 5::numeric, 'F: a block of 5 seats gets exactly 5% off');
SELECT is(finance.group_rate_pct(9), 5::numeric, 'F: a block of 9 seats gets exactly 5% off');
SELECT is(finance.group_rate_pct(10), 10::numeric, 'F: a block of 10 seats gets exactly 10% off');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
CREATE TEMP TABLE t_sponsor_inv5 AS
SELECT finance.create_sponsor_invoice('f4444444-4444-4444-4444-444444444001') AS id;
CREATE TEMP TABLE t_sponsor_inv10 AS
SELECT finance.create_sponsor_invoice('f4444444-4444-4444-4444-444444444002') AS id;
SELECT is((SELECT group_rate_pct FROM finance.sponsor_invoices WHERE id=(SELECT id FROM t_sponsor_inv5)), 5::numeric,
  'F: the 5-seat sponsor invoice applies 5%');
SELECT is((SELECT total_minor FROM finance.sponsor_invoices WHERE id=(SELECT id FROM t_sponsor_inv5)), 23750000::bigint,
  'F: 5 seats at NGN 50,000 less 5% is NGN 237,500');
SELECT is((SELECT group_rate_pct FROM finance.sponsor_invoices WHERE id=(SELECT id FROM t_sponsor_inv10)), 10::numeric,
  'F: the 10-seat sponsor invoice applies 10%');
SELECT is((SELECT total_minor FROM finance.sponsor_invoices WHERE id=(SELECT id FROM t_sponsor_inv10)), 45000000::bigint,
  'F: 10 seats at NGN 50,000 less 10% is NGN 450,000');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000013', false, false);
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM api.sponsor_results), 1::bigint,
  'F: a sponsor sees results only for consenting students');
SELECT is((SELECT count(*) FROM api.my_sponsor_invoices), 2::bigint,
  'F: a sponsor sees its own seat invoices');
RESET ROLE;

-- ============================================================
-- 13. RATE CARD AND PAYMENT PRIVACY
-- ============================================================
SELECT is(finance.rate_for('instructor',10), 6000000::bigint,
  'F: an instructor is NGN 50,000 plus NGN 1,000 for each of 10 students');
SELECT is(finance.rate_for('instructor',5,1,true), 3500000::bigint,
  'F: light mode is NGN 30,000 flat plus the per-student part');
SELECT is(finance.rate_for('instructor',10,1,false,100), 8500000::bigint,
  'F: the scarcity premium is capped at 50% of the fixed fee');
SELECT is(finance.rate_for('instructor',10,3), finance.rate_for('instructor',10,1),
  'F: a shared-course group pays the fixed fee once');
SELECT is(finance.rate_for('mentor',10,2), 9000000::bigint,
  'F: a mentor is NGN 35,000 plus NGN 1,000 per student, for each section');
SELECT is(finance.rate_for('moderator',3), 600000::bigint,
  'F: an Associate Moderator is NGN 2,000 for each blind re-mark');
SELECT is(finance.rate_for('build_fee',0), 5000000::bigint,
  'F: the course build fee is NGN 50,000 once');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000015', true, true);
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM finance.payments), 0::bigint,
  'F: a Registrar cannot read payments');
RESET ROLE;

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM finance.payments) > 0,
  'F: the Finance Officer reads payments');
RESET ROLE;

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000001', false, false);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM finance.payments) > 0,
  'F: a student reads their own payments');
SELECT is((SELECT count(*) FROM finance.payments WHERE payer_id <> auth.uid()), 0::bigint,
  'F: a student reads no other person''s payments');
SELECT is((SELECT count(*) FROM api.my_payments), (SELECT count(*) FROM finance.payments), 'F: the student payment view is their own');
RESET ROLE;

CREATE TEMP TABLE t_dpo_payment AS
SELECT id FROM finance.payments WHERE payer_id='f0000000-0000-0000-0000-000000000001' LIMIT 1;
GRANT SELECT ON t_dpo_payment TO authenticated;
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000008', true, true);
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM finance.payments), 0::bigint,
  'F: the DPO has no direct payment table policy');
SELECT throws_ok(format('SELECT finance.dpo_read_payment(%L)', (SELECT id FROM t_dpo_payment)),
  'The DPO reads payment data only inside an open rights or breach case',
  'F: the DPO cannot read a payment without an open case');
RESET ROLE;

INSERT INTO platform.rights_cases (user_id, request_type, status, due_at)
VALUES ('f0000000-0000-0000-0000-000000000001','access','open',now()+interval '30 days');
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000008', true, true);
SET LOCAL ROLE authenticated;
SELECT is((SELECT (finance.dpo_read_payment((SELECT id FROM t_dpo_payment))).id),
  (SELECT id FROM t_dpo_payment),
  'F: the DPO reads a payment inside an open rights case');
RESET ROLE;

SELECT ok(EXISTS (
  SELECT 1 FROM core.audit_log WHERE action='DPO_READ_PAYMENT'
), 'F: the DPO read is logged');


-- ============================================================
-- 14. MONEY-MOVING FUNCTIONS ARE NOT STUDENT-CALLABLE
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000006', true, true);
SELECT ok(finance.submit_scholarship_application(
  'f0000000-0000-0000-0000-000000000001',
  (SELECT id FROM finance.scholarship_catalogue WHERE code='ISOA-NEED-2027'),
  'f1111111-1111-1111-1111-111111111001'
) IS NOT NULL, 'F: a scholarship application can be resubmitted');
SELECT is((SELECT count(*) FROM finance.scholarship_applications
           WHERE catalogue_id=(SELECT id FROM finance.scholarship_catalogue WHERE code='ISOA-NEED-2027')
             AND person_id='f0000000-0000-0000-0000-000000000001'), 1::bigint,
  'F: resubmission updates one application, it does not duplicate it');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT is(length(finance.create_payment_link((SELECT id FROM t_sponsor_inv5))), 48,
  'F: a sponsor payment link carries a 24-byte token');
SELECT ok((SELECT expires_at > now() + interval '71 hours' FROM finance.payment_links ORDER BY created_at DESC LIMIT 1),
  'F: a sponsor payment link expires in 72 hours');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000001', false, false);
SELECT throws_ok(format('SELECT finance.confirm_payment(%L)', (SELECT id FROM t_p_bad)),
  'Only the Finance Officer confirms a payment',
  'F: a student cannot confirm a payment');
SELECT throws_ok($$
  SELECT finance.process_payment_event('evt-student','paystack',true,
    '{"reference":"forged","amount":1}'::jsonb)
$$, 'Only the gateway or the Finance Officer processes a payment event',
  'F: a student cannot forge a payment event');
SELECT throws_ok($$
  SELECT finance.issue_credit('f0000000-0000-0000-0000-000000000001','referral',999999)
$$, 'Only Finance or the Academic Director issues a credit',
  'F: a student cannot mint a credit');
SELECT throws_ok(format('SELECT finance.on_invoice_paid(%L)', (SELECT id FROM t_inv_adv)),
  'Only the Finance Officer marks an invoice paid',
  'F: a student cannot mark an invoice paid without a payment');
SELECT throws_ok($$
  SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','beginner',NULL,NULL,'EUR',1500)
$$, 'Only the Finance Officer sets the exchange rate',
  'F: a student cannot choose the exchange rate');

SET LOCAL ROLE anon;
SELECT ok((SELECT count(*) FROM api.public_fees) >= 2,
  'F: a visitor reads the current public fee schedule');
RESET ROLE;


-- ============================================================
-- 15. SPONSOR PAYMENT LINKS AND MANUAL TRANSFERS
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000013', false, false);
CREATE TEMP TABLE t_link_payment AS
SELECT finance.checkout_payment_link((
  SELECT token FROM finance.payment_links
  WHERE sponsor_invoice_id = (SELECT id FROM t_sponsor_inv5)
  ORDER BY created_at DESC LIMIT 1
)) AS id;
SELECT is((SELECT sponsor_invoice_id FROM finance.payments WHERE id=(SELECT id FROM t_link_payment)),
          (SELECT id FROM t_sponsor_inv5),
  'F: a payment link creates a payment for its sponsor invoice');
SELECT is((SELECT amount_minor FROM finance.payments WHERE id=(SELECT id FROM t_link_payment)),
          23750000::bigint,
  'F: a payment link charges the sponsor invoice total');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT finance.confirm_payment(
  (SELECT id FROM t_link_payment),
  (SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_link_payment)),
  (SELECT amount_minor FROM finance.payments WHERE id=(SELECT id FROM t_link_payment)),
  'NGN', 1
);
SELECT is((SELECT status FROM finance.sponsor_invoices WHERE id=(SELECT id FROM t_sponsor_inv5)), 'paid'::finance.sponsor_invoice_status,
  'F: a confirmed link payment marks the sponsor invoice paid');
SELECT is((SELECT status FROM finance.payment_links
           WHERE sponsor_invoice_id=(SELECT id FROM t_sponsor_inv5)
           ORDER BY created_at DESC LIMIT 1), 'used'::finance.payment_link_status,
  'F: a used payment link is closed');
SELECT is((SELECT status FROM admissions.sponsor_seats WHERE id='f4444444-4444-4444-4444-444444444001'), 'paid',
  'F: a paid sponsor invoice marks its seat block paid');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000001', false, false);
CREATE TEMP TABLE t_q_transfer AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','intermediate') AS id;
CREATE TEMP TABLE t_p_transfer AS
SELECT finance.checkout((SELECT id FROM t_q_transfer)) AS id;
CREATE TEMP TABLE t_proof AS
SELECT finance.submit_transfer_proof((SELECT id FROM t_p_transfer), 'transfer-proofs/f-001.pdf') AS id;
SELECT is((SELECT status FROM finance.payments WHERE id=(SELECT id FROM t_p_transfer)), 'awaiting_confirmation'::finance.payment_status,
  'F: a transfer proof puts the payment into awaiting confirmation');
SELECT is((SELECT due_by FROM finance.transfer_proofs WHERE id=(SELECT id FROM t_proof)),
          finance.add_working_days(now(), 2)::date,
  'F: Finance verifies a transfer proof within two working days');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT is(finance.verify_transfer_proof((SELECT id FROM t_proof), true),
          (SELECT id FROM t_p_transfer),
  'F: Finance verifies the transfer proof');
SELECT is((SELECT status FROM finance.payments WHERE id=(SELECT id FROM t_p_transfer)), 'confirmed'::finance.payment_status,
  'F: a verified transfer confirms the payment');
SELECT is((SELECT status FROM finance.transfer_proofs WHERE id=(SELECT id FROM t_proof)), 'verified'::finance.transfer_status,
  'F: the transfer proof records who verified it');
SELECT ok((SELECT verified_at IS NOT NULL AND verified_by='f0000000-0000-0000-0000-000000000003'
           FROM finance.transfer_proofs WHERE id=(SELECT id FROM t_proof)),
  'F: the transfer proof is stamped with the Finance Officer');
SELECT ok((SELECT EXISTS (SELECT 1 FROM finance.receipts WHERE payment_id=(SELECT id FROM t_p_transfer))),
  'F: a verified transfer produces a receipt');

-- ============================================================
-- 16. PAYSTACK-SHAPED WEBHOOKS
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000002', false, false);
CREATE TEMP TABLE t_q_nested AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000002','f1111111-1111-1111-1111-111111111002','advanced') AS id;
CREATE TEMP TABLE t_p_nested AS
SELECT finance.checkout((SELECT id FROM t_q_nested)) AS id;

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT is(finance.process_payment_event(
  'evt-f-nested','paystack',true,
  jsonb_build_object('event','charge.success','data',jsonb_build_object(
    'reference',(SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_nested)),
    'amount',(SELECT amount_minor FROM finance.payments WHERE id=(SELECT id FROM t_p_nested)),
    'currency','NGN','status','success'
  ))
), 'confirmed'::text,
  'F: a Paystack-shaped webhook with a nested data object is processed');
SELECT is((SELECT status FROM finance.payments WHERE id=(SELECT id FROM t_p_nested)), 'confirmed'::finance.payment_status,
  'F: the nested webhook confirms the payment');
SELECT is((SELECT payload->>'amount' FROM finance.payment_events WHERE event_id='evt-f-nested'),
          (SELECT amount_minor::text FROM finance.payments WHERE id=(SELECT id FROM t_p_nested)),
  'F: the sanitised event keeps the nested amount');
SELECT is((SELECT payload ? 'data' FROM finance.payment_events WHERE event_id='evt-f-nested'), false,
  'F: the raw nested payload is not stored');
SELECT is((SELECT payload ?| ARRAY['card','authorization','cvv','pan'] FROM finance.payment_events WHERE event_id='evt-f-nested'), false,
  'F: card data is stripped from a nested webhook');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000002', false, false);
CREATE TEMP TABLE t_q_nested_bad AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000002','f1111111-1111-1111-1111-111111111002','intermediate') AS id;
CREATE TEMP TABLE t_p_nested_bad AS
SELECT finance.checkout((SELECT id FROM t_q_nested_bad)) AS id;

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT is(finance.process_payment_event(
  'evt-f-nested-bad','paystack',true,
  jsonb_build_object('event','charge.success','data',jsonb_build_object(
    'reference',(SELECT gateway_ref FROM finance.payments WHERE id=(SELECT id FROM t_p_nested_bad)),
    'amount',(SELECT amount_minor + 1 FROM finance.payments WHERE id=(SELECT id FROM t_p_nested_bad)),
    'currency','NGN','status','success'
  ))
), 'amount_mismatch'::text,
  'F: a nested webhook whose amount differs from the quote is rejected');
SELECT is((SELECT status FROM finance.payments WHERE id=(SELECT id FROM t_p_nested_bad)), 'pending'::finance.payment_status,
  'F: an amount mismatch leaves the payment pending');
SELECT is((SELECT outcome FROM finance.payment_events WHERE event_id='evt-f-nested-bad'), 'amount_mismatch'::text,
  'F: an amount mismatch is logged on the event');

-- ============================================================
-- 17. FIXED USD QUOTES CONVERT SCHOLARSHIPS AT THE MARKET RATE
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000001', false, false);
CREATE TEMP TABLE t_q_usd_award AS
SELECT finance.quote('f0000000-0000-0000-0000-000000000001','f1111111-1111-1111-1111-111111111001','beginner',NULL,NULL,'USD') AS id;
SELECT is((SELECT (lines->>'fixed_usd')::boolean FROM finance.quotes WHERE id=(SELECT id FROM t_q_usd_award)), true,
  'F: the USD price stays fixed when a scholarship is applied');
SELECT is((SELECT fx_rate FROM finance.quotes WHERE id=(SELECT id FROM t_q_usd_award)), finance.fx_rate('USD/NGN'),
  'F: a fixed USD quote stores the market rate for reporting');
SELECT is((SELECT scholarship_minor FROM finance.quotes WHERE id=(SELECT id FROM t_q_usd_award)),
          round(4800000 / finance.fx_rate('USD/NGN'))::bigint,
  'F: an NGN scholarship is converted into the quote currency');
SELECT ok((SELECT total_minor > 0 AND total_minor < 6000 FROM finance.quotes WHERE id=(SELECT id FROM t_q_usd_award)),
  'F: a scholarship does not wipe out a fixed USD fee through a one-to-one conversion');

-- ============================================================
-- 18. REPEAT FEE AND PROVISIONAL PREPAY CREDIT
-- ============================================================
CREATE TEMP TABLE t_run_repeat AS
WITH ins AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, ends_on, status, kind)
  VALUES ((SELECT id FROM t_cohort),(SELECT family_id FROM t_family),(SELECT id FROM t_intake),
          'beginner',CURRENT_DATE+200,CURRENT_DATE+290,'planned','repeat')
  RETURNING id
) SELECT id FROM ins;
INSERT INTO admissions.applications (id, applicant_id, family_id, level_run_id, entry_level, status, country_code)
VALUES ('f1111111-1111-1111-1111-111111111004','f0000000-0000-0000-0000-000000000017',
        (SELECT family_id FROM t_family),(SELECT id FROM t_run_repeat),'beginner','admitted','NG');
INSERT INTO admissions.offers (application_id, applicant_id, expires_at, accepted_at, terms_version, weekly_effort_hours)
VALUES ('f1111111-1111-1111-1111-111111111004','f0000000-0000-0000-0000-000000000017',
        now()+interval '7 days',now(),'v1',10);
INSERT INTO admissions.enrolments (student_id, application_id, offer_id, programme_id, family_id, level_run_id, first_installment_paid_at)
VALUES ('f0000000-0000-0000-0000-000000000017','f1111111-1111-1111-1111-111111111004',
        (SELECT id FROM admissions.offers WHERE application_id='f1111111-1111-1111-1111-111111111004'),
        (SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),(SELECT id FROM t_run_repeat),now());
INSERT INTO academic.student_level_progress (student_id, programme_id, family_id, level, level_run_id, status, access, result)
VALUES ('f0000000-0000-0000-0000-000000000017',(SELECT programme_id FROM t_family),
        (SELECT family_id FROM t_family),'beginner',(SELECT id FROM t_run_repeat),'active','restricted','failed');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
CREATE TEMP TABLE t_repeat_credit AS
SELECT finance.issue_credit('f0000000-0000-0000-0000-000000000017','provisional_prepay',1000000,'NGN','repeat-test',12) AS id;
CREATE TEMP TABLE t_repeat_invoice AS
SELECT finance.issue_repeat_invoice('f1111111-1111-1111-1111-111111111004','beginner',CURRENT_DATE+7) AS id;
SELECT is((SELECT total_minor FROM finance.invoices WHERE id=(SELECT id FROM t_repeat_invoice)), 2500000::bigint,
  'F: a repeat fee is 50% of the level fee');
SELECT is((SELECT amount_paid_minor FROM finance.invoices WHERE id=(SELECT id FROM t_repeat_invoice)), 1000000::bigint,
  'F: a provisional prepay credit is applied to the repeat invoice');
SELECT is((SELECT status FROM finance.invoices WHERE id=(SELECT id FROM t_repeat_invoice)), 'part_paid'::finance.invoice_status,
  'F: the repeat invoice records the part payment');
SELECT is((SELECT lines_snapshot->>'repeat' FROM finance.invoices WHERE id=(SELECT id FROM t_repeat_invoice)), 'true',
  'F: the repeat invoice is marked as a repeat');
SELECT is((SELECT (lines_snapshot->>'repeat_fee_pct')::int FROM finance.invoices WHERE id=(SELECT id FROM t_repeat_invoice)), 50,
  'F: the repeat invoice records the repeat percentage');
SELECT is((SELECT status FROM finance.credits WHERE id=(SELECT id FROM t_repeat_credit)), 'applied'::finance.credit_status,
  'F: the provisional prepay credit is consumed');
SELECT is((SELECT applied_invoice_id FROM finance.credits WHERE id=(SELECT id FROM t_repeat_credit)), (SELECT id FROM t_repeat_invoice),
  'F: the credit records the repeat invoice it paid');
SELECT is(finance.issue_repeat_invoice('f1111111-1111-1111-1111-111111111004','beginner',CURRENT_DATE+7),
          (SELECT id FROM t_repeat_invoice),
  'F: issuing the same repeat invoice twice returns the same invoice');

INSERT INTO finance.payments (invoice_id, payer_id, gateway, gateway_ref, amount_minor, currency, status, method, idempotency_key)
VALUES ((SELECT id FROM t_repeat_invoice),'f0000000-0000-0000-0000-000000000017','paystack',
        gen_random_uuid()::text,1500000,'NGN','pending','card','repeat-remainder');
SELECT finance.confirm_payment(
  (SELECT id FROM finance.payments WHERE idempotency_key='repeat-remainder'),
  (SELECT gateway_ref FROM finance.payments WHERE idempotency_key='repeat-remainder'),
  1500000,'NGN',1
);
SELECT is((SELECT status FROM finance.invoices WHERE id=(SELECT id FROM t_repeat_invoice)), 'paid'::finance.invoice_status,
  'F: the remaining repeat fee can be paid');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000017', false, false);
SELECT throws_ok($$ SELECT finance.issue_repeat_invoice('f1111111-1111-1111-1111-111111111004','beginner') $$,
  'Only the Finance Officer issues a repeat invoice',
  'F: a student cannot issue a repeat invoice');

SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT throws_ok($$ SELECT finance.issue_repeat_invoice('f1111111-1111-1111-1111-111111111001','beginner') $$,
  'A repeat fee needs a failed attempt at this level',
  'F: a repeat fee needs a failed attempt at the same level');

-- ============================================================
-- 19. COURSE BUILD FEE IS PAID ONCE
-- ============================================================
SELECT pg_temp.as_user('f0000000-0000-0000-0000-000000000003', true, true);
SELECT is((SELECT count(*) FROM finance.run_costs
           WHERE level_run_id=(SELECT id FROM t_run) AND item='build_fee'), 1::bigint,
  'F: the first completed run pays the build fee once');
SELECT is((SELECT amount_minor FROM finance.run_costs
           WHERE level_run_id=(SELECT id FROM t_run) AND item='build_fee'), 5000000::bigint,
  'F: the build fee is NGN 50,000');
SELECT is((SELECT user_id FROM finance.run_costs
           WHERE level_run_id=(SELECT id FROM t_run) AND item='build_fee'), 'f0000000-0000-0000-0000-000000000009'::uuid,
  'F: the build fee is paid to the course owner');

CREATE TEMP TABLE t_run_second AS
WITH ins AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, ends_on, status, kind)
  VALUES ((SELECT id FROM t_cohort),(SELECT family_id FROM t_family),(SELECT id FROM t_intake),
          'intermediate',CURRENT_DATE+300,CURRENT_DATE+390,'planned','repeat')
  RETURNING id
) SELECT id FROM ins;
INSERT INTO delivery.assignments (user_id, role, level_run_id, course_id, status, proposed_by, premium_pct, accepted_at, confirmed_at)
VALUES ('f0000000-0000-0000-0000-000000000009','instructor',(SELECT id FROM t_run_second),(SELECT id FROM t_course),
        'confirmed','00000000-0000-0000-0000-000000000001',0,now(),now());
INSERT INTO assessment.level_results (student_id, level_run_id, result, band, final_at)
VALUES ('f0000000-0000-0000-0000-000000000001',(SELECT id FROM t_run_second),'passed','pass',now());
SELECT ok(finance.compute_run_cost((SELECT id FROM t_run_second)) > 0,
  'F: the second run computes its pay');
SELECT is((SELECT count(*) FROM finance.run_costs
           WHERE level_run_id=(SELECT id FROM t_run_second) AND item='build_fee'), 0::bigint,
  'F: the build fee is not paid again on a later run of the same course');

-- ============================================================
-- 20. FINANCE REPORTS FOR SM-H
-- ============================================================
SELECT ok((SELECT count(*) FROM api.report_finance_revenue_by_intake) > 0,
  'F: revenue per intake is reportable');
SELECT ok((SELECT count(*) FROM api.report_finance_repeat_revenue) > 0,
  'F: repeat revenue is reportable');
SELECT ok((SELECT count(*) FROM api.report_finance_refunds_by_basis) > 0,
  'F: refunds by basis are reportable');
SELECT ok((SELECT count(*) FROM api.report_finance_credits_outstanding) > 0,
  'F: outstanding credits are reportable');
SELECT ok((SELECT count(*) FROM api.report_finance_reconciliation_ageing) > 0,
  'F: reconciliation ageing is reportable');
SELECT ok((SELECT count(*) FROM api.report_finance_dispute_outcomes) > 0,
  'F: dispute outcomes are reportable');
SELECT ok((SELECT count(*) FROM api.report_finance_scholarship_spend) > 0,
  'F: scholarship spend against the cap is reportable');
SELECT ok((SELECT count(*) FROM api.report_finance_run_cost) > 0,
  'F: cost per run is reportable');
SELECT ok((SELECT count(*) FROM api.report_finance_run_margin) > 0,
  'F: margin per run is reportable');
SELECT ok((SELECT count(*) FROM api.report_finance_payout_totals) > 0,
  'F: payout totals are reportable');

SELECT * FROM finish();
ROLLBACK;

