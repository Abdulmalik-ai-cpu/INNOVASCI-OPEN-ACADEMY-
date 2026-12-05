-- pgTAP tests for SM-A role assignments, scope functions, forbidden pairs,
-- MFA gating, audit immutability and student RLS.
BEGIN;

SELECT plan(27);

-- ============================================================
-- SETUP
-- ============================================================
INSERT INTO auth.users (id, email) VALUES
  ('11111111-1111-1111-1111-111111111111', 'student@test.local'),
  ('22222222-2222-2222-2222-222222222222', 'staff@test.local'),
  ('33333333-3333-3333-3333-333333333333', 'superadmin@test.local'),
  ('44444444-4444-4444-4444-444444444444', 'pl-cls@test.local'),
  ('55555555-5555-5555-5555-555555555555', 'pl-cms@test.local'),
  ('66666666-6666-6666-6666-666666666666', 'instructor@test.local'),
  ('77777777-7777-7777-7777-777777777777', 'finance@test.local'),
  ('88888888-8888-8888-8888-888888888888', 'registrar@test.local'),
  ('99999999-9999-9999-9999-999999999999', 'dpo@test.local'),
  ('aaaaaaaa-0000-0000-0000-000000000001', 'no-mfa@test.local');

-- The audit trigger needs an actor while the fixtures are inserted.
SELECT set_config('request.jwt.claim.sub', '33333333-3333-3333-3333-333333333333', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '33333333-3333-3333-3333-333333333333',
                            'staff', true, 'mfa_verified', true)::text, true);

INSERT INTO core.role_assignments
  (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, scope_end_date, assigned_by, status)
VALUES
  ('33333333-3333-3333-3333-333333333333', 'SuperAdmin', NULL, NULL, CURRENT_DATE, NULL,
   '33333333-3333-3333-3333-333333333333', 'active'),
  ('33333333-3333-3333-3333-333333333333', 'SystemAdmin', NULL, NULL, CURRENT_DATE, NULL,
   '33333333-3333-3333-3333-333333333333', 'active'),
  ('33333333-3333-3333-3333-333333333333', 'AcademicDirector', 'Academy',
   '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL,
   '33333333-3333-3333-3333-333333333333', 'active'),
  ('44444444-4444-4444-4444-444444444444', 'ProgrammeLead', 'Domain',
   '10000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL,
   '33333333-3333-3333-3333-333333333333', 'active'),
  ('55555555-5555-5555-5555-555555555555', 'ProgrammeLead', 'Domain',
   '10000000-0000-0000-0000-000000000002', CURRENT_DATE, NULL,
   '33333333-3333-3333-3333-333333333333', 'active'),
  ('66666666-6666-6666-6666-666666666666', 'Instructor', 'ProgrammeFamily',
   '20000000-0000-0000-0000-000000000001', CURRENT_DATE, CURRENT_DATE + 365,
   '33333333-3333-3333-3333-333333333333', 'active'),
  ('77777777-7777-7777-7777-777777777777', 'FinanceOfficer', 'Academy',
   '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL,
   '33333333-3333-3333-3333-333333333333', 'active'),
  ('88888888-8888-8888-8888-888888888888', 'Registrar', 'Academy',
   '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL,
   '33333333-3333-3333-3333-333333333333', 'active'),
  ('99999999-9999-9999-9999-999999999999', 'DataProtectionOfficer', 'Academy',
   '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL,
   '33333333-3333-3333-3333-333333333333', 'active');

INSERT INTO core.staff_accounts (user_id, status, mfa_enrolled_at, webauthn_enrolled_at) VALUES
  ('33333333-3333-3333-3333-333333333333', 'active', NOW(), NOW()),
  ('44444444-4444-4444-4444-444444444444', 'active', NOW(), NULL),
  ('55555555-5555-5555-5555-555555555555', 'active', NOW(), NULL),
  ('66666666-6666-6666-6666-666666666666', 'active', NOW(), NULL),
  ('77777777-7777-7777-7777-777777777777', 'active', NOW(), NOW()),
  ('88888888-8888-8888-8888-888888888888', 'active', NOW(), NOW()),
  ('99999999-9999-9999-9999-999999999999', 'active', NOW(), NULL);

