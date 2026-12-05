-- pgTAP tests for SM-C: admissions, documents, decisions, offers, numbering,
-- leads, sponsors, readiness and the CF2 changes.
-- Run after migrations and the catalogue/admissions seeds.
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

CREATE TEMP TABLE t_cls AS
SELECT f.id AS family_id, p.id AS programme_id
FROM org.programme_families f
JOIN org.programmes p ON p.family_id = f.id
WHERE f.code = 'CLS-01';

CREATE TEMP TABLE t_cms AS
SELECT f.id AS family_id, p.id AS programme_id
FROM org.programme_families f
JOIN org.programmes p ON p.family_id = f.id
WHERE f.code = 'CMS-01';

-- Open the launch gates for the test intake.
UPDATE platform.gates
SET passed_at = now(), passed_by = '00000000-0000-0000-0000-000000000001'
WHERE gate IN ('L1', 'L3', 'L5', 'L7');

CREATE TEMP TABLE t_intake AS
WITH ins AS (
  INSERT INTO academic.intakes (label, starts_on, applications_open_on, status)
  VALUES ('SM-C Test Intake', CURRENT_DATE + 60, CURRENT_DATE - 10, 'open')
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE t_cohort_cls AS
WITH ins AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  SELECT (SELECT programme_id FROM t_cls), (SELECT id FROM t_intake), 'active'
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE t_cohort_cms AS
WITH ins AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  SELECT (SELECT programme_id FROM t_cms), (SELECT id FROM t_intake), 'active'
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE t_run_cls_future AS
WITH ins AS (
  INSERT INTO academic.level_runs (
    cohort_id, family_id, intake_id, level, starts_on, ends_on, admission_closes_on, kind
  )
  SELECT (SELECT id FROM t_cohort_cls), (SELECT family_id FROM t_cls), (SELECT id FROM t_intake),
         'beginner', CURRENT_DATE + 30, CURRENT_DATE + 120, CURRENT_DATE + 23, 'new_beginner'
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE t_run_cms_future AS
WITH ins AS (
  INSERT INTO academic.level_runs (
    cohort_id, family_id, intake_id, level, starts_on, ends_on, admission_closes_on, kind
  )
  SELECT (SELECT id FROM t_cohort_cms), (SELECT family_id FROM t_cms), (SELECT id FROM t_intake),
         'beginner', CURRENT_DATE + 30, CURRENT_DATE + 120, CURRENT_DATE + 23, 'new_beginner'
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE t_run_direct AS
WITH ins AS (
  INSERT INTO academic.level_runs (
    cohort_id, family_id, intake_id, level, starts_on, ends_on, admission_closes_on, kind
  )
  SELECT (SELECT id FROM t_cohort_cls), (SELECT family_id FROM t_cls), (SELECT id FROM t_intake),
         'intermediate', CURRENT_DATE + 30, CURRENT_DATE + 120, CURRENT_DATE + 23, 'direct_entry'
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE t_run_started AS
WITH ins AS (
  INSERT INTO academic.level_runs (
    cohort_id, family_id, intake_id, level, starts_on, ends_on, admission_closes_on, kind
  )
  SELECT (SELECT id FROM t_cohort_cls), (SELECT family_id FROM t_cls), (SELECT id FROM t_intake),
         'beginner', CURRENT_DATE - 14, CURRENT_DATE + 70, CURRENT_DATE + 30, 'continuity'
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE t_run_ended AS
WITH ins AS (
  INSERT INTO academic.level_runs (
    cohort_id, family_id, intake_id, level, starts_on, ends_on, admission_closes_on, kind
  )
  SELECT (SELECT id FROM t_cohort_cls), (SELECT family_id FROM t_cls), (SELECT id FROM t_intake),
         'beginner', CURRENT_DATE - 21, CURRENT_DATE - 7, CURRENT_DATE + 30, 'continuity'
  RETURNING id
)
SELECT id FROM ins;

-- People
INSERT INTO auth.users (id, email, email_confirmed_at, raw_user_meta_data, raw_app_meta_data, created_at, updated_at)
VALUES
  ('11111111-1111-1111-1111-111111111111', 'app1@test.local', now(), '{"legal_name":"Applicant One"}', '{}', now(), now()),
  ('22222222-2222-2222-2222-222222222222', 'app2@test.local', now(), '{"legal_name":"Applicant Two"}', '{}', now(), now()),
  ('33333333-3333-3333-3333-333333333333', 'under@test.local', now(), '{"legal_name":"Under Eighteen"}', '{}', now(), now()),
  ('44444444-4444-4444-4444-444444444444', 'blocked@test.local', now(), '{"legal_name":"Blocked Country"}', '{}', now(), now()),
  ('55555555-5555-5555-5555-555555555555', 'direct@test.local', now(), '{"legal_name":"Direct Entrant"}', '{}', now(), now()),
  ('66666666-6666-6666-6666-666666666666', 'leave@test.local', now(), '{"legal_name":"Leave Student"}', '{}', now(), now()),
  ('77777777-7777-7777-7777-777777777777', 'readmit@test.local', now(), '{"legal_name":"Readmit Student"}', '{}', now(), now()),
  ('88888888-8888-8888-8888-888888888888', 'after@test.local', now(), '{"legal_name":"After Start"}', '{}', now(), now()),
  ('99999999-9999-9999-9999-999999999999', 'sponsor@test.local', now(), '{"legal_name":"Sponsor Partner"}', '{}', now(), now()),
  ('aaaaaaaa-1111-1111-1111-111111111111', 'nom1@test.local', now(), '{"legal_name":"Nominee One"}', '{}', now(), now()),
  ('aaaaaaaa-2222-2222-2222-222222222222', 'nom2@test.local', now(), '{"legal_name":"Nominee Two"}', '{}', now(), now()),
  ('aaaaaaaa-3333-3333-3333-333333333333', 'student2@test.local', now(), '{"legal_name":"Other Student"}', '{}', now(), now()),
  ('cccccccc-1111-1111-1111-111111111111', 'source@test.local', now(), '{"legal_name":"Source Student"}', '{}', now(), now()),
  ('bbbbbbbb-1111-1111-1111-111111111111', 'admissions@test.local', now(), '{"legal_name":"Admission Officer","is_staff":true}', '{}', now(), now()),
  ('bbbbbbbb-2222-2222-2222-222222222222', 'pl-cls@test.local', now(), '{"legal_name":"PL CLS","is_staff":true}', '{}', now(), now()),
  ('bbbbbbbb-3333-3333-3333-333333333333', 'pl-cms@test.local', now(), '{"legal_name":"PL CMS","is_staff":true}', '{}', now(), now()),
  ('bbbbbbbb-4444-4444-4444-444444444444', 'registrar@test.local', now(), '{"legal_name":"Registrar","is_staff":true}', '{}', now(), now()),
  ('bbbbbbbb-5555-5555-5555-555555555555', 'dpo@test.local', now(), '{"legal_name":"DPO","is_staff":true}', '{}', now(), now()),
  ('bbbbbbbb-6666-6666-6666-666666666666', 'finance@test.local', now(), '{"legal_name":"Finance Officer","is_staff":true}', '{}', now(), now()),
  ('bbbbbbbb-7777-7777-7777-777777777777', 'director@test.local', now(), '{"legal_name":"Academic Director","is_staff":true}', '{}', now(), now()),
  ('bbbbbbbb-8888-8888-8888-888888888888', 'super@test.local', now(), '{"legal_name":"Super Admin","is_staff":true}', '{}', now(), now()),
  ('bbbbbbbb-9999-9999-9999-999999999999', 'support@test.local', now(), '{"legal_name":"Support","is_staff":true}', '{}', now(), now());

INSERT INTO core.profiles (user_id, legal_name, kind, country_code) VALUES
  ('11111111-1111-1111-1111-111111111111', 'Applicant One', 'applicant', 'NG'),
  ('22222222-2222-2222-2222-222222222222', 'Applicant Two', 'applicant', 'NG'),
  ('33333333-3333-3333-3333-333333333333', 'Under Eighteen', 'applicant', 'NG'),
  ('44444444-4444-4444-4444-444444444444', 'Blocked Country', 'applicant', 'XX'),
  ('55555555-5555-5555-5555-555555555555', 'Direct Entrant', 'applicant', 'NG'),
  ('66666666-6666-6666-6666-666666666666', 'Leave Student', 'applicant', 'NG'),
  ('77777777-7777-7777-7777-777777777777', 'Readmit Student', 'applicant', 'NG'),
  ('88888888-8888-8888-8888-888888888888', 'After Start', 'applicant', 'NG'),
  ('cccccccc-1111-1111-1111-111111111111', 'Source Student', 'applicant', 'NG')
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, assigned_by, status)
VALUES
  ('bbbbbbbb-1111-1111-1111-111111111111', 'AdmissionOfficer', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active'),
  ('bbbbbbbb-2222-2222-2222-222222222222', 'ProgrammeLead', 'ProgrammeFamily', (SELECT family_id FROM t_cls), '00000000-0000-0000-0000-000000000001', 'active'),
  ('bbbbbbbb-3333-3333-3333-333333333333', 'ProgrammeLead', 'ProgrammeFamily', (SELECT family_id FROM t_cms), '00000000-0000-0000-0000-000000000001', 'active'),
  ('bbbbbbbb-4444-4444-4444-444444444444', 'Registrar', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active'),
  ('bbbbbbbb-5555-5555-5555-555555555555', 'DataProtectionOfficer', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active'),
  ('bbbbbbbb-6666-6666-6666-666666666666', 'FinanceOfficer', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active'),
  ('bbbbbbbb-7777-7777-7777-777777777777', 'AcademicDirector', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active'),
  ('bbbbbbbb-8888-8888-8888-888888888888', 'SuperAdmin', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active'),
  ('bbbbbbbb-9999-9999-9999-999999999999', 'Support', NULL, NULL, '00000000-0000-0000-0000-000000000001', 'active');

-- ============================================================
-- APPLICATIONS AND DOCUMENTS
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111');
CREATE TEMP TABLE t_app1 AS
SELECT admissions.start_application(
  p_family_id := (SELECT family_id FROM t_cls),
  p_level_run_id := (SELECT id FROM t_run_cls_future),
  p_entry_level := 'beginner',
  p_date_of_birth := (CURRENT_DATE - INTERVAL '20 years')::date,
  p_country_code := 'NG'
) AS id;

INSERT INTO admissions.application_documents (application_id, applicant_id, kind, storage_path, original_filename, mime_type, size_bytes)
VALUES
  ((SELECT id FROM t_app1), '11111111-1111-1111-1111-111111111111', 'enrolment_proof', 'app1/proof.pdf', 'proof.pdf', 'application/pdf', 1024),
  ((SELECT id FROM t_app1), '11111111-1111-1111-1111-111111111111', 'government_id', 'app1/id.jpg', 'id.jpg', 'image/jpeg', 1024),
  ((SELECT id FROM t_app1), '11111111-1111-1111-1111-111111111111', 'passport_photo', 'app1/photo.png', 'photo.png', 'image/png', 1024);

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222');
CREATE TEMP TABLE t_app2 AS
SELECT admissions.start_application(
  p_family_id := (SELECT family_id FROM t_cms),
  p_level_run_id := (SELECT id FROM t_run_cms_future),
  p_entry_level := 'beginner',
  p_date_of_birth := (CURRENT_DATE - INTERVAL '22 years')::date,
  p_country_code := 'NG'
) AS id;

INSERT INTO admissions.application_documents (application_id, applicant_id, kind, storage_path, original_filename, mime_type, size_bytes)
VALUES
  ((SELECT id FROM t_app2), '22222222-2222-2222-2222-222222222222', 'enrolment_proof', 'app2/proof.pdf', 'proof.pdf', 'application/pdf', 1024),
  ((SELECT id FROM t_app2), '22222222-2222-2222-2222-222222222222', 'government_id', 'app2/id.jpg', 'id.jpg', 'image/jpeg', 1024),
  ((SELECT id FROM t_app2), '22222222-2222-2222-2222-222222222222', 'passport_photo', 'app2/photo.png', 'photo.png', 'image/png', 1024);

-- ============================================================
-- 1. RLS: OWN ROWS, PROGRAMME-LEAD SCOPE, IDENTITY DOCUMENTS
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111');
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM admissions.applications), 1::bigint,
  'an applicant reads only their own application');
SELECT is((SELECT count(*) FROM admissions.applications WHERE applicant_id = '22222222-2222-2222-2222-222222222222'), 0::bigint,
  'an applicant cannot read another applicant''s application');
SELECT is((SELECT count(*) FROM admissions.application_documents), 3::bigint,
  'an applicant reads only their own documents');
SELECT is((SELECT count(*) FROM admissions.application_documents WHERE applicant_id = '22222222-2222-2222-2222-222222222222'), 0::bigint,
  'an applicant cannot read another applicant''s documents');
RESET ROLE;

SELECT pg_temp.as_user('bbbbbbbb-2222-2222-2222-222222222222', true, true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM admissions.applications WHERE family_id = '20000000-0000-0000-0000-000000000001'::uuid) > 0,
  'a Programme Lead reads applications for their assigned family');
SELECT is((SELECT count(*) FROM admissions.applications WHERE family_id = '20000000-0000-0000-0000-000000000011'::uuid), 0::bigint,
  'a Programme Lead cannot read another family''s applications');
RESET ROLE;

SELECT pg_temp.as_user('aaaaaaaa-3333-3333-3333-333333333333');
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM admissions.application_documents WHERE applicant_id = '11111111-1111-1111-1111-111111111111'), 0::bigint,
  'a student cannot read another student''s identity documents');
RESET ROLE;

-- DPO access is limited to an open rights case.
SELECT pg_temp.as_user('bbbbbbbb-5555-5555-5555-555555555555', true, true);
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM admissions.application_documents WHERE applicant_id = '11111111-1111-1111-1111-111111111111'), 0::bigint,
  'the DPO cannot read identity documents without an open case');
RESET ROLE;

INSERT INTO platform.rights_cases (user_id, request_type, status, due_at)
VALUES ('11111111-1111-1111-1111-111111111111', 'access', 'open', now() + INTERVAL '30 days');

SELECT pg_temp.as_user('bbbbbbbb-5555-5555-5555-555555555555', true, true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM admissions.application_documents WHERE applicant_id = '11111111-1111-1111-1111-111111111111') > 0,
  'the DPO reads identity documents inside an open rights case');
RESET ROLE;

-- ============================================================
-- 2. MINIMUM AGE AND DOCUMENT VALIDATION
-- ============================================================
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333');
CREATE TEMP TABLE t_app_under AS
SELECT admissions.start_application(
  p_family_id := (SELECT family_id FROM t_cls),
  p_level_run_id := (SELECT id FROM t_run_cls_future),
  p_entry_level := 'beginner',
  p_date_of_birth := (CURRENT_DATE - INTERVAL '17 years')::date,
  p_country_code := 'NG'
) AS id;

INSERT INTO admissions.application_documents (application_id, applicant_id, kind, storage_path, original_filename, mime_type, size_bytes)
VALUES
  ((SELECT id FROM t_app_under), '33333333-3333-3333-3333-333333333333', 'enrolment_proof', 'under/proof.pdf', 'proof.pdf', 'application/pdf', 1024),
  ((SELECT id FROM t_app_under), '33333333-3333-3333-3333-333333333333', 'government_id', 'under/id.jpg', 'id.jpg', 'image/jpeg', 1024),
  ((SELECT id FROM t_app_under), '33333333-3333-3333-3333-333333333333', 'passport_photo', 'under/photo.png', 'photo.png', 'image/png', 1024);

SELECT throws_ok(
  format('SELECT admissions.submit_application(%L::uuid)', (SELECT id FROM t_app_under)),
  '23514', NULL,
  'an applicant under 18 cannot submit'
);

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111');
SELECT throws_ok(
  format('SELECT admissions.add_document(%L::uuid, ''government_id'', ''x.exe'', ''x.exe'', ''application/x-msdownload'', ''application/x-msdownload'', 1024)', (SELECT id FROM t_app1)),
  '23514', NULL,
  'a document of a disallowed type is refused'
);

SELECT throws_ok(
  format('SELECT admissions.add_document(%L::uuid, ''government_id'', ''x.pdf'', ''x.pdf'', ''application/pdf'', ''image/jpeg'', 1024)', (SELECT id FROM t_app1)),
  '23514', NULL,
  'a fake extension is refused'
);

SELECT admissions.submit_application((SELECT id FROM t_app1));

-- ============================================================
-- 3. DIRECT ENTRY SIGN-OFF AND ADVANCED STANDING
-- ============================================================
SELECT pg_temp.as_user('55555555-5555-5555-5555-555555555555');
CREATE TEMP TABLE t_app_direct AS
SELECT admissions.start_application(
  p_family_id := (SELECT family_id FROM t_cls),
  p_level_run_id := (SELECT id FROM t_run_direct),
  p_entry_level := 'intermediate',
  p_date_of_birth := (CURRENT_DATE - INTERVAL '25 years')::date,
  p_country_code := 'NG'
) AS id;

INSERT INTO admissions.application_documents (application_id, applicant_id, kind, storage_path, original_filename, mime_type, size_bytes)
VALUES
  ((SELECT id FROM t_app_direct), '55555555-5555-5555-5555-555555555555', 'direct_entry_evidence', 'direct/evidence.pdf', 'evidence.pdf', 'application/pdf', 1024),
  ((SELECT id FROM t_app_direct), '55555555-5555-5555-5555-555555555555', 'government_id', 'direct/id.jpg', 'id.jpg', 'image/jpeg', 1024),
  ((SELECT id FROM t_app_direct), '55555555-5555-5555-5555-555555555555', 'passport_photo', 'direct/photo.png', 'photo.png', 'image/png', 1024);

SELECT admissions.submit_application((SELECT id FROM t_app_direct));

SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT throws_ok(
  format('SELECT admissions.decide_application(%L::uuid, ''admitted'', NULL, NULL)', (SELECT id FROM t_app_direct)),
  '23514', NULL,
  'a direct entry cannot be admitted without the Programme Lead sign-off'
);
SELECT throws_ok(
  format('SELECT admissions.decide_application(%L::uuid, ''admitted'', NULL, %L::uuid)', (SELECT id FROM t_app_direct), 'bbbbbbbb-6666-6666-6666-666666666666'),
  '23514', NULL,
  'the sign-off must come from a Programme Lead'
);
SELECT admissions.decide_application(
  (SELECT id FROM t_app_direct), 'admitted', 'evidence approved', 'bbbbbbbb-2222-2222-2222-222222222222'
);

SELECT pg_temp.as_user('55555555-5555-5555-5555-555555555555');
SELECT admissions.accept_offer((SELECT id FROM admissions.offers WHERE application_id = (SELECT id FROM t_app_direct)));

SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
CREATE TEMP TABLE t_enrol_direct AS
SELECT admissions.finalise_enrolment((SELECT id FROM t_app_direct), now(), 'pay-direct') AS id;

SELECT is(
  (SELECT count(*) FROM admissions.advanced_standing a
   JOIN admissions.enrolments e ON e.id = a.enrolment_id
   WHERE e.application_id = (SELECT id FROM t_app_direct) AND a.level = 'beginner'),
  1::bigint,
  'advanced standing records the skipped Beginner level'
);
SELECT is(
  (SELECT exempt FROM admissions.programme_levels(
    '55555555-5555-5555-5555-555555555555', (SELECT programme_id FROM t_cls)) WHERE level = 'beginner'),
  true,
  'the skipped level is exempt'
);
SELECT is(
  (SELECT counted FROM admissions.programme_levels(
    '55555555-5555-5555-5555-555555555555', (SELECT programme_id FROM t_cls)) WHERE level = 'intermediate'),
  true,
  'only levels actually taken are counted'
);

-- ============================================================
-- 4. ADMISSION NUMBER ONLY AFTER ACCEPTANCE AND PAYMENT
-- ============================================================
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT admissions.decide_application((SELECT id FROM t_app1), 'admitted', 'documents verified');

SELECT throws_ok(
  format('SELECT admissions.finalise_enrolment(%L::uuid, now())', (SELECT id FROM t_app1)),
  '23514', NULL,
  'no admission number exists before the offer is accepted'
);

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111');
SELECT admissions.accept_offer((SELECT id FROM admissions.offers WHERE application_id = (SELECT id FROM t_app1)));

SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT throws_ok(
  format('SELECT admissions.finalise_enrolment(%L::uuid, NULL)', (SELECT id FROM t_app1)),
  '23514', NULL,
  'no admission number exists before the first instalment is paid'
);

CREATE TEMP TABLE t_enrol1 AS
SELECT admissions.finalise_enrolment((SELECT id FROM t_app1), now(), 'pay-app1') AS id;

SELECT ok(
  (SELECT admission_number FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol1)) IS NOT NULL,
  'the admission number is issued after acceptance and payment'
);
SELECT is(
  (SELECT count(*) FROM academic.admission_numbers
   WHERE student_id = '11111111-1111-1111-1111-111111111111' AND superseded_at IS NULL),
  1::bigint,
  'the student has one current admission number'
);
SELECT is(
  admissions.issue_admission_number((SELECT id FROM t_enrol1)),
  (SELECT admission_number FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol1)),
  'issuing the admission number twice is idempotent'
);

