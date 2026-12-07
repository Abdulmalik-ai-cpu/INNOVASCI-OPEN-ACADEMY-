-- pgTAP tests for SM-F: fees, quotes, payments, refunds, credits,
-- scholarships, promotions, reconciliation and payouts.
-- Run after migrations and the catalogue seed.
BEGIN;

SELECT no_plan();

-- ============================================================
-- FIXTURES
-- ============================================================
CREATE OR REPLACE FUNCTION pg_temp.as_user(
  p_user uuid,
  p_staff boolean DEFAULT false,
  p_mfa boolean DEFAULT false
)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  PERFORM set_config('request.jwt.claim.sub', COALESCE(p_user::text, ''), true);
  PERFORM set_config(
    'request.jwt.claims',
    jsonb_build_object(
      'sub', p_user,
      'staff', p_staff,
      'mfa_verified', p_mfa,
      'aal', CASE WHEN p_mfa THEN 'aal2' ELSE 'aal1' END,
      'amr', CASE WHEN p_mfa THEN '{"webauthn"}'::text[] ELSE '{}'::text[] END
    )::text,
    true
  );
END;
$$;

SELECT pg_temp.as_user('00000000-0000-0000-0000-000000000001', true, true);

CREATE TEMP TABLE f_fam AS
SELECT f.id AS family_id, p.id AS programme_id
FROM org.programme_families f
JOIN org.programmes p ON p.family_id = f.id
WHERE f.code = 'CLS-01';

CREATE TEMP TABLE f_intake AS
WITH ins AS (
  INSERT INTO academic.intakes (label, starts_on, status)
  VALUES ('SM-F Test Intake', CURRENT_DATE + 60, 'open')
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE f_cohort AS
WITH ins AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  SELECT (SELECT programme_id FROM f_fam), (SELECT id FROM f_intake), 'active'
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE f_run AS
WITH ins AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, kind)
  SELECT (SELECT id FROM f_cohort), (SELECT family_id FROM f_fam), (SELECT id FROM f_intake),
         'beginner', CURRENT_DATE + 30, 'new_beginner'
  RETURNING id
)
SELECT id FROM ins;

INSERT INTO auth.users (id, email, email_confirmed_at, raw_user_meta_data, raw_app_meta_data, created_at, updated_at)
VALUES
  ('f1111111-1111-1111-1111-111111111111', 'f-student1@test.local', now(), '{"legal_name":"Finance Student One"}', '{}', now(), now()),
  ('f2222222-2222-2222-2222-222222222222', 'f-student2@test.local', now(), '{"legal_name":"Finance Student Two"}', '{}', now(), now()),
  ('f3333333-3333-3333-3333-333333333333', 'f-finance@test.local', now(), '{"legal_name":"Finance Officer","is_staff":true}', '{}', now(), now()),
  ('f4444444-4444-4444-4444-444444444444', 'f-director@test.local', now(), '{"legal_name":"Academic Director","is_staff":true}', '{}', now(), now()),
  ('f5555555-5555-5555-5555-555555555555', 'f-dpo@test.local', now(), '{"legal_name":"DPO","is_staff":true}', '{}', now(), now()),
  ('f6666666-6666-6666-6666-666666666666', 'f-instructor@test.local', now(), '{"legal_name":"Instructor","is_staff":true}', '{}', now(), now()),
  ('f7777777-7777-7777-7777-777777777777', 'f-mentor@test.local', now(), '{"legal_name":"Mentor","is_staff":true}', '{}', now(), now()),
  ('f8888888-8888-8888-8888-888888888888', 'f-moderator@test.local', now(), '{"legal_name":"Moderator","is_staff":true}', '{}', now(), now()),
  ('f9999999-9999-9999-9999-999999999999', 'f-sponsor@test.local', now(), '{"legal_name":"Sponsor Partner"}', '{}', now(), now());

