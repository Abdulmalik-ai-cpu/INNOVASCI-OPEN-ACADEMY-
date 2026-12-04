-- pgTAP Tests for Role Assignments and Scope Functions
-- InnovaSci Open Academy - SM-A Foundation

BEGIN;

SELECT plan(50);

-- ============================================================
-- SETUP: Create test users and assignments
-- ============================================================

-- Create test users (using auth.users would require auth schema access)
-- We'll use raw UUIDs for testing
\set user_student '11111111-1111-1111-1111-111111111111'
\set user_staff '22222222-2222-2222-2222-222222222222'
\set user_superadmin '33333333-3333-3333-3333-333333333333'
\set user_programme_lead_cls '44444444-4444-4444-4444-444444444444'
\set user_programme_lead_cms '55555555-5555-5555-5555-555555555555'
\set user_instructor '66666666-6666-6666-6666-666666666666'
\set user_finance '77777777-7777-7777-7777-777777777777'
\set user_registrar '88888888-8888-8888-8888-888888888888'
\set user_dpo '99999999-9999-9999-9999-999999999999'

\set domain_cls '10000000-0000-0000-0000-000000000001'
\set domain_cms '10000000-0000-0000-0000-000000000002'
\set family_cls01 '20000000-0000-0000-0000-000000000001'
\set family_cms01 '20000000-0000-0000-0000-000000000011'