-- A second student finalised at the same time receives a different number.
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222');
SELECT admissions.submit_application((SELECT id FROM t_app2));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT admissions.decide_application((SELECT id FROM t_app2), 'admitted', 'documents verified');
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222');
SELECT admissions.accept_offer((SELECT id FROM admissions.offers WHERE application_id = (SELECT id FROM t_app2)));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
CREATE TEMP TABLE t_enrol2 AS
SELECT admissions.finalise_enrolment((SELECT id FROM t_app2), now(), 'pay-app2') AS id;

SELECT isnt(
  (SELECT admission_number FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol1)),
  (SELECT admission_number FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol2)),
  'two finalisations produce unique admission numbers'
);

-- ============================================================
-- 5. ONE PROGRAMME AT A TIME
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111');
SELECT throws_ok(
  format('SELECT admissions.start_application(p_family_id := %L::uuid, p_level_run_id := %L::uuid, p_entry_level := ''beginner'', p_date_of_birth := CURRENT_DATE - 20)',
    (SELECT family_id FROM t_cms), (SELECT id FROM t_run_cms_future)),
  '23514', NULL,
  'a student cannot start a second programme while one is active'
);

-- ============================================================
-- 6. COUNTRY ALLOW-LIST
-- ============================================================
SELECT pg_temp.as_user('bbbbbbbb-6666-6666-6666-666666666666', true, true);
SELECT admissions.set_country_rule('XX', false, 'test block');