INSERT INTO core.profiles (user_id, legal_name, kind, country_code) VALUES
  ('f1111111-1111-1111-1111-111111111111', 'Finance Student One', 'student', 'NG'),
  ('f2222222-2222-2222-2222-222222222222', 'Finance Student Two', 'student', 'NG')
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, assigned_by, status)
VALUES
  ('f3333333-3333-3333-3333-333333333333', 'FinanceOfficer', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active'),
  ('f4444444-4444-4444-4444-444444444444', 'AcademicDirector', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active'),
  ('f5555555-5555-5555-5555-555555555555', 'DataProtectionOfficer', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active')
ON CONFLICT DO NOTHING;

CREATE TEMP TABLE f_app AS
WITH ins AS (
  INSERT INTO admissions.applications (applicant_id, family_id, level_run_id, entry_level, status)
  SELECT 'f1111111-1111-1111-1111-111111111111', (SELECT family_id FROM f_fam),
         (SELECT id FROM f_run), 'beginner', 'admitted'
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE f_offer AS
WITH ins AS (
  INSERT INTO admissions.offers (
    application_id, applicant_id, expires_at, terms_version, weekly_effort_hours, accepted_at
  )
  SELECT (SELECT id FROM f_app), 'f1111111-1111-1111-1111-111111111111',
         now() + interval '30 days', 'v1', 10, now()
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE f_enrol AS
WITH ins AS (
  INSERT INTO admissions.enrolments (
    student_id, application_id, offer_id, programme_id, family_id, level_run_id,
    first_installment_paid_at
  )
  SELECT 'f1111111-1111-1111-1111-111111111111', (SELECT id FROM f_app),
         (SELECT id FROM f_offer), (SELECT programme_id FROM f_fam),
         (SELECT family_id FROM f_fam), (SELECT id FROM f_run), now()
  RETURNING id
)
SELECT id FROM ins;

INSERT INTO finance.fee_lines (scope_type, scope_id, level, currency, amount_minor, version, created_by, reason)
VALUES
  (NULL, NULL, 'beginner', 'NGN', 5000000, 1, '00000000-0000-0000-0000-000000000001', 'SM-F seed'),
  (NULL, NULL, 'intermediate', 'NGN', 5000000, 1, '00000000-0000-0000-0000-000000000001', 'SM-F seed'),
  (NULL, NULL, 'advanced', 'NGN', 5000000, 1, '00000000-0000-0000-0000-000000000001', 'SM-F seed'),
  (NULL, NULL, 'beginner', 'USD', 6000, 1, '00000000-0000-0000-0000-000000000001', 'SM-F seed'),
  (NULL, NULL, 'intermediate', 'USD', 6000, 1, '00000000-0000-0000-0000-000000000001', 'SM-F seed'),
  (NULL, NULL, 'advanced', 'USD', 6000, 1, '00000000-0000-0000-0000-000000000001', 'SM-F seed')
ON CONFLICT (scope_type, scope_id, level, currency, version) DO NOTHING;

INSERT INTO finance.fx_rates (pair, rate, set_by)
VALUES ('USDNGN', 1500, '00000000-0000-0000-0000-000000000001');

INSERT INTO finance.consumer_rules (country_code, cooling_off_days, refund_min_pct)
VALUES ('GB', 14, 14), ('NG', 14, 0)
ON CONFLICT (country_code) DO NOTHING;

DELETE FROM finance.rate_card;
INSERT INTO finance.rate_card (role, item, amount_minor, per_student_minor, light_flat_minor)
VALUES
  ('instructor', 'course', 5000000, 100000, 3000000),
  ('mentor', 'section', 3500000, 100000, NULL),
  ('associate_moderator', 'remark', 200000, 0, NULL),
  ('build_fee', 'course', 5000000, 0, NULL);

UPDATE platform.gates
SET passed_at = now(), passed_by = '00000000-0000-0000-0000-000000000001'
WHERE gate IN ('L2', 'L4');

-- ============================================================
-- 1. NO CARD DATA
-- ============================================================
SELECT is(
  (SELECT count(*) FROM information_schema.columns
   WHERE table_schema = 'finance'
     AND column_name ~* '(card|pan|cvv|cvc|expiry)'),
  0::bigint,
  'no finance table stores a card number or card security code'
);

-- ============================================================
-- 2. CHECKOUT AMOUNT, CURRENCY AND STORED FX
-- ============================================================
CREATE TEMP TABLE f_q_ngn AS
SELECT finance.quote(
  'f1111111-1111-1111-1111-111111111111', NULL, 'beginner', NULL, NULL, 'NGN'
) AS id;

SELECT is(
  (SELECT total_minor FROM finance.quotes WHERE id = (SELECT id FROM f_q_ngn)),
  5000000::bigint,
  'the NGN quote equals the fee line'
);
SELECT is(
  (SELECT fx_rate_used FROM finance.quotes WHERE id = (SELECT id FROM f_q_ngn)),
  1::numeric,
  'the NGN quote stores a rate of 1'
);

CREATE TEMP TABLE f_p_ngn AS
SELECT finance.create_checkout((SELECT id FROM f_q_ngn)) AS id;

SELECT is(
  (SELECT p.amount_minor FROM finance.payments p WHERE p.id = (SELECT id FROM f_p_ngn)),
  (SELECT q.total_minor FROM finance.quotes q WHERE q.id = (SELECT id FROM f_q_ngn)),
  'the checkout amount equals the quoted amount'
);
SELECT is(
  (SELECT p.fx_rate_used FROM finance.payments p WHERE p.id = (SELECT id FROM f_p_ngn)),
  (SELECT q.fx_rate_used FROM finance.quotes q WHERE q.id = (SELECT id FROM f_q_ngn)),
  'the payment stores the quote fx rate'
);

CREATE TEMP TABLE f_q_usd AS
SELECT finance.quote(
  'f1111111-1111-1111-1111-111111111111', NULL, 'beginner', NULL, NULL, 'USD'
) AS id;

SELECT is(
  (SELECT total_minor FROM finance.quotes WHERE id = (SELECT id FROM f_q_usd)),
  6000::bigint,
  'the USD quote uses the fixed USD fee line'
);
SELECT throws_ok(
  $$SELECT finance.quote('f1111111-1111-1111-1111-111111111111', NULL, 'beginner', NULL, NULL, 'EUR')$$,
  NULL, NULL,
  'a currency other than NGN or USD cannot be quoted'
);

-- ============================================================
-- 3. WEBHOOK REPLAY, BAD SIGNATURE AND POLL
-- ============================================================
SELECT ok(
  finance.process_payment_event(
    'evt-fin-1', (SELECT id FROM f_p_ngn), true, '{"status":"success"}'::jsonb
  ),
  'a valid webhook event is processed'
);
SELECT is(
  (SELECT status FROM finance.payments WHERE id = (SELECT id FROM f_p_ngn)),
  'confirmed'::finance.payment_status,
  'the payment is confirmed'
);
SELECT ok(
  NOT finance.process_payment_event(
    'evt-fin-1', (SELECT id FROM f_p_ngn), true, '{"status":"success"}'::jsonb
  ),
  'a replayed event changes nothing'
);
SELECT is(
  (SELECT count(*) FROM finance.payment_events WHERE event_id = 'evt-fin-1'),
  1::bigint,
  'a replayed event is stored only once'
);

CREATE TEMP TABLE f_inv_receipt AS
SELECT finance.issue_invoice(
  (SELECT id FROM f_enrol), 'beginner', 1, (SELECT id FROM f_q_ngn), CURRENT_DATE + 7
) AS id;

CREATE TEMP TABLE f_p_receipt AS
WITH ins AS (
  INSERT INTO finance.payments (invoice_id, gateway, gateway_ref, amount_minor, currency, status)
  VALUES ((SELECT id FROM f_inv_receipt), 'paystack', 'ref:receipt', 5000000, 'NGN', 'pending')
  RETURNING id
)
SELECT id FROM ins;

SELECT ok(
  finance.process_payment_event('evt-receipt-1', (SELECT id FROM f_p_receipt), true, '{"status":"success"}'::jsonb),
  'a confirmed invoice payment is processed'
);
SELECT is(
  (SELECT count(*) FROM finance.receipts WHERE payment_id = (SELECT id FROM f_p_receipt)),
  1::bigint,
  'a confirmed invoice payment creates one receipt'
);
SELECT ok(
  NOT finance.process_payment_event('evt-receipt-1', (SELECT id FROM f_p_receipt), true, '{"status":"success"}'::jsonb),
  'a replayed invoice event changes nothing'
);
SELECT is(
  (SELECT count(*) FROM finance.receipts WHERE payment_id = (SELECT id FROM f_p_receipt)),
  1::bigint,
  'a replayed event does not create a second receipt'
);

CREATE TEMP TABLE f_p_bad AS
SELECT finance.create_checkout(
  finance.quote('f1111111-1111-1111-1111-111111111111', NULL, 'beginner', NULL, NULL, 'NGN')
) AS id;

SELECT ok(
  NOT finance.process_payment_event(
    'evt-bad-1', (SELECT id FROM f_p_bad), false, '{"status":"success"}'::jsonb
  ),
  'a bad signature is rejected'
);
SELECT is(
  (SELECT status FROM finance.payments WHERE id = (SELECT id FROM f_p_bad)),
  'pending'::finance.payment_status,
  'a bad signature does not change the payment'
);
SELECT is(
  (SELECT count(*) FROM finance.payment_events
   WHERE event_id = 'evt-bad-1' AND signature_ok = false),
  1::bigint,
  'a bad signature is logged'
);

CREATE TEMP TABLE f_p_poll AS
SELECT finance.create_checkout(
  finance.quote('f1111111-1111-1111-1111-111111111111', NULL, 'beginner', NULL, NULL, 'NGN')
) AS id;

UPDATE finance.payments
SET created_at = now() - interval '20 minutes'
WHERE id = (SELECT id FROM f_p_poll);

SELECT ok(finance.poll_pending_payments() >= 1, 'the poll recovers a missed webhook');
SELECT is(
  (SELECT status FROM finance.payments WHERE id = (SELECT id FROM f_p_poll)),
  'confirmed'::finance.payment_status,
  'the polled payment is confirmed'
);

-- ============================================================
-- 4. FEE CHANGE APPROVAL AND INVOICE IMMUTABILITY
-- ============================================================
CREATE TEMP TABLE f_inv AS
SELECT finance.issue_invoice(
  (SELECT id FROM f_enrol), 'beginner', 1, (SELECT id FROM f_q_ngn), CURRENT_DATE + 7
) AS id;

SELECT throws_ok(
  $$INSERT INTO finance.fee_lines (scope_type, scope_id, level, currency, amount_minor, version, created_by, effective_from)
    VALUES (NULL, NULL, 'beginner', 'NGN', 7000000, 2, '00000000-0000-0000-0000-000000000001', now() + interval '10 years')$$,
  NULL, NULL,
  'a fee change above 20 percent without Academic Director approval is refused'
);

SELECT lives_ok(
  $$INSERT INTO finance.fee_lines (scope_type, scope_id, level, currency, amount_minor, version, created_by, approved_by, effective_from)
    VALUES (NULL, NULL, 'beginner', 'NGN', 7000000, 2, '00000000-0000-0000-0000-000000000001',
            'f4444444-4444-4444-4444-444444444444', now() + interval '10 years')$$,
  'an approved fee change is accepted'
);

SELECT is(
  (SELECT (lines_snapshot ->> 'base_minor')::bigint FROM finance.invoices WHERE id = (SELECT id FROM f_inv)),
  5000000::bigint,
  'an existing invoice keeps its original fee snapshot'
);

-- ============================================================
-- 5. ACCESS, REMINDERS AND RESTRICTION
-- ============================================================
SELECT is(finance.reminder_stage((SELECT id FROM f_inv)), 7, 'a reminder is due at 7 days');

UPDATE finance.invoices SET due_on = CURRENT_DATE + 3 WHERE id = (SELECT id FROM f_inv);
SELECT is(finance.reminder_stage((SELECT id FROM f_inv)), 3, 'a reminder is due at 3 days');
UPDATE finance.invoices SET due_on = CURRENT_DATE + 1 WHERE id = (SELECT id FROM f_inv);
SELECT is(finance.reminder_stage((SELECT id FROM f_inv)), 1, 'a reminder is due at 1 day');

UPDATE finance.invoices SET due_on = CURRENT_DATE - 2 WHERE id = (SELECT id FROM f_inv);
SELECT is(
  finance.access_state((SELECT id FROM f_enrol), 'beginner'),
  'fee_cleared'::academic.access_state,
  'access is not restricted inside the 3-day grace period'
);

UPDATE finance.invoices SET due_on = CURRENT_DATE - 4 WHERE id = (SELECT id FROM f_inv);
SELECT is(
  finance.access_state((SELECT id FROM f_enrol), 'beginner'),
  'restricted'::academic.access_state,
  'access is restricted 3 days after the due date'
);

INSERT INTO finance.payments (invoice_id, gateway, gateway_ref, amount_minor, currency, status)
VALUES ((SELECT id FROM f_inv), 'paystack', 'ref:awaiting', 5000000, 'NGN', 'awaiting_confirmation');
SELECT is(
  finance.access_state((SELECT id FROM f_enrol), 'beginner'),
  'fee_cleared'::academic.access_state,
  'a payment awaiting confirmation does not restrict access'
);

UPDATE finance.invoices SET status = 'paid' WHERE id = (SELECT id FROM f_inv);
SELECT is(
  finance.access_state((SELECT id FROM f_enrol), 'beginner'),
  'fee_cleared'::academic.access_state,
  'a paid instalment clears access'
);

-- ============================================================
-- 6. REFUNDS
-- ============================================================
CREATE TEMP TABLE f_p_ref AS
SELECT id FROM finance.payments WHERE id = (SELECT id FROM f_p_ngn);

SELECT is(
  (SELECT amount_minor FROM finance.refund_quote((SELECT id FROM f_p_ref), 'band', 'NG', false, NULL)),
  5000000::bigint,
  'a refund before the level starts is 100 percent'
);
SELECT is(
  (SELECT applied_pct FROM finance.refund_quote((SELECT id FROM f_p_ref), 'band', 'GB', true, 10)),
  50::numeric,
  'the longer of the 50 percent band and the 14 percent country minimum is used'
);
SELECT is(
  (SELECT applied_pct FROM finance.refund_quote((SELECT id FROM f_p_ref), 'band', 'GB', true, 30)),
  14::numeric,
  'the country minimum applies when the band is zero'
);
SELECT is(
  (SELECT applied_pct FROM finance.refund_quote((SELECT id FROM f_p_ref), 'postponement', 'NG', true, 30)),
  100::numeric,
  'a postponement refund is 100 percent outside the bands'
);

CREATE TEMP TABLE f_ref AS
SELECT finance.execute_refund((SELECT id FROM f_p_ref), 'band', 'GB', true, 10) AS id;
SELECT ok(
  (SELECT executed_at <= approved_at + interval '10 days' FROM finance.refunds WHERE id = (SELECT id FROM f_ref)),
  'a refund executes within 10 days of approval'
);

-- ============================================================
-- 7. MOVE PRICE LOCK AND CREDIT
-- ============================================================
CREATE TEMP TABLE f_fee_old AS
SELECT id FROM finance.fee_lines WHERE level = 'beginner' AND currency = 'NGN' AND version = 1;
CREATE TEMP TABLE f_fee_new AS
SELECT id FROM finance.fee_lines WHERE level = 'beginner' AND currency = 'NGN' AND version = 2;

SELECT lives_ok(
  $$SELECT finance.price_lock_for_move(
      (SELECT id FROM f_enrol), 'beginner', (SELECT id FROM f_fee_old), (SELECT id FROM f_fee_new))$$,
  'a move records a price lock'
);
SELECT is(
  (SELECT fee_line_id FROM finance.price_locks
   WHERE enrolment_id = (SELECT id FROM f_enrol) AND level = 'beginner'),
  (SELECT id FROM f_fee_old),
  'a moved student is locked to the lower fee'
);
SELECT is(
  (SELECT amount_minor FROM finance.credits
   WHERE holder_id = 'f1111111-1111-1111-1111-111111111111'
     AND kind = 'price_difference'),
  2000000::bigint,
  'the price difference is credited'
);

-- ============================================================
-- 8. PROMOTIONS AND SCHOLARSHIPS
-- ============================================================
INSERT INTO finance.promo_codes (code, kind, value, active, created_by)
VALUES ('TEN', 'percent', 10, true, '00000000-0000-0000-0000-000000000001');

CREATE TEMP TABLE f_q_promo AS
SELECT finance.quote(
  'f1111111-1111-1111-1111-111111111111', NULL, 'beginner', 'TEN', NULL, 'NGN'
) AS id;
SELECT is(
  (SELECT total_minor FROM finance.quotes WHERE id = (SELECT id FROM f_q_promo)),
  4500000::bigint,
  'a 10 percent promotion reduces the payment'
);

SELECT throws_ok(
  $$INSERT INTO finance.promo_codes (code, kind, value, active, created_by)
    VALUES ('THIRTY', 'percent', 30, true, '00000000-0000-0000-0000-000000000001')$$,
  NULL, NULL,
  'a promotion above 20 percent cannot be activated without Academic Director approval'
);

SELECT lives_ok(
  $$INSERT INTO finance.promo_codes (code, kind, value, active, created_by, approved_by)
    VALUES ('THIRTY', 'percent', 30, true, '00000000-0000-0000-0000-000000000001',
            'f4444444-4444-4444-4444-444444444444')$$,
  'an approved promotion above 20 percent is accepted'
);

INSERT INTO finance.scholarship_catalogue (code, name, kind, value)
VALUES ('NEED80', 'Need 80', 'percent', 80);

SELECT throws_ok(
  $$SELECT finance.quote(
      'f1111111-1111-1111-1111-111111111111', NULL, 'beginner', 'THIRTY', NULL, 'NGN',
      NULL, NULL, (SELECT id FROM finance.scholarship_catalogue WHERE code = 'NEED80'))$$,
  NULL, NULL,
  'promotions and scholarships together cannot exceed 100 percent'
);

SELECT throws_ok(
  $$SELECT finance.quote(
      'f1111111-1111-1111-1111-111111111111', NULL, 'beginner', 'TEN', NULL, 'NGN',
      NULL, NULL, NULL, 100000)$$,
  NULL, NULL,
  'referral credit does not stack with a promotion'
);

-- ============================================================
-- 9. PAYOUTS
-- ============================================================
INSERT INTO finance.payable_items (user_id, role, level_run_id, amount_minor, period_start, period_end)
VALUES ('f6666666-6666-6666-6666-666666666666', 'instructor', (SELECT id FROM f_run),
        6000000, CURRENT_DATE - 30, CURRENT_DATE);

SELECT pg_temp.as_user('f3333333-3333-3333-3333-333333333333', true, true);
CREATE TEMP TABLE f_batch AS
SELECT finance.build_payout_batch(CURRENT_DATE - 30, CURRENT_DATE) AS id;

SELECT is(
  (SELECT status FROM finance.payout_batches WHERE id = (SELECT id FROM f_batch)),
  'prepared'::finance.payout_status,
  'the Finance Officer prepares the batch'
);
SELECT is(
  (SELECT count(*) FROM finance.payout_lines WHERE batch_id = (SELECT id FROM f_batch)),
  (SELECT count(DISTINCT user_id) FROM finance.payable_items
   WHERE period_start >= CURRENT_DATE - 30 AND period_end <= CURRENT_DATE),
  'every payee has a payout line'
);
SELECT is(
  (SELECT count(*) FROM finance.payout_statements s
   JOIN finance.payout_lines l ON l.id = s.payout_line_id
   WHERE l.batch_id = (SELECT id FROM f_batch)),
  (SELECT count(*) FROM finance.payout_lines WHERE batch_id = (SELECT id FROM f_batch)),
  'every payout line has a statement'
);
SELECT throws_ok(
  format('SELECT finance.approve_payout_batch(%L)', (SELECT id FROM f_batch)),
  NULL, NULL,
  'the preparer cannot approve the batch'
);

SELECT pg_temp.as_user('f4444444-4444-4444-4444-444444444444', true, true);
SELECT lives_ok(
  format('SELECT finance.approve_payout_batch(%L)', (SELECT id FROM f_batch)),
  'a different person approves the batch'
);

UPDATE platform.gates SET passed_at = NULL WHERE gate = 'L4';
SELECT pg_temp.as_user('f3333333-3333-3333-3333-333333333333', true, true);
SELECT throws_ok(
  format('SELECT finance.build_payout_batch(%L, %L)', CURRENT_DATE - 30, CURRENT_DATE),
  NULL, NULL,
  'no payout batch can be prepared before Gate L4 passes'
);

-- ============================================================
-- 10. NUMBERING
-- ============================================================
SELECT is(
  finance.next_document_number('INV', 2099),
  'INV-2099-000001',
  'the first invoice number is 000001'
);
SELECT is(
  finance.next_document_number('INV', 2099),
  'INV-2099-000002',
  'the second invoice number is 000002'
);
SELECT is(
  finance.next_document_number('INV', 2099),
  'INV-2099-000003',
  'invoice numbers are gap-free'
);
SELECT is(
  (SELECT count(DISTINCT number) FROM finance.invoices),
  (SELECT count(*) FROM finance.invoices),
  'invoice numbers are unique'
);

-- ============================================================
-- 11. RECONCILIATION AND DISPUTES
-- ============================================================
CREATE TEMP TABLE f_settle AS
WITH ins AS (
  INSERT INTO finance.settlements (settlement_date, gateway, total_minor)
  VALUES ((SELECT created_at::date FROM finance.payments WHERE id = (SELECT id FROM f_p_ngn)),
          'paystack', 0)
  RETURNING id
)
SELECT id FROM ins;

SELECT is(finance.reconcile((SELECT id FROM f_settle)), 1, 'a settlement mismatch raises a case');
SELECT is(
  (SELECT count(*) FROM finance.reconciliation_items WHERE settlement_id = (SELECT id FROM f_settle)),
  1::bigint,
  'the mismatch case is stored'
);

CREATE TEMP TABLE f_p_inv AS
WITH ins AS (
  INSERT INTO finance.payments (invoice_id, gateway, gateway_ref, amount_minor, currency, status)
  VALUES ((SELECT id FROM f_inv), 'paystack', 'ref:dispute', 5000000, 'NGN', 'confirmed')
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE f_disp_old AS
WITH ins AS (
  INSERT INTO finance.disputes (payment_id, opened_at, status)
  VALUES ((SELECT id FROM f_p_inv), now() - interval '8 days', 'open')
  RETURNING id
)
SELECT id FROM ins;
SELECT finance.resolve_dispute((SELECT id FROM f_disp_old), false);
SELECT is(
  (SELECT status FROM finance.invoices WHERE id = (SELECT id FROM f_inv)),
  'part_paid'::finance.invoice_status,
  'a lost dispute after the 7-day window restricts the unpaid level'
);

CREATE TEMP TABLE f_disp_new AS
WITH ins AS (
  INSERT INTO finance.disputes (payment_id, opened_at, status)
  VALUES ((SELECT id FROM f_p_inv), now() - interval '2 days', 'open')
  RETURNING id
)
SELECT id FROM ins;
UPDATE finance.invoices SET status = 'paid' WHERE id = (SELECT id FROM f_inv);
SELECT finance.resolve_dispute((SELECT id FROM f_disp_new), false);
SELECT is(
  (SELECT status FROM finance.invoices WHERE id = (SELECT id FROM f_inv)),
  'paid'::finance.invoice_status,
  'a lost dispute inside the 7-day window does not restrict access'
);

-- ============================================================
-- 12. SPONSOR CONSENT AND GROUP RATES
-- ============================================================
SELECT is(finance.group_discount_pct(4), 0::numeric, '4 seats earn no group discount');
SELECT is(finance.group_discount_pct(5), 5::numeric, '5 seats earn 5 percent');
SELECT is(finance.group_discount_pct(9), 5::numeric, '9 seats earn 5 percent');
SELECT is(finance.group_discount_pct(10), 10::numeric, '10 seats earn 10 percent');

CREATE TEMP TABLE f_sponsor AS
WITH ins AS (
  INSERT INTO admissions.sponsors (name, kind, contact_email, user_id, created_by)
  VALUES ('SM-F Sponsor', 'employer', 'sponsor@test.local', 'f9999999-9999-9999-9999-999999999999',
          '00000000-0000-0000-0000-000000000001')
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE f_seat AS
WITH ins AS (
  INSERT INTO admissions.sponsor_seats (sponsor_id, family_id, intake_id, seats)
  SELECT (SELECT id FROM f_sponsor), (SELECT family_id FROM f_fam), (SELECT id FROM f_intake), 5
  RETURNING id
)
SELECT id FROM ins;

INSERT INTO admissions.sponsor_nominations (sponsor_seat_id, email, nominee_user_id, status, results_consent, expires_on)
VALUES
  ((SELECT id FROM f_seat), 'f-student1@test.local', 'f1111111-1111-1111-1111-111111111111', 'accepted', true, CURRENT_DATE + 30),
  ((SELECT id FROM f_seat), 'f-student2@test.local', 'f2222222-2222-2222-2222-222222222222', 'accepted', false, CURRENT_DATE + 30);

SELECT ok(
  finance.sponsor_can_see_result((SELECT id FROM f_sponsor), 'f1111111-1111-1111-1111-111111111111'),
  'a sponsor sees a consenting nominee result'
);
SELECT ok(
  NOT finance.sponsor_can_see_result((SELECT id FROM f_sponsor), 'f2222222-2222-2222-2222-222222222222'),
  'a sponsor cannot see a non-consenting nominee result'
);

-- ============================================================
-- 13. RATE CARD
-- ============================================================
SELECT is(finance.rate_for('instructor', 10), 6000000::bigint, 'instructor pay matches the rate card');
SELECT is(finance.rate_for('instructor', 10, true), 3000000::bigint, 'light mode pays the flat rate');
SELECT is(finance.rate_for('mentor', 30), 6500000::bigint, 'mentor pay matches the rate card');
SELECT is(finance.rate_for('associate_moderator', 0), 200000::bigint, 'moderator pay is per re-mark');
SELECT is(finance.rate_for('instructor', 10, false, 50), 9000000::bigint, 'a 50 percent premium is paid');
SELECT throws_ok(
  $$SELECT finance.rate_for('instructor', 10, false, 51)$$,
  NULL, NULL,
  'a premium above 50 percent is refused'
);
SELECT is(
  finance.rate_for('instructor', 90),
  14000000::bigint,
  'a shared course group pays the fixed fee once and the per-student part for everyone'
);

-- ============================================================
-- 14. PAYMENT RLS
-- ============================================================
SELECT pg_temp.as_user('f4444444-4444-4444-4444-444444444444', true, true);
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM finance.payments), 0::bigint,
  'the Academic Director cannot read payments');
RESET ROLE;

SELECT pg_temp.as_user('f1111111-1111-1111-1111-111111111111');
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM finance.payments) > 0,
  'a student reads their own payment');
RESET ROLE;

SELECT pg_temp.as_user('f2222222-2222-2222-2222-222222222222');
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM finance.payments), 0::bigint,
  'another student cannot read the payment');
RESET ROLE;

SELECT pg_temp.as_user('f5555555-5555-5555-5555-555555555555', true, true);
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM finance.payments), 0::bigint,
  'the DPO cannot read payments outside an open case');
RESET ROLE;

SELECT pg_temp.as_user('f1111111-1111-1111-1111-111111111111');
SELECT platform.open_rights_case('access');

SELECT pg_temp.as_user('f5555555-5555-5555-5555-555555555555', true, true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM finance.payments) > 0,
  'the DPO reads payments inside an open rights case');
RESET ROLE;

SELECT pg_temp.as_user('f3333333-3333-3333-3333-333333333333', true, true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM finance.payments) > 0,
  'the Finance Officer reads payments');
RESET ROLE;

SELECT * FROM finish();
ROLLBACK;