INSERT INTO core.profiles (user_id, legal_name) VALUES
  ('11111111-1111-1111-1111-111111111111', 'Test Student'),
  ('22222222-2222-2222-2222-222222222222', 'Other Person')
ON CONFLICT (user_id) DO NOTHING;

-- ============================================================
-- 1-13. core.has_role()
-- ============================================================
SELECT set_config('request.jwt.claim.sub', '33333333-3333-3333-3333-333333333333', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '33333333-3333-3333-3333-333333333333',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT ok(core.has_role('SuperAdmin'), 'SuperAdmin has the SuperAdmin role');
SELECT ok(core.has_role('SystemAdmin'), 'SuperAdmin has the SystemAdmin role');
SELECT ok(core.has_role('AcademicDirector'), 'SuperAdmin has the AcademicDirector role');

SELECT set_config('request.jwt.claim.sub', '44444444-4444-4444-4444-444444444444', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '44444444-4444-4444-4444-444444444444',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT ok(core.has_role('ProgrammeLead', 'Domain', '10000000-0000-0000-0000-000000000001'),
  'Programme Lead CLS has the role on the CLS Domain');
SELECT ok(NOT core.has_role('ProgrammeLead', 'Domain', '10000000-0000-0000-0000-000000000002'),
  'Programme Lead CLS does not have the role on the CMS Domain');

SELECT set_config('request.jwt.claim.sub', '55555555-5555-5555-5555-555555555555', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '55555555-5555-5555-5555-555555555555',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT ok(core.has_role('ProgrammeLead', 'Domain', '10000000-0000-0000-0000-000000000002'),
  'Programme Lead CMS has the role on the CMS Domain');

SELECT set_config('request.jwt.claim.sub', '66666666-6666-6666-6666-666666666666', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '66666666-6666-6666-6666-666666666666',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT ok(core.has_role('Instructor', 'ProgrammeFamily', '20000000-0000-0000-0000-000000000001'),
  'Instructor has the role on CLS-01');
SELECT ok(NOT core.has_role('Instructor', 'ProgrammeFamily', '20000000-0000-0000-0000-000000000011'),
  'Instructor does not have the role on CMS-01');

SELECT set_config('request.jwt.claim.sub', '77777777-7777-7777-7777-777777777777', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '77777777-7777-7777-7777-777777777777',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT ok(core.has_role('FinanceOfficer'), 'Finance Officer has the FinanceOfficer role');

SELECT set_config('request.jwt.claim.sub', '11111111-1111-1111-1111-111111111111', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '11111111-1111-1111-1111-111111111111',
                            'staff', false, 'mfa_verified', false)::text, true);
SELECT ok(NOT core.has_role('SuperAdmin'), 'A student has no staff role');

SELECT set_config('request.jwt.claim.sub', '44444444-4444-4444-4444-444444444444', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '44444444-4444-4444-4444-444444444444',
                            'staff', true, 'mfa_verified', false)::text, true);
SELECT ok(NOT core.has_role('ProgrammeLead', 'Domain', '10000000-0000-0000-0000-000000000001'),
  'A staff session without a completed second factor has no role');

SELECT set_config('request.jwt.claim.sub', '22222222-2222-2222-2222-222222222222', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '22222222-2222-2222-2222-222222222222',
                            'staff', true, 'mfa_verified', true)::text, true);

INSERT INTO core.role_assignments
  (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, scope_end_date, assigned_by, status)
VALUES
  ('22222222-2222-2222-2222-222222222222', 'Support', 'Academy',
   '00000000-0000-0000-0000-000000000001', CURRENT_DATE - 365, CURRENT_DATE - 1,
   '33333333-3333-3333-3333-333333333333', 'active');

SELECT ok(NOT core.has_role('Support'), 'An expired assignment grants no role');

INSERT INTO core.role_assignments
  (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, scope_end_date, assigned_by, status)
VALUES
  ('22222222-2222-2222-2222-222222222222', 'Support', 'Academy',
   '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL,
   '33333333-3333-3333-3333-333333333333', 'revoked');

SELECT ok(NOT core.has_role('Support'), 'A revoked assignment grants no role');

-- ============================================================
-- 14-19. core.in_scope()
-- ============================================================
SELECT set_config('request.jwt.claim.sub', '33333333-3333-3333-3333-333333333333', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '33333333-3333-3333-3333-333333333333',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT ok(core.in_scope('Academy', '00000000-0000-0000-0000-000000000001'),
  'SuperAdmin is in scope for the Academy');

SELECT set_config('request.jwt.claim.sub', '44444444-4444-4444-4444-444444444444', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '44444444-4444-4444-4444-444444444444',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT ok(core.in_scope('Domain', '10000000-0000-0000-0000-000000000001'),
  'Programme Lead CLS is in scope for the CLS Domain');
SELECT ok(NOT core.in_scope('Domain', '10000000-0000-0000-0000-000000000002'),
  'Programme Lead CLS is out of scope for the CMS Domain');

SELECT set_config('request.jwt.claim.sub', '66666666-6666-6666-6666-666666666666', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '66666666-6666-6666-6666-666666666666',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT ok(core.in_scope('ProgrammeFamily', '20000000-0000-0000-0000-000000000001'),
  'Instructor is in scope for CLS-01');
SELECT ok(NOT core.in_scope('ProgrammeFamily', '20000000-0000-0000-0000-000000000011'),
  'Instructor is out of scope for CMS-01');

SELECT set_config('request.jwt.claim.sub', '11111111-1111-1111-1111-111111111111', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '11111111-1111-1111-1111-111111111111',
                            'staff', false, 'mfa_verified', false)::text, true);
SELECT ok(NOT core.in_scope('Academy', '00000000-0000-0000-0000-000000000001'),
  'A student is out of scope for the Academy');

-- ============================================================
-- 20-23. FORBIDDEN PAIRS, MFA CONSTRAINT AND AUDIT IMMUTABILITY
-- ============================================================
SELECT throws_ok(
  $$SELECT core.check_forbidden_role_pairs('88888888-8888-8888-8888-888888888888'::uuid, 'FinanceOfficer'::core.role_type)$$,
  NULL, NULL, 'Finance Officer and Registrar cannot be held together'
);

SELECT throws_ok(
  $$SELECT core.check_forbidden_role_pairs('99999999-9999-9999-9999-999999999999'::uuid, 'AcademicDirector'::core.role_type)$$,
  NULL, NULL, 'The DPO cannot hold the Academic Director role'
);

SELECT throws_ok($$
  INSERT INTO core.staff_accounts (user_id, status)
  VALUES ('aaaaaaaa-0000-0000-0000-000000000001', 'active')
$$, '23514', NULL, 'An active staff account cannot exist without MFA enrolment');

SELECT set_config('request.jwt.claim.sub', '33333333-3333-3333-3333-333333333333', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '33333333-3333-3333-3333-333333333333',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT core.audit('TEST_ACTION', 'core.test', NULL, NULL, NULL, NULL, NULL);

SELECT throws_ok(
  $$UPDATE core.audit_log SET action = 'TAMPERED' WHERE action = 'TEST_ACTION'$$,
  'P0001', NULL, 'The audit log rejects updates'
);

-- ============================================================
-- 24-27. STUDENT RLS, ANON, CURRENT ROLE
-- ============================================================
SELECT set_config('request.jwt.claim.sub', '11111111-1111-1111-1111-111111111111', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '11111111-1111-1111-1111-111111111111',
                            'staff', false, 'mfa_verified', false)::text, true);

SET LOCAL ROLE authenticated;

SELECT is((SELECT count(*) FROM core.profiles), 1::bigint,
  'A student reads only their own profile');
SELECT is((SELECT count(*) FROM core.profiles WHERE user_id = '22222222-2222-2222-2222-222222222222'),
  0::bigint, 'A student cannot read another person''s profile');

RESET ROLE;

SELECT ok(NOT has_table_privilege('anon', 'core.profiles', 'SELECT'),
  'The anon role has no direct table privilege');

SELECT set_config('request.jwt.claim.sub', '33333333-3333-3333-3333-333333333333', true),
       set_config('request.jwt.claims',
         jsonb_build_object('sub', '33333333-3333-3333-3333-333333333333',
                            'staff', true, 'mfa_verified', true)::text, true);
SELECT ok(core.current_role_for('TEST_ACTION') IS NOT NULL,
  'current_role_for returns the acting role');

SELECT * FROM finish();
ROLLBACK;