SELECT pg_temp.as_user(NULL);
SELECT ok(
  admissions.join_interest_list(
    (SELECT family_id FROM t_cls), 'country_not_allowed', 'blocked@test.local'
  ) IS NOT NULL,
  'a blocked-country applicant can join the interest list'
);
SELECT is(admissions.country_allowed('XX'), false,
  'paid sales are blocked for the country');

SELECT pg_temp.as_user('44444444-4444-4444-4444-444444444444');
CREATE TEMP TABLE t_app_blocked AS
SELECT admissions.start_application(
  p_family_id := (SELECT family_id FROM t_cls),
  p_level_run_id := (SELECT id FROM t_run_cls_future),
  p_entry_level := 'beginner',
  p_date_of_birth := (CURRENT_DATE - INTERVAL '24 years')::date,
  p_country_code := 'XX'
) AS id;

INSERT INTO admissions.application_documents (application_id, applicant_id, kind, storage_path, original_filename, mime_type, size_bytes)
VALUES
  ((SELECT id FROM t_app_blocked), '44444444-4444-4444-4444-444444444444', 'enrolment_proof', 'blocked/proof.pdf', 'proof.pdf', 'application/pdf', 1024),
  ((SELECT id FROM t_app_blocked), '44444444-4444-4444-4444-444444444444', 'government_id', 'blocked/id.jpg', 'id.jpg', 'image/jpeg', 1024),
  ((SELECT id FROM t_app_blocked), '44444444-4444-4444-4444-444444444444', 'passport_photo', 'blocked/photo.png', 'photo.png', 'image/png', 1024);

SELECT admissions.submit_application((SELECT id FROM t_app_blocked));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT admissions.decide_application((SELECT id FROM t_app_blocked), 'admitted', 'documents verified');
SELECT pg_temp.as_user('44444444-4444-4444-4444-444444444444');
SELECT admissions.accept_offer((SELECT id FROM admissions.offers WHERE application_id = (SELECT id FROM t_app_blocked)));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT throws_ok(
  format('SELECT admissions.finalise_enrolment(%L::uuid, now())', (SELECT id FROM t_app_blocked)),
  '23514', NULL,
  'an applicant from a blocked country cannot reach payment'
);

-- ============================================================
-- 7. LEAD CONSENT AND UNSUBSCRIBE
-- ============================================================
SELECT pg_temp.as_user(NULL);
CREATE TEMP TABLE t_lead_consent AS
SELECT admissions.capture_lead(
  'lead-consent@test.local', 'Lead Consent', 'NG', 'webinar',
  '{"utm_source":"newsletter"}'::jsonb
) AS id;

SELECT is(admissions.lead_can_receive((SELECT id FROM t_lead_consent), 'marketing'), false,
  'a lead with no consent receives nothing for that purpose');
SELECT admissions.record_lead_consent((SELECT id FROM t_lead_consent), 'marketing', true, 'v1');
SELECT is(admissions.lead_can_receive((SELECT id FROM t_lead_consent), 'marketing'), true,
  'recorded consent allows the purpose');
SELECT admissions.unsubscribe_lead((SELECT id FROM t_lead_consent), 'marketing');
SELECT is(admissions.lead_can_receive((SELECT id FROM t_lead_consent), 'marketing'), false,
  'unsubscribing stops every send for that purpose');
SELECT is(admissions.lead_can_receive((SELECT id FROM t_lead_consent), 'newsletter'), false,
  'consent is per purpose');

-- ============================================================
-- 8. SOURCE AND UTM ATTRIBUTION
-- ============================================================
CREATE TEMP TABLE t_lead_source AS
SELECT admissions.capture_lead(
  'source@test.local', 'Source Student', 'NG', 'campaign-x',
  '{"utm_source":"newsletter","utm_campaign":"spring"}'::jsonb
) AS id;

SELECT pg_temp.as_user('cccccccc-1111-1111-1111-111111111111');
CREATE TEMP TABLE t_app_source AS
SELECT admissions.start_application(
  p_family_id := (SELECT family_id FROM t_cls),
  p_level_run_id := (SELECT id FROM t_run_cls_future),
  p_entry_level := 'beginner',
  p_date_of_birth := (CURRENT_DATE - INTERVAL '26 years')::date,
  p_country_code := 'NG',
  p_lead_id := (SELECT id FROM t_lead_source)
) AS id;

INSERT INTO admissions.application_documents (application_id, applicant_id, kind, storage_path, original_filename, mime_type, size_bytes)
VALUES
  ((SELECT id FROM t_app_source), 'cccccccc-1111-1111-1111-111111111111', 'enrolment_proof', 'source/proof.pdf', 'proof.pdf', 'application/pdf', 1024),
  ((SELECT id FROM t_app_source), 'cccccccc-1111-1111-1111-111111111111', 'government_id', 'source/id.jpg', 'id.jpg', 'image/jpeg', 1024),
  ((SELECT id FROM t_app_source), 'cccccccc-1111-1111-1111-111111111111', 'passport_photo', 'source/photo.png', 'photo.png', 'image/png', 1024);

SELECT admissions.submit_application((SELECT id FROM t_app_source));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT admissions.decide_application((SELECT id FROM t_app_source), 'admitted', 'documents verified');
SELECT pg_temp.as_user('cccccccc-1111-1111-1111-111111111111');
SELECT admissions.accept_offer((SELECT id FROM admissions.offers WHERE application_id = (SELECT id FROM t_app_source)));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
CREATE TEMP TABLE t_enrol_source AS
SELECT admissions.finalise_enrolment((SELECT id FROM t_app_source), now(), 'pay-source') AS id;

SELECT is(
  (SELECT source FROM admissions.applications WHERE id = (SELECT id FROM t_app_source)),
  'campaign-x',
  'the source survives from first visit to enrolment'
);
SELECT is(
  (SELECT utm ->> 'utm_campaign' FROM admissions.applications WHERE id = (SELECT id FROM t_app_source)),
  'spring',
  'the UTM values survive from first visit to enrolment'
);
SELECT is(
  (SELECT enrolled_students FROM api.admission_source_report WHERE source = 'campaign-x'),
  1,
  'the source report counts enrolled students, not clicks'
);

-- ============================================================
-- 9. SPONSOR CONSENT AND SEAT RELEASE
-- ============================================================
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
CREATE TEMP TABLE t_sponsor AS
SELECT admissions.create_sponsor(
  'Test Sponsor', 'employer', 'sponsor@test.local', '99999999-9999-9999-9999-999999999999'
) AS id;

CREATE TEMP TABLE t_seat AS
SELECT admissions.create_sponsor_seats(
  (SELECT id FROM t_sponsor), (SELECT family_id FROM t_cls), (SELECT id FROM t_intake), 2
) AS id;

CREATE TEMP TABLE t_nom1 AS
SELECT admissions.nominate_sponsor((SELECT id FROM t_seat), 'nom1@test.local') AS id;
CREATE TEMP TABLE t_nom2 AS
SELECT admissions.nominate_sponsor((SELECT id FROM t_seat), 'nom2@test.local') AS id;

-- The first nominee consents to share results; the second does not.
UPDATE admissions.sponsor_nominations SET results_consent = true WHERE id = (SELECT id FROM t_nom1);
UPDATE admissions.sponsor_nominations SET results_consent = false WHERE id = (SELECT id FROM t_nom2);

SELECT pg_temp.as_user('aaaaaaaa-1111-1111-1111-111111111111');
SELECT admissions.accept_sponsor_nomination((SELECT id FROM t_nom1));
SELECT pg_temp.as_user('aaaaaaaa-2222-2222-2222-222222222222');
SELECT admissions.accept_sponsor_nomination((SELECT id FROM t_nom2));

SELECT pg_temp.as_user('99999999-9999-9999-9999-999999999999');
SELECT is(
  (SELECT count(*) FROM api.sponsor_nominee_results),
  1::bigint,
  'a sponsor sees results only for nominees who consented'
);

SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
CREATE TEMP TABLE t_seat_cms AS
SELECT admissions.create_sponsor_seats(
  (SELECT id FROM t_sponsor), (SELECT family_id FROM t_cms), (SELECT id FROM t_intake), 1
) AS id;

CREATE TEMP TABLE t_nom_expired AS
SELECT admissions.nominate_sponsor(
  (SELECT id FROM t_seat_cms), 'expired@test.local', CURRENT_DATE - 1
) AS id;

SELECT admissions.job_expire_sponsor_nominations();
SELECT is(
  (SELECT status FROM admissions.sponsor_nominations WHERE id = (SELECT id FROM t_nom_expired)),
  'expired'::admissions.nomination_status,
  'an unaccepted nomination frees its seat on the date'
);

-- ============================================================
-- 10. READINESS
-- ============================================================
SELECT pg_temp.as_user(NULL);
SELECT ok(
  admissions.store_readiness('person-1', NULL,
    '{"browser":"chrome","os":"windows","memory_mb":4096,"speed_mbps":10,"screen_width":1920,"screen_height":1080,"camera":true,"microphone":true}'::jsonb,
    false) IS NULL,
  'readiness stores nothing without consent'
);
SELECT is((SELECT count(*) FROM admissions.readiness_results WHERE person_ref = 'person-1'), 0::bigint,
  'no readiness row exists without consent');
SELECT ok(
  admissions.store_readiness('person-1', NULL,
    '{"browser":"chrome","os":"windows","memory_mb":4096,"speed_mbps":10,"screen_width":1920,"screen_height":1080,"camera":true,"microphone":true}'::jsonb,
    true) IS NOT NULL,
  'readiness is stored with consent'
);
SELECT is((SELECT count(*) FROM admissions.readiness_results WHERE person_ref = 'person-1'), 1::bigint,
  'one readiness row exists with consent');
SELECT is(
  (admissions.readiness_check(
    '{"browser":"chrome","os":"windows","memory_mb":4096,"speed_mbps":10,"screen_width":1920,"screen_height":1080,"camera":true,"microphone":true}'::jsonb
  ) ->> 'passed')::boolean,
  true,
  'a capable setup passes the readiness check'
);
SELECT is(
  (admissions.readiness_check(
    '{"browser":"chrome","os":"windows","memory_mb":4096,"speed_mbps":1,"screen_width":1920,"screen_height":1080,"camera":true,"microphone":true}'::jsonb
  ) ->> 'passed')::boolean,
  false,
  'a slow connection fails the readiness check'
);
SELECT ok(
  EXISTS (SELECT 1 FROM admissions.applications
          WHERE applicant_id = '11111111-1111-1111-1111-111111111111' AND submitted_at IS NOT NULL),
  'the readiness check never blocks an application'
);

-- ============================================================
-- 11. FAMILY CHANGE BEFORE AND AFTER THE START
-- ============================================================
CREATE TEMP TABLE t_old_number AS
SELECT admission_number AS number FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol1);

SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
CREATE TEMP TABLE t_change_before AS
SELECT admissions.request_family_change((SELECT id FROM t_enrol1), (SELECT family_id FROM t_cms)) AS id;

SELECT is(
  (SELECT no_cost FROM admissions.family_changes WHERE id = (SELECT id FROM t_change_before)),
  true,
  'a family change before the start costs nothing'
);
SELECT is(
  (SELECT family_id FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol1)),
  (SELECT family_id FROM t_cms),
  'the enrolment moves to the receiving family'
);
SELECT isnt(
  (SELECT admission_number FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol1)),
  (SELECT number FROM t_old_number),
  'the admission number is reissued for the new family'
);
SELECT is(
  (SELECT superseded_at IS NOT NULL FROM academic.admission_numbers WHERE number = (SELECT number FROM t_old_number)),
  true,
  'the old admission number is marked superseded'
);

SELECT throws_ok(
  format('SELECT admissions.request_family_change(%L::uuid, %L::uuid)', (SELECT id FROM t_enrol1), (SELECT family_id FROM t_cls)),
  '23514', NULL,
  'a before-start family change works only once'
);

-- An enrolment in a run that has already ended can change between levels.
SELECT pg_temp.as_user('88888888-8888-8888-8888-888888888888');
CREATE TEMP TABLE t_app_after AS
SELECT admissions.start_application(
  p_family_id := (SELECT family_id FROM t_cls),
  p_level_run_id := (SELECT id FROM t_run_ended),
  p_entry_level := 'beginner',
  p_date_of_birth := (CURRENT_DATE - INTERVAL '27 years')::date,
  p_country_code := 'NG'
) AS id;

INSERT INTO admissions.application_documents (application_id, applicant_id, kind, storage_path, original_filename, mime_type, size_bytes)
VALUES
  ((SELECT id FROM t_app_after), '88888888-8888-8888-8888-888888888888', 'enrolment_proof', 'after/proof.pdf', 'proof.pdf', 'application/pdf', 1024),
  ((SELECT id FROM t_app_after), '88888888-8888-8888-8888-888888888888', 'government_id', 'after/id.jpg', 'id.jpg', 'image/jpeg', 1024),
  ((SELECT id FROM t_app_after), '88888888-8888-8888-8888-888888888888', 'passport_photo', 'after/photo.png', 'photo.png', 'image/png', 1024);

SELECT admissions.submit_application((SELECT id FROM t_app_after));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT admissions.decide_application((SELECT id FROM t_app_after), 'admitted', 'documents verified');
SELECT pg_temp.as_user('88888888-8888-8888-8888-888888888888');
SELECT admissions.accept_offer((SELECT id FROM admissions.offers WHERE application_id = (SELECT id FROM t_app_after)));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
CREATE TEMP TABLE t_enrol_after AS
SELECT admissions.finalise_enrolment((SELECT id FROM t_app_after), now(), 'pay-after') AS id;

