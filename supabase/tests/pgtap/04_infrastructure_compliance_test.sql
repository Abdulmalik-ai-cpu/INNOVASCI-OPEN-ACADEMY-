-- pgTAP tests for SM-K: gates, consent, legal acceptance, rights, breach,
-- retention, export registry, API keys, incidents, drills and release freeze.
-- Run after migrations and the catalogue seed.
BEGIN;

SELECT plan(42);

-- ============================================================
-- FIXTURES
-- ============================================================
INSERT INTO auth.users (id, email) VALUES
  ('dddddddd-0000-0000-0000-000000000001', 'director@test.local'),
  ('eeeeeeee-0000-0000-0000-000000000001', 'student@test.local'),
  ('ffffffff-0000-0000-0000-000000000001', 'dpo@test.local'),
  ('99999999-0000-0000-0000-000000000001', 'sysadmin@test.local');

CREATE TEMP TABLE k_intake AS
WITH ins AS (
  INSERT INTO academic.intakes (label, starts_on, applications_open_on, status)
  VALUES ('Compliance Test 2099', CURRENT_DATE + 30, CURRENT_DATE - 1, 'open')
  RETURNING id
)
SELECT id FROM ins;

-- Academic Director (platform scope)
SELECT set_config('request.jwt.claims',
  jsonb_build_object('sub', 'dddddddd-0000-0000-0000-000000000001',
                     'staff', true, 'mfa_verified', true, 'aal', 'aal2',
                     'amr', '{"webauthn"}')::text, true);

INSERT INTO core.role_assignments
  (user_id, role_type, org_unit_type, org_unit_id, assigned_by, status)
VALUES
  ('dddddddd-0000-0000-0000-000000000001', 'AcademicDirector', NULL, NULL,
   'dddddddd-0000-0000-0000-000000000001', 'active');

-- ============================================================
-- 1-8. LAUNCH GATES
-- ============================================================
SELECT ok(NOT platform.applications_open(NULL), 'applications are closed before the opening gates');
SELECT ok(NOT platform.payout_allowed(), 'payout is blocked before L2 and L4');
SELECT ok(NOT platform.foreign_paid_enrolment_allowed(), 'foreign paid enrolment is blocked before L7');
SELECT throws_ok(
  'SELECT platform.require_gates(ARRAY[''L1'',''L3'',''L5'',''L7''])',
  '23514', NULL, 'require_gates refuses while a gate is missing'
);

SELECT platform.record_gate('L1', 'CAC certificate');
SELECT platform.record_gate('L2', 'lawyer and accountant appointed');
SELECT platform.record_gate('L3', 'lawyer review signed');
SELECT platform.record_gate('L4', 'accountant review signed');
SELECT platform.record_gate('L5', 'DPO appointed');
SELECT platform.record_gate('L7', 'Paystack international approved');

SELECT ok(platform.applications_open(NULL), 'applications open after L1, L3, L5 and L7');
SELECT ok(platform.payout_allowed(), 'payout is allowed after L2 and L4');
SELECT ok(platform.foreign_paid_enrolment_allowed(), 'foreign paid enrolment is allowed after L7');
SELECT is((SELECT count(*) FROM api.gate_status), 9::bigint, 'the gate view lists L1-L7 and W1-W2');

-- ============================================================
-- 9-11. CONSENT
-- ============================================================
SELECT set_config('request.jwt.claims',
  jsonb_build_object('sub', 'eeeeeeee-0000-0000-0000-000000000001',
                     'staff', false, 'mfa_verified', false)::text, true);

SELECT platform.record_consent('marketing', 'portal', '{"source":"test"}'::jsonb);

SELECT ok(
  platform.has_consent('eeeeeeee-0000-0000-0000-000000000001', 'marketing'),
  'a recorded consent is effective'
);

SELECT platform.withdraw_consent('marketing');

SELECT ok(
  NOT platform.has_consent('eeeeeeee-0000-0000-0000-000000000001', 'marketing'),
  'withdrawing consent takes effect immediately'
);