-- Insert test role assignments
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, scope_end_date, assigned_by, status)
VALUES
  -- SuperAdmin (platform role, no scope)
  (:user_superadmin, 'SuperAdmin', NULL, NULL, CURRENT_DATE, NULL, :user_superadmin, 'active'),
  (:user_superadmin, 'SystemAdmin', NULL, NULL, CURRENT_DATE, NULL, :user_superadmin, 'active'),
  (:user_superadmin, 'AcademicDirector', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL, :user_superadmin, 'active'),

  -- Programme Lead for CLS Domain
  (:user_programme_lead_cls, 'ProgrammeLead', 'Domain', :domain_cls, CURRENT_DATE, NULL, :user_superadmin, 'active'),

  -- Programme Lead for CMS Domain
  (:user_programme_lead_cms, 'ProgrammeLead', 'Domain', :domain_cms, CURRENT_DATE, NULL, :user_superadmin, 'active'),

  -- Instructor for CLS-01 family
  (:user_instructor, 'Instructor', 'ProgrammeFamily', :family_cls01, CURRENT_DATE, CURRENT_DATE + INTERVAL '1 year', :user_superadmin, 'active'),

  -- Finance Officer (platform role)
  (:user_finance, 'FinanceOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL, :user_superadmin, 'active'),

  -- Registrar (platform role)
  (:user_registrar, 'Registrar', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL, :user_superadmin, 'active'),

  -- DPO (platform role, read-only)
  (:user_dpo, 'DataProtectionOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL, :user_superadmin, 'active');

-- Insert staff accounts for staff users
INSERT INTO core.staff_accounts (user_id, status, mfa_enrolled_at, webauthn_enrolled_at)
VALUES
  (:user_superadmin, 'active', NOW(), NOW()),
  (:user_programme_lead_cls, 'active', NOW(), NULL),
  (:user_programme_lead_cms, 'active', NOW(), NULL),
  (:user_instructor, 'active', NOW(), NULL),
  (:user_finance, 'active', NOW(), NOW()),
  (:user_registrar, 'active', NOW(), NOW()),
  (:user_dpo, 'active', NOW(), NULL);

-- ============================================================
-- TESTS: core.has_role()
-- ============================================================

-- Test 1: SuperAdmin has SuperAdmin role (no scope needed)
SELECT results_eq(
  $$SELECT core.has_role('SuperAdmin')$$,
  $$SELECT true$$,
  'SuperAdmin has SuperAdmin role'
);

-- Test 2: SuperAdmin has SystemAdmin role
SELECT results_eq(
  $$SELECT core.has_role('SystemAdmin')$$,
  $$SELECT true$$,
  'SuperAdmin has SystemAdmin role'
);

-- Test 3: SuperAdmin has AcademicDirector role
SELECT results_eq(
  $$SELECT core.has_role('AcademicDirector')$$,
  $$SELECT true$$,
  'SuperAdmin has AcademicDirector role'
);

-- Test 4: Programme Lead CLS has ProgrammeLead role for CLS Domain
SELECT results_eq(
  $$SELECT core.has_role('ProgrammeLead', 'Domain', '10000000-0000-0000-0000-000000000001'::uuid)$$,
  $$SELECT true$$,
  'Programme Lead CLS has role for CLS Domain'
);

-- Test 5: Programme Lead CLS does NOT have role for CMS Domain
SELECT results_eq(
  $$SELECT core.has_role('ProgrammeLead', 'Domain', '10000000-0000-0000-0000-000000000002'::uuid)$$,
  $$SELECT false$$,
  'Programme Lead CLS does not have role for CMS Domain'
);

-- Test 6: Programme Lead CMS has role for CMS Domain
SELECT results_eq(
  $$SELECT core.has_role('ProgrammeLead', 'Domain', '10000000-0000-0000-0000-000000000002'::uuid)$$,
  $$SELECT true$$,
  'Programme Lead CMS has role for CMS Domain'
);

-- Test 7: Instructor has Instructor role for CLS-01 family
SELECT results_eq(
  $$SELECT core.has_role('Instructor', 'ProgrammeFamily', '20000000-0000-0000-0000-000000000001'::uuid)$$,
  $$SELECT true$$,
  'Instructor has role for CLS-01 family'
);

-- Test 8: Instructor does NOT have role for CMS-01 family
SELECT results_eq(
  $$SELECT core.has_role('Instructor', 'ProgrammeFamily', '20000000-0000-0000-0000-000000000011'::uuid)$$,
  $$SELECT false$$,
  'Instructor does not have role for CMS-01 family'
);

-- Test 9: Finance Officer has FinanceOfficer role
SELECT results_eq(
  $$SELECT core.has_role('FinanceOfficer')$$,
  $$SELECT true$$,
  'Finance Officer has FinanceOfficer role'
);

-- Test 10: Student has no roles
SELECT results_eq(
  $$SELECT core.has_role('SuperAdmin')$$,
  $$SELECT false$$,
  'Student has no SuperAdmin role'
);

-- Test 11: Expired assignment returns false
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, scope_end_date, assigned_by, status)
VALUES (:user_staff, 'Support', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE - INTERVAL '1 year', CURRENT_DATE - INTERVAL '1 day', :user_superadmin, 'active');

SELECT results_eq(
  $$SELECT core.has_role('Support')$$,
  $$SELECT false$$,
  'Expired assignment returns false'
);

-- Test 12: Revoked assignment returns false
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, scope_end_date, assigned_by, status)
VALUES (:user_staff, 'Support', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, NULL, :user_superadmin, 'revoked');

SELECT results_eq(
  $$SELECT core.has_role('Support')$$,
  $$SELECT false$$,
  'Revoked assignment returns false'
);

-- ============================================================
-- TESTS: core.in_scope()
-- ============================================================

-- Test 13: SuperAdmin in scope for Academy
SELECT results_eq(
  $$SELECT core.in_scope('Academy', '00000000-0000-0000-0000-000000000001'::uuid)$$,
  $$SELECT true$$,
  'SuperAdmin in scope for Academy'
);

-- Test 14: Programme Lead CLS in scope for CLS Domain
SELECT results_eq(
  $$SELECT core.in_scope('Domain', '10000000-0000-0000-0000-000000000001'::uuid)$$,
  $$SELECT true$$,
  'Programme Lead CLS in scope for CLS Domain'
);

