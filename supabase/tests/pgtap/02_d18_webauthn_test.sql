-- pgTAP Tests for chk_d18_requires_webauthn (D18 roles require WebAuthn)
-- InnovaSci Open Academy - SM-A Foundation
BEGIN;

SELECT
  plan (8);

-- ============================================================
-- FIXTURES
-- ============================================================
INSERT INTO
  auth.users (id, email)
VALUES
  (
    'b0000000-0000-0000-0000-000000000001',
    'd18-founder@test.local'
  ),
  (
    'b0000000-0000-0000-0000-000000000002',
    'd18-active-no-webauthn@test.local'
  ),
  (
    'b0000000-0000-0000-0000-000000000003',
    'd18-pending@test.local'
  ),
  (
    'b0000000-0000-0000-0000-000000000004',
    'd18-instructor@test.local'
  ),
  (
    'b0000000-0000-0000-0000-000000000005',
    'd18-future@test.local'
  );

SELECT
  set_config (
    'request.jwt.claim.sub',
    'b0000000-0000-0000-0000-000000000001',
    TRUE
  ),
  set_config ('request.jwt.claim.role', 'authenticated', TRUE);

INSERT INTO
  core.staff_accounts (user_id, status, mfa_enrolled_at)
VALUES
  (
    'b0000000-0000-0000-0000-000000000002',
    'active',
    NOW ()
  ),
  (
    'b0000000-0000-0000-0000-000000000003',
    'pending',
    NOW ()
  ),
  (
    'b0000000-0000-0000-0000-000000000004',
    'active',
    NOW ()
  ),
  (
    'b0000000-0000-0000-0000-000000000005',
    'active',
    NOW ()
  );

-- ============================================================
-- TESTS
-- ============================================================
-- 1. A D18 role cannot be granted to an active staff account without WebAuthn
SELECT
  throws_ok (
    $$
    INSERT INTO core.role_assignments (user_id, role_type, assigned_by, status)
    VALUES ('b0000000-0000-0000-0000-000000000002', 'FinanceOfficer',
            'b0000000-0000-0000-0000-000000000001', 'active')
  $$,
    '23514',
    NULL,
    'D18 role rejected for active staff account without WebAuthn'
  );

-- 2. The same role is accepted while the staff account is still pending
SELECT
  lives_ok (
    $$
    INSERT INTO core.role_assignments (user_id, role_type, assigned_by, status)
    VALUES ('b0000000-0000-0000-0000-000000000003', 'Registrar',
            'b0000000-0000-0000-0000-000000000001', 'active')
  $$,
    'D18 role accepted for a pending staff account'
  );

-- 3. Activating that account without WebAuthn is rejected
SELECT
  throws_ok (
    $$
    UPDATE core.staff_accounts SET status = 'active'
    WHERE user_id = 'b0000000-0000-0000-0000-000000000003'
  $$,
    '23514',
    NULL,
    'Activation rejected without WebAuthn'
  );

-- 4. Activation succeeds once WebAuthn is enrolled
SELECT
  lives_ok (
    $$
    UPDATE core.staff_accounts
    SET webauthn_enrolled_at = NOW (), status = 'active'
    WHERE user_id = 'b0000000-0000-0000-0000-000000000003'
  $$,
    'Activation accepted after WebAuthn enrolment'
  );

-- 5. Removing WebAuthn from an active D18 holder is rejected
SELECT
  throws_ok (
    $$
    UPDATE core.staff_accounts SET webauthn_enrolled_at = NULL
    WHERE user_id = 'b0000000-0000-0000-0000-000000000003'
  $$,
    '23514',
    NULL,
    'WebAuthn removal rejected for active D18 holder'
  );

-- 6. Non-D18 roles need no WebAuthn
SELECT
  lives_ok (
    $$
    INSERT INTO core.role_assignments (
      user_id, role_type, org_unit_type, org_unit_id, scope_end_date, assigned_by, status
    )
    VALUES ('b0000000-0000-0000-0000-000000000004', 'Instructor', 'Academy',
            '00000000-0000-0000-0000-000000000001', CURRENT_DATE + 30,
            'b0000000-0000-0000-0000-000000000001', 'active')
  $$,
    'Non-D18 role accepted without WebAuthn'
  );

-- 7. A D18 role that only starts in the future does not block today
SELECT
  lives_ok (
    $$
    INSERT INTO core.role_assignments (user_id, role_type, assigned_by, scope_start_date, status)
    VALUES ('b0000000-0000-0000-0000-000000000005', 'SuperAdmin',
            'b0000000-0000-0000-0000-000000000001', CURRENT_DATE + 10, 'active')
  $$,
    'Future-dated D18 role accepted for active staff account without WebAuthn'
  );

-- 8. The predicate itself reports the effective D18 role
SELECT
  ok (
    core.has_active_d18_role ('b0000000-0000-0000-0000-000000000003'),
    'has_active_d18_role() detects the active Registrar role'
  );

SELECT
  *
FROM
  finish ();

ROLLBACK;