SELECT throws_ok(
  'SELECT platform.require_consent(''marketing'')',
  '23514', NULL, 'require_consent refuses a withdrawn consent'
);

-- ============================================================
-- 12-15. LEGAL PAGES AND ACCEPTANCE
-- ============================================================
SELECT is(platform.current_legal_version('terms'), '1.0', 'the current terms version is 1.0');

SELECT platform.accept_legal_version('terms');

SELECT ok(platform.user_has_accepted_current('terms'), 'the current terms version is accepted');

INSERT INTO platform.legal_documents (code, version, title, url, effective_from, requires_acceptance)
VALUES ('terms', '1.1', 'Terms of Service', '/legal/terms', now(), true);

SELECT throws_ok(
  'SELECT platform.require_legal_acceptance(''terms'')',
  '23514', NULL, 'a new legal version blocks the user until accepted'
);

SELECT platform.accept_legal_version('terms', '1.1');
SELECT ok(platform.user_has_accepted_current('terms'), 'accepting the new version unblocks the user');

-- ============================================================
-- 16-18. RIGHTS CASES AND BREACH
-- ============================================================
CREATE TEMP TABLE k_case AS
SELECT platform.open_rights_case('access', '{"note":"test"}'::jsonb) AS id;

SELECT ok(
  (SELECT due_at - opened_at BETWEEN interval '29 days' AND interval '31 days'
   FROM platform.rights_cases WHERE id = (SELECT id FROM k_case)),
  'a rights case is due within the 30-day service level'
);

-- DPO closes the case.
SELECT set_config('request.jwt.claims',
  jsonb_build_object('sub', 'ffffffff-0000-0000-0000-000000000001',
                     'staff', true, 'mfa_verified', true, 'aal', 'aal2',
                     'amr', '{"webauthn"}')::text, true);

INSERT INTO core.role_assignments
  (user_id, role_type, org_unit_type, org_unit_id, assigned_by, status)
VALUES
  ('ffffffff-0000-0000-0000-000000000001', 'DataProtectionOfficer', NULL, NULL,
   'ffffffff-0000-0000-0000-000000000001', 'active');

SELECT platform.close_rights_case((SELECT id FROM k_case), 'fulfilled', '{"export":"sent"}'::jsonb);

SELECT is(
  (SELECT status FROM platform.rights_cases WHERE id = (SELECT id FROM k_case)),
  'closed'::platform.rights_case_status,
  'the DPO closes a rights case'
);

CREATE TEMP TABLE k_breach AS
SELECT platform.log_breach('Test breach', 'P2', 5) AS id;

SELECT platform.notify_breach((SELECT id FROM k_breach), true, false, 'NDPC portal');

SELECT ok(
  (SELECT ndpc_notified_at IS NOT NULL FROM platform.breaches WHERE id = (SELECT id FROM k_breach)),
  'a breach records the NDPC notification'
);

-- ============================================================
-- 19-21. RETENTION
-- ============================================================
SELECT set_config('request.jwt.claims',
  jsonb_build_object('sub', '99999999-0000-0000-0000-000000000001',
                     'staff', true, 'mfa_verified', true, 'aal', 'aal2',
                     'amr', '{"webauthn"}')::text, true);

INSERT INTO core.role_assignments
  (user_id, role_type, org_unit_type, org_unit_id, assigned_by, status)
VALUES
  ('99999999-0000-0000-0000-000000000001', 'SystemAdmin', NULL, NULL,
   '99999999-0000-0000-0000-000000000001', 'active');

INSERT INTO core.security_events (user_id, event_type, detail, created_at)
VALUES ('eeeeeeee-0000-0000-0000-000000000001', 'concurrent_login', '{}', now() - interval '10 days');

UPDATE platform.retention_schedule
SET period_days = 1, legal_hold = false
WHERE table_schema = 'core' AND table_name = 'security_events';

SELECT platform.retention_sweep();