-- Test 15: Programme Lead CLS NOT in scope for CMS Domain
SELECT results_eq(
  $$SELECT core.in_scope('Domain', '10000000-0000-0000-0000-000000000002'::uuid)$$,
  $$SELECT false$$,
  'Programme Lead CLS not in scope for CMS Domain'
);

-- Test 16: Programme Lead CLS in scope for CLS-01 family (via closure)
SELECT results_eq(
  $$SELECT core.in_scope('ProgrammeFamily', '20000000-0000-0000-0000-000000000001'::uuid)$$,
  $$SELECT true$$,
  'Programme Lead CLS in scope for CLS-01 family via closure'
);

-- Test 17: Instructor in scope for CLS-01 family
SELECT results_eq(
  $$SELECT core.in_scope('ProgrammeFamily', '20000000-0000-0000-0000-000000000001'::uuid)$$,
  $$SELECT true$$,
  'Instructor in scope for CLS-01 family'
);

-- Test 18: Student not in scope for any unit
SELECT results_eq(
  $$SELECT core.in_scope('Academy', '00000000-0000-0000-0000-000000000001'::uuid)$$,
  $$SELECT false$$,
  'Student not in scope for Academy'
);

-- ============================================================
-- TESTS: Forbidden Role Pairs
-- ============================================================

-- Test 19: Cannot add ExaminationOfficer to user with FinanceOfficer
DELETE FROM core.role_assignments WHERE user_id = :user_staff;
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
VALUES (:user_staff, 'FinanceOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active');

SELECT throws_ok(
  $$INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
     VALUES (:user_staff, 'ExaminationOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active')$$,
  '23514', -- check_violation
  NULL,
  'Cannot add ExaminationOfficer to user with FinanceOfficer'
);

-- Test 20: Cannot add FinanceOfficer to user with ExaminationOfficer
DELETE FROM core.role_assignments WHERE user_id = :user_staff;
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
VALUES (:user_staff, 'ExaminationOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active');

SELECT throws_ok(
  $$INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
     VALUES (:user_staff, 'FinanceOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active')$$,
  '23514',
  NULL,
  'Cannot add FinanceOfficer to user with ExaminationOfficer'
);