SELECT throws_ok(
  format('SELECT admissions.request_family_change(%L::uuid, %L::uuid, NULL)', (SELECT id FROM t_enrol_after), (SELECT family_id FROM t_cms)),
  '23514', NULL,
  'a family change after the start is refused without the receiving Programme Lead'
);
SELECT ok(
  admissions.request_family_change(
    (SELECT id FROM t_enrol_after), (SELECT family_id FROM t_cms), 'bbbbbbbb-3333-3333-3333-333333333333'
  ) IS NOT NULL,
  'a family change after the start works with the receiving Programme Lead''s confirmation'
);

-- ============================================================
-- 12. LEAVE
-- ============================================================
SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666');
CREATE TEMP TABLE t_app_leave AS
SELECT admissions.start_application(
  p_family_id := (SELECT family_id FROM t_cls),
  p_level_run_id := (SELECT id FROM t_run_started),
  p_entry_level := 'beginner',
  p_date_of_birth := (CURRENT_DATE - INTERVAL '23 years')::date,
  p_country_code := 'NG'
) AS id;

INSERT INTO admissions.application_documents (application_id, applicant_id, kind, storage_path, original_filename, mime_type, size_bytes)
VALUES
  ((SELECT id FROM t_app_leave), '66666666-6666-6666-6666-666666666666', 'enrolment_proof', 'leave/proof.pdf', 'proof.pdf', 'application/pdf', 1024),
  ((SELECT id FROM t_app_leave), '66666666-6666-6666-6666-666666666666', 'government_id', 'leave/id.jpg', 'id.jpg', 'image/jpeg', 1024),
  ((SELECT id FROM t_app_leave), '66666666-6666-6666-6666-666666666666', 'passport_photo', 'leave/photo.png', 'photo.png', 'image/png', 1024);

SELECT admissions.submit_application((SELECT id FROM t_app_leave));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT admissions.decide_application((SELECT id FROM t_app_leave), 'admitted', 'documents verified');
SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666');
SELECT admissions.accept_offer((SELECT id FROM admissions.offers WHERE application_id = (SELECT id FROM t_app_leave)));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
CREATE TEMP TABLE t_enrol_leave AS
SELECT admissions.finalise_enrolment((SELECT id FROM t_app_leave), now(), 'pay-leave') AS id;

SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666');
CREATE TEMP TABLE t_leave1 AS
SELECT admissions.request_leave((SELECT id FROM t_enrol_leave), 'medical', 'leave/evidence.pdf', CURRENT_DATE) AS id;

SELECT is(
  (SELECT voided_level_attempt FROM admissions.leave_cases WHERE id = (SELECT id FROM t_leave1)),
  true,
  'leave before week 8 voids the level attempt'
);
SELECT is(
  (SELECT requires_cf1 FROM admissions.leave_cases WHERE id = (SELECT id FROM t_leave1)),
  false,
  'leave before week 8 does not go through CF1'
);
SELECT ok(
  (SELECT credit_held_until FROM admissions.leave_cases WHERE id = (SELECT id FROM t_leave1)) IS NOT NULL,
  'the paid instalment is held as credit'
);

SELECT pg_temp.as_user('bbbbbbbb-4444-4444-4444-444444444444', true, true);
SELECT admissions.decide_leave((SELECT id FROM t_leave1), 'approved', 'bbbbbbbb-2222-2222-2222-222222222222', 'approved');
SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666');
CREATE TEMP TABLE t_leave2 AS
SELECT admissions.request_leave((SELECT id FROM t_enrol_leave), 'medical', 'leave/evidence2.pdf', CURRENT_DATE) AS id;
SELECT pg_temp.as_user('bbbbbbbb-4444-4444-4444-444444444444', true, true);
SELECT admissions.decide_leave((SELECT id FROM t_leave2), 'approved', 'bbbbbbbb-2222-2222-2222-222222222222', 'approved');

SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666');
SELECT throws_ok(
  format('SELECT admissions.request_leave(%L::uuid, ''medical'', ''leave/evidence3.pdf'', CURRENT_DATE)', (SELECT id FROM t_enrol_leave)),
  '23514', NULL,
  'a third consecutive run of leave is refused'
);

-- ============================================================
-- 13. READMISSION
-- ============================================================
SELECT pg_temp.as_user('77777777-7777-7777-7777-777777777777');
CREATE TEMP TABLE t_app_readmit AS
SELECT admissions.start_application(
  p_family_id := (SELECT family_id FROM t_cls),
  p_level_run_id := (SELECT id FROM t_run_cls_future),
  p_entry_level := 'beginner',
  p_date_of_birth := (CURRENT_DATE - INTERVAL '29 years')::date,
  p_country_code := 'NG'
) AS id;

INSERT INTO admissions.application_documents (application_id, applicant_id, kind, storage_path, original_filename, mime_type, size_bytes)
VALUES
  ((SELECT id FROM t_app_readmit), '77777777-7777-7777-7777-777777777777', 'enrolment_proof', 'readmit/proof.pdf', 'proof.pdf', 'application/pdf', 1024),
  ((SELECT id FROM t_app_readmit), '77777777-7777-7777-7777-777777777777', 'government_id', 'readmit/id.jpg', 'id.jpg', 'image/jpeg', 1024),
  ((SELECT id FROM t_app_readmit), '77777777-7777-7777-7777-777777777777', 'passport_photo', 'readmit/photo.png', 'photo.png', 'image/png', 1024);

SELECT admissions.submit_application((SELECT id FROM t_app_readmit));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
SELECT admissions.decide_application((SELECT id FROM t_app_readmit), 'admitted', 'documents verified');
SELECT pg_temp.as_user('77777777-7777-7777-7777-777777777777');
SELECT admissions.accept_offer((SELECT id FROM admissions.offers WHERE application_id = (SELECT id FROM t_app_readmit)));
SELECT pg_temp.as_user('bbbbbbbb-1111-1111-1111-111111111111', true, true);
CREATE TEMP TABLE t_enrol_readmit AS
SELECT admissions.finalise_enrolment((SELECT id FROM t_app_readmit), now(), 'pay-readmit') AS id;

-- Fixture: a passed Beginner level 12 months ago and a passed Intermediate
-- level 36 months ago. The progress trigger is disabled to set the dates.
ALTER TABLE academic.student_level_progress DISABLE TRIGGER trg_progress_rules;

UPDATE academic.student_level_progress
SET result = 'passed', status = 'completed', access = 'restricted',
    updated_at = now() - INTERVAL '12 months'
WHERE student_id = '77777777-7777-7777-7777-777777777777'
  AND programme_id = (SELECT programme_id FROM t_cls)
  AND level = 'beginner';

INSERT INTO academic.student_level_progress (
  student_id, programme_id, family_id, level, attempt_number, result, status, access, updated_at
) VALUES (
  '77777777-7777-7777-7777-777777777777', (SELECT programme_id FROM t_cls), (SELECT family_id FROM t_cls),
  'intermediate', 1, 'passed', 'completed', 'restricted', now() - INTERVAL '36 months'
);

ALTER TABLE academic.student_level_progress ENABLE TRIGGER trg_progress_rules;

CREATE TEMP TABLE t_readmit AS
SELECT admissions.request_readmission(
  '77777777-7777-7777-7777-777777777777',
  (SELECT family_id FROM t_cls),
  'withdrew'::admissions.readmission_basis,
  (SELECT id FROM t_enrol_readmit)
) AS id;

SELECT is(
  (SELECT credited_levels::text FROM admissions.readmission_cases WHERE id = (SELECT id FROM t_readmit)),
  '{beginner}',
  'readmission credits levels passed within 24 months and not older ones'
);

SELECT throws_ok(
  format('SELECT admissions.request_readmission(%L::uuid, %L::uuid, ''expelled''::admissions.readmission_basis, %L::uuid)',
    '77777777-7777-7777-7777-777777777777', (SELECT family_id FROM t_cls), (SELECT id FROM t_enrol_readmit)),
  '23514', NULL,
  'an expelled person cannot be readmitted without the panel and the Academic Director'
);

CREATE TEMP TABLE t_panel AS
WITH ins AS (
  INSERT INTO core.panels (panel_type, case_ref, chair_user_id, status, decided_at, decided_by)
  VALUES ('appeals', 'SM-C-EXPEL-1', 'bbbbbbbb-7777-7777-7777-777777777777', 'decided', now(),
          'bbbbbbbb-7777-7777-7777-777777777777')
  RETURNING id
)
SELECT id FROM ins;

SELECT ok(
  admissions.request_readmission(
    '77777777-7777-7777-7777-777777777777',
    (SELECT family_id FROM t_cls),
    'expelled'::admissions.readmission_basis,
    (SELECT id FROM t_enrol_readmit),
    (SELECT id FROM t_panel),
    'bbbbbbbb-7777-7777-7777-777777777777'
  ) IS NOT NULL,
  'an expelled person can be readmitted with the panel recommendation and the Academic Director''s decision'
);

-- ============================================================
-- 14. CONSOLIDATION REISSUES THE NUMBER AND KEEPS THE STUDENT ID
-- ============================================================
CREATE TEMP TABLE t_before_move AS
SELECT admission_number, student_id
FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol2);

CREATE TEMP TABLE t_before_student_number AS
SELECT student_number FROM admissions.student_ids
WHERE person_id = '22222222-2222-2222-2222-222222222222';

CREATE TEMP TABLE t_cons_intake AS
WITH ins AS (
  INSERT INTO academic.intakes (label, starts_on, applications_open_on, status)
  VALUES ('SM-C Consolidation Intake', CURRENT_DATE + 90, CURRENT_DATE - 5, 'open')
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE t_cons_round AS
WITH ins AS (
  INSERT INTO academic.consolidation_rounds (intake_id, ran_by, map_version, min_committed)
  VALUES ((SELECT id FROM t_cons_intake), '00000000-0000-0000-0000-000000000001', 1, 10)
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE t_cons_offer AS
WITH ins AS (
  INSERT INTO academic.consolidation_offers (
    round_id, student_id, source_family_id, receiving_family_id, reason
  ) VALUES (
    (SELECT id FROM t_cons_round),
    '22222222-2222-2222-2222-222222222222',
    (SELECT family_id FROM t_cms),
    (SELECT family_id FROM t_cls),
    'test consolidation'
  )
  RETURNING id
)
SELECT id FROM ins;

SELECT academic.resolve_consolidation_offer((SELECT id FROM t_cons_offer), 'accept');

SELECT isnt(
  (SELECT admission_number FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol2)),
  (SELECT admission_number FROM t_before_move),
  'B''s consolidation move reissues the admission number'
);
SELECT is(
  (SELECT family_id FROM admissions.enrolments WHERE id = (SELECT id FROM t_enrol2)),
  (SELECT family_id FROM t_cls),
  'the enrolment moves to the receiving family'
);
SELECT is(
  (SELECT superseded_at IS NOT NULL FROM academic.admission_numbers
   WHERE number = (SELECT admission_number FROM t_before_move)),
  true,
  'the old admission number is marked superseded'
);
SELECT is(
  (SELECT student_number FROM admissions.student_ids
   WHERE person_id = '22222222-2222-2222-2222-222222222222'),
  (SELECT student_number FROM t_before_student_number),
  'the lifetime Student ID is kept'
);
SELECT ok(
  (SELECT student_number LIKE 'ISOA-%' FROM admissions.student_ids
   WHERE person_id = '22222222-2222-2222-2222-222222222222'),
  'the Student ID uses the configured prefix'
);
SELECT is(
  (SELECT right(student_number, 1)::int FROM admissions.student_ids
   WHERE person_id = '22222222-2222-2222-2222-222222222222'),
  admissions.luhn_check_digit(
    (SELECT split_part(student_number, '-', 2) FROM admissions.student_ids
     WHERE person_id = '22222222-2222-2222-2222-222222222222')
  ),
  'the Student ID check digit is valid'
);
SELECT ok(
  NOT has_function_privilege('authenticated', 'admissions.issue_student_id(uuid)', 'EXECUTE'),
  'internal numbering is not exposed to students'
);
SELECT ok(
  has_function_privilege('service_role', 'admissions.issue_student_id(uuid)', 'EXECUTE'),
  'the scheduler can use internal numbering'
);

SELECT * FROM finish();
ROLLBACK;