SELECT ok(
  NOT EXISTS (
    SELECT 1 FROM core.security_events
    WHERE user_id = 'eeeeeeee-0000-0000-0000-000000000001'
      AND created_at < now() - interval '2 days'
  ),
  'the retention sweep deletes rows past the schedule'
);

SELECT ok(
  EXISTS (
    SELECT 1 FROM platform.deletion_log
    WHERE table_schema = 'core' AND table_name = 'security_events' AND deleted_count >= 1
  ),
  'the sweep writes a deletion log with counts only'
);

UPDATE platform.retention_schedule SET legal_hold = true
WHERE table_schema = 'core' AND table_name = 'security_events';

INSERT INTO core.security_events (user_id, event_type, detail, created_at)
VALUES ('eeeeeeee-0000-0000-0000-000000000001', 'lockout', '{}', now() - interval '10 days');

SELECT platform.retention_sweep();

SELECT ok(
  EXISTS (
    SELECT 1 FROM core.security_events
    WHERE user_id = 'eeeeeeee-0000-0000-0000-000000000001'
      AND event_type = 'lockout'
      AND created_at < now() - interval '2 days'
  ),
  'a legal hold prevents deletion'
);

UPDATE platform.retention_schedule SET legal_hold = false
WHERE table_schema = 'core' AND table_name = 'security_events';

-- ============================================================
-- 22-23. EXPORT REGISTRY AND STUDENT EXPORT
-- ============================================================
INSERT INTO core.profiles (user_id, legal_name)
VALUES ('eeeeeeee-0000-0000-0000-000000000001', 'Test Student')
ON CONFLICT (user_id) DO NOTHING;

SELECT is((SELECT count(*) FROM platform.export_registry_missing()), 0::bigint,
  'every personal-data table has an export registry entry');

SELECT ok(
  platform.student_export('eeeeeeee-0000-0000-0000-000000000001') ? 'core.profiles',
  'the student export includes registered tables'
);

-- ============================================================
-- 24-25. API KEYS
-- ============================================================
CREATE TEMP TABLE k_key AS
SELECT platform.create_api_key(ARRAY['read:public'], 60) AS raw;

SELECT ok(platform.verify_api_key((SELECT raw FROM k_key)) IS NOT NULL,
  'a freshly issued API key verifies');

SELECT platform.revoke_api_key(
  split_part((SELECT raw FROM k_key), '_', 1) || '_' || split_part((SELECT raw FROM k_key), '_', 2)
);

SELECT ok(platform.verify_api_key((SELECT raw FROM k_key)) IS NULL,
  'a revoked API key no longer verifies');

-- ============================================================
-- 26. INCIDENT AND DRILLS
-- ============================================================
CREATE TEMP TABLE k_incident AS
SELECT platform.open_incident('P1', 'Test platform outage') AS id;

SELECT platform.ack_incident((SELECT id FROM k_incident));
SELECT platform.close_incident((SELECT id FROM k_incident), 'Post-incident review completed');

SELECT ok(
  (SELECT status = 'closed' AND pir_at IS NOT NULL AND pir_due_at IS NOT NULL
   FROM platform.incidents WHERE id = (SELECT id FROM k_incident)),
  'a P1 incident records acknowledgement and a post-incident review'
);

CREATE TEMP TABLE k_restore AS
SELECT platform.record_restore_drill(3, 30, 'evidence') AS id;
CREATE TEMP TABLE k_load AS
SELECT platform.record_load_test(1485, 500, 0.1, 'evidence') AS id;
CREATE TEMP TABLE k_pen AS
SELECT platform.record_pen_test('firm', 0, 0, 0, 0, 'evidence') AS id;

SELECT ok((SELECT passed FROM platform.restore_drills WHERE id = (SELECT id FROM k_restore)),
  'a restore drill inside 4 hours and 1 hour passes');
SELECT ok((SELECT passed FROM platform.load_tests WHERE id = (SELECT id FROM k_load)),
  'a load test at 1485 sessions and the latency threshold passes');
SELECT ok((SELECT passed FROM platform.pen_tests WHERE id = (SELECT id FROM k_pen)),
  'a penetration test with no critical finding passes');

-- ============================================================
-- 27-28. RELEASE FREEZE
-- ============================================================
INSERT INTO platform.release_freeze_windows (starts_at, ends_at, reason)
VALUES (now() - interval '1 hour', now() + interval '1 hour', 'Exam window');

SELECT ok(NOT platform.release_allowed(now()), 'a release is refused inside a freeze window');

DELETE FROM platform.release_freeze_windows WHERE reason = 'Exam window';

-- A run starting tomorrow blocks a release today (24-hour rule).
INSERT INTO academic.cohorts (programme_id, intake_id, status)
SELECT p.id, (SELECT id FROM k_intake), 'active'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-01';

INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, kind)
SELECT c.id, f.id, (SELECT id FROM k_intake), 'beginner', CURRENT_DATE + 1, 'new_beginner'
FROM academic.cohorts c
JOIN org.programmes p ON p.id = c.programme_id
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-01';

SELECT ok(NOT platform.release_allowed(now()), 'a release is refused in the 24 hours before a run');

-- ============================================================
-- 29-30. MONITORING AND LEGAL VIEWS
-- ============================================================
SELECT ok((SELECT count(*) FROM platform.alert_rules) >= 14,
  'alert rules exist for every monitored signal');

SELECT ok((SELECT count(*) FROM api.legal_current) >= 7,
  'the legal current view exposes the versioned legal pages');


-- ============================================================
-- 34-42. ENVIRONMENTS, BACKUPS, WINDOWS, CAPTURE AND COST
-- ============================================================
SELECT ok(platform.environment_ready('local'), 'the local environment is ready for synthetic data');

UPDATE platform.environments SET gate_required = 'L6' WHERE environment = 'production';
SELECT ok(NOT platform.environment_ready('production'),
  'production is blocked while its required gate is missing');
UPDATE platform.environments SET gate_required = 'L3' WHERE environment = 'production';

CREATE TEMP TABLE k_backup AS
SELECT platform.record_backup('nightly_dump', 'ok', 'dump evidence') AS id;
SELECT ok(EXISTS (SELECT 1 FROM platform.backup_runs WHERE id = (SELECT id FROM k_backup)),
  'a nightly dump is recorded');

SELECT ok(platform.window_open_allowed(now() + interval '10 days'),
  'a window opens only when a recent load test passed and no freeze applies');

SELECT ok(platform.check_spend('supabase', 600),
  'a spend above the provider threshold raises an alert');
SELECT ok(NOT platform.check_spend('supabase', 100),
  'a spend below the provider threshold does not raise an alert');

CREATE TEMP TABLE k_cost AS
SELECT platform.record_cost_report(CURRENT_DATE - 30, CURRENT_DATE, 'supabase', 450, 'USD') AS id;
SELECT ok(
  EXISTS (SELECT 1 FROM platform.outbox
          WHERE event_type = 'finance.cost_report'
            AND payload->>'report_id' = (SELECT id::text FROM k_cost)),
  'the monthly cost report reaches the Finance outbox'
);

SELECT set_config('request.jwt.claims',
  jsonb_build_object('sub', 'eeeeeeee-0000-0000-0000-000000000001',
                     'staff', false, 'mfa_verified', false)::text, true);

SELECT platform.record_consent('exam_face_check', 'portal');
SELECT ok(platform.can_capture('eeeeeeee-0000-0000-0000-000000000001', 'exam_face_check'),
  'exam capture is allowed after the student records consent');

SELECT platform.withdraw_consent('exam_face_check');
SELECT ok(NOT platform.can_capture('eeeeeeee-0000-0000-0000-000000000001', 'exam_face_check'),
  'exam capture is blocked after the student withdraws consent');

SELECT * FROM finish();
ROLLBACK;