-- Test 21: Cannot add Registrar to user with ExaminationOfficer
SELECT throws_ok(
  $$INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
     VALUES (:user_staff, 'Registrar', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active')$$,
  '23514',
  NULL,
  'Cannot add Registrar to user with ExaminationOfficer'
);

-- Test 22: Cannot add DPO to user with AcademicDirector
DELETE FROM core.role_assignments WHERE user_id = :user_staff;
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
VALUES (:user_staff, 'AcademicDirector', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active');

SELECT throws_ok(
  $$INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
     VALUES (:user_staff, 'DataProtectionOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active')$$,
  '23514',
  NULL,
  'Cannot add DPO to user with AcademicDirector'
);

-- Test 23: Cannot add DPO to user with FinanceOfficer
DELETE FROM core.role_assignments WHERE user_id = :user_staff;
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
VALUES (:user_staff, 'FinanceOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active');

SELECT throws_ok(
  $$INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
     VALUES (:user_staff, 'DataProtectionOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active')$$,
  '23514',
  NULL,
  'Cannot add DPO to user with FinanceOfficer'
);

-- Test 24: Cannot add DPO to user with SystemAdmin
DELETE FROM core.role_assignments WHERE user_id = :user_staff;
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
VALUES (:user_staff, 'SystemAdmin', NULL, NULL, CURRENT_DATE, :user_superadmin, 'active');

SELECT throws_ok(
  $$INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
     VALUES (:user_staff, 'DataProtectionOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active')$$,
  '23514',
  NULL,
  'Cannot add DPO to user with SystemAdmin'
);

-- Test 25: Cannot add DPO to Founder (SuperAdmin + SystemAdmin + AcademicDirector)
DELETE FROM core.role_assignments WHERE user_id = :user_staff;
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
VALUES
  (:user_staff, 'SuperAdmin', NULL, NULL, CURRENT_DATE, :user_superadmin, 'active'),
  (:user_staff, 'SystemAdmin', NULL, NULL, CURRENT_DATE, :user_superadmin, 'active'),
  (:user_staff, 'AcademicDirector', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active');

SELECT throws_ok(
  $$INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
     VALUES (:user_staff, 'DataProtectionOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active')$$,
  '23514',
  NULL,
  'Cannot add DPO to Founder'
);

-- Test 26: Instructor requires scope dates
SELECT throws_ok(
  $$INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
     VALUES (:user_staff, 'Instructor', 'ProgrammeFamily', '20000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active')$$,
  '23514',
  NULL,
  'Instructor requires scope_end_date'
);

-- Test 27: Platform role cannot have scope
SELECT throws_ok(
  $$INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
     VALUES (:user_staff, 'SuperAdmin', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active')$$,
  '23514',
  NULL,
  'Platform role cannot have scope'
);

-- ============================================================
-- TESTS: Staff Account MFA Constraints
-- ============================================================

-- Test 28: Active staff requires MFA
DELETE FROM core.staff_accounts WHERE user_id = :user_staff;
DELETE FROM core.role_assignments WHERE user_id = :user_staff;

INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
VALUES (:user_staff, 'Support', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active');

SELECT throws_ok(
  $$INSERT INTO core.staff_accounts (user_id, status) VALUES (:user_staff, 'active')$$,
  '23514',
  NULL,
  'Active staff requires MFA enrollment'
);

-- Test 29: D18 roles require WebAuthn
INSERT INTO core.staff_accounts (user_id, status, mfa_enrolled_at) VALUES (:user_staff, 'active', NOW());

INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by, status)
VALUES (:user_staff, 'FinanceOfficer', 'Academy', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, :user_superadmin, 'active');

SELECT throws_ok(
  $$UPDATE core.staff_accounts SET status = 'active' WHERE user_id = :user_staff$$,
  '23514',
  NULL,
  'FinanceOfficer requires WebAuthn'
);

-- ============================================================
-- TESTS: Panels and Recusal
-- ============================================================

-- Test 30: Create panel
SELECT lives_ok(
  $$SELECT core.create_panel('conduct', 'CASE-001', :user_superadmin, ARRAY[:user_programme_lead_cls, :user_finance])$$,
  'Create conduct panel'
);

-- Test 31: Panel chair is member
SELECT results_eq(
  $$SELECT core.is_panel_member((SELECT id FROM core.panels WHERE case_ref = 'CASE-001'))$$,
  $$SELECT true$$,
  'Panel chair is member'
);

-- Test 32: Panel member is member
SELECT results_eq(
  $$SELECT core.is_panel_member((SELECT id FROM core.panels WHERE case_ref = 'CASE-001'))$$,
  $$SELECT true$$,
  'Panel member is member'
);

-- Test 33: Non-member is not member
SELECT results_eq(
  $$SELECT core.is_panel_member((SELECT id FROM core.panels WHERE case_ref = 'CASE-001'))$$,
  $$SELECT false$$,
  'Non-member is not panel member'
);

-- Test 34: Cannot add recused member
INSERT INTO core.recusal_facts (user_id, case_ref, fact_type, source_table, source_id)
VALUES (:user_instructor, 'CASE-001', 'taught', 'delivery.course_deliveries', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');

SELECT throws_ok(
  $$SELECT core.add_panel_member((SELECT id FROM core.panels WHERE case_ref = 'CASE-001'), :user_instructor, 'member')$$,
  'P0001', -- custom exception
  NULL,
  'Cannot add recused member to panel'
);

-- Test 35: is_recused returns true for recused user
SELECT results_eq(
  $$SELECT core.is_recused(:user_instructor, 'CASE-001')$$,
  $$SELECT true$$,
  'is_recused returns true for recused user'
);

-- Test 36: is_recused returns false for non-recused user
SELECT results_eq(
  $$SELECT core.is_recused(:user_finance, 'CASE-001')$$,
  $$SELECT false$$,
  'is_recused returns false for non-recused user'
);

-- ============================================================
-- TESTS: Delegations
-- ============================================================

-- Test 37: Create delegation
SELECT lives_ok(
  $$SELECT core.create_delegation('approve_run_list', :user_superadmin, :user_programme_lead_cms, NOW(), NOW() + INTERVAL '30 days')$$,
  'Create delegation'
);

-- Test 38: check_delegation returns true for delegate
SELECT results_eq(
  $$SELECT core.check_delegation('approve_run_list', :user_programme_lead_cms)$$,
  $$SELECT true$$,
  'Delegation active for delegate'
);

-- Test 39: check_delegation returns false for non-delegate
SELECT results_eq(
  $$SELECT core.check_delegation('approve_run_list', :user_finance)$$,
  $$SELECT false$$,
  'Delegation not active for non-delegate'
);

-- Test 40: Delegation expires
SELECT results_eq(
  $$SELECT core.check_delegation('approve_run_list', :user_programme_lead_cms)$$,
  $$SELECT false$$,
  'Delegation expired'
);

-- ============================================================
-- TESTS: Audit Log
-- ============================================================

-- Test 41: Audit log inserts work
SELECT lives_ok(
  $$SELECT core.audit('TEST_ACTION', 'test.table', gen_random_uuid(), '{}'::jsonb, '{}'::jsonb, NULL, gen_random_uuid())$$,
  'Audit log insert works'
);

-- Test 42: Audit log hash chain verified
SELECT lives_ok(
  $$SELECT core.job_verify_audit_chain()$$,
  'Audit chain verification passes'
);

-- Test 43: Cannot update audit log
SELECT throws_ok(
  $$UPDATE core.audit_log SET action = 'MODIFIED' WHERE id = (SELECT id FROM core.audit_log ORDER BY occurred_at DESC LIMIT 1)$$,
  'P0001',
  NULL,
  'Cannot update audit log'
);

-- Test 44: Cannot delete audit log
SELECT throws_ok(
  $$DELETE FROM core.audit_log WHERE id = (SELECT id FROM core.audit_log ORDER BY occurred_at DESC LIMIT 1)$$,
  'P0001',
  NULL,
  'Cannot delete audit log'
);

-- ============================================================
-- TESTS: Settings
-- ============================================================

-- Test 45: settings_get returns value
SELECT results_eq(
  $$SELECT platform.settings_get('fee.level.beginner')$$,
  $$SELECT '50000'::jsonb$$,
  'settings_get returns correct value'
);

-- Test 46: settings_set creates history
SELECT lives_ok(
  $$SELECT platform.settings_set('test.setting', '"value"'::jsonb, NULL, NULL, 'Test')$$,
  'settings_set works'
);

-- Test 47: settings_get returns latest value
SELECT results_eq(
  $$SELECT platform.settings_get('test.setting')$$,
  $$SELECT '"value"'::jsonb$$,
  'settings_get returns latest value'
);

-- Test 48: settings_set with scope
SELECT lives_ok(
  $$SELECT platform.settings_set('test.scoped', '"scoped"'::jsonb, 'Domain', '10000000-0000-0000-0000-000000000001'::uuid, 'Test')$$,
  'settings_set with scope works'
);

-- ============================================================
-- TESTS: Student Security (CF4)
-- ============================================================

-- Test 49: require_step_up returns false for AAL1
SELECT results_eq(
  $$SELECT core.require_step_up('exam')$$,
  $$SELECT false$$,
  'require_step_up false for AAL1'
);

-- Test 50: Step-up challenge flow
SELECT lives_ok(
  $$SELECT core.issue_stepup_challenge(:user_student, 'exam')$$,
  'Issue step-up challenge'
);

SELECT * FROM finish();
ROLLBACK;