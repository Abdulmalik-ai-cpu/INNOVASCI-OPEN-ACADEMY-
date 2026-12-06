-- pgTAP tests for SM-G: document engine, marks, stamps, signatures,
-- verification, badges, portfolio consent, clearance and erasure.
BEGIN;
SELECT no_plan();

CREATE OR REPLACE FUNCTION pg_temp.as_user(p_user uuid, p_staff boolean DEFAULT true, p_mfa boolean DEFAULT true)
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

-- ============================================================
-- FIXTURES
-- ============================================================
INSERT INTO auth.users (id, instance_id, aud, role, email, email_confirmed_at, raw_app_meta_data, raw_user_meta_data)
VALUES
  ('11111111-1111-1111-1111-111111111111','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-student1@example.test',now(),'{}','{}'),
  ('11111111-1111-1111-1111-111111111112','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-student2@example.test',now(),'{}','{}'),
  ('22222222-2222-2222-2222-222222222222','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-registrar@example.test',now(),'{}','{}'),
  ('33333333-3333-3333-3333-333333333333','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-ad@example.test',now(),'{}','{}'),
  ('44444444-4444-4444-4444-444444444444','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-super@example.test',now(),'{}','{}'),
  ('55555555-5555-5555-5555-555555555555','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-support@example.test',now(),'{}','{}'),
  ('66666666-6666-6666-6666-666666666666','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-dpo@example.test',now(),'{}','{}'),
  ('77777777-7777-7777-7777-777777777777','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-finance@example.test',now(),'{}','{}'),
  ('88888888-8888-8888-8888-888888888888','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-careers@example.test',now(),'{}','{}'),
  ('99999999-9999-9999-9999-999999999999','00000000-0000-0000-0000-000000000000','authenticated','authenticated','g-partner@example.test',now(),'{}','{}')
ON CONFLICT (id) DO NOTHING;

INSERT INTO core.profiles (user_id, legal_name, display_name, kind, status, country_code)
VALUES
  ('11111111-1111-1111-1111-111111111111','Grace Student','Grace Student','student','active','NG'),
  ('11111111-1111-1111-1111-111111111112','David Entrant','David Entrant','student','active','NG'),
  ('22222222-2222-2222-2222-222222222222','Rita Registrar','Rita Registrar','staff','active','NG'),
  ('33333333-3333-3333-3333-333333333333','Ada Director','Ada Director','staff','active','NG'),
  ('44444444-4444-4444-4444-444444444444','Sam Super','Sam Super','staff','active','NG'),
  ('55555555-5555-5555-5555-555555555555','Sue Support','Sue Support','staff','active','NG'),
  ('66666666-6666-6666-6666-666666666666','Dora DPO','Dora DPO','staff','active','NG'),
  ('77777777-7777-7777-7777-777777777777','Femi Finance','Femi Finance','staff','active','NG'),
  ('88888888-8888-8888-8888-888888888888','Cara Careers','Cara Careers','staff','active','NG'),
  ('99999999-9999-9999-9999-999999999999','Peter Partner','Peter Partner','partner','active','NG')
ON CONFLICT (user_id) DO NOTHING;

SELECT pg_temp.as_user('00000000-0000-0000-0000-000000000001', true, true);
INSERT INTO core.staff_accounts (user_id, status, mfa_enrolled_at, webauthn_enrolled_at)
SELECT u, 'active', now(), now()
FROM unnest(ARRAY[
  '22222222-2222-2222-2222-222222222222'::uuid,
  '33333333-3333-3333-3333-333333333333'::uuid,
  '44444444-4444-4444-4444-444444444444'::uuid,
  '55555555-5555-5555-5555-555555555555'::uuid,
  '66666666-6666-6666-6666-666666666666'::uuid,
  '77777777-7777-7777-7777-777777777777'::uuid,
  '88888888-8888-8888-8888-888888888888'::uuid
]) u
ON CONFLICT (user_id) DO NOTHING;

SELECT pg_temp.as_user('00000000-0000-0000-0000-000000000001', true, true);
INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, assigned_by)
VALUES
  ('22222222-2222-2222-2222-222222222222','Registrar',NULL,NULL,CURRENT_DATE,'00000000-0000-0000-0000-000000000001'),
  ('33333333-3333-3333-3333-333333333333','AcademicDirector',NULL,NULL,CURRENT_DATE,'00000000-0000-0000-0000-000000000001'),
  ('44444444-4444-4444-4444-444444444444','SuperAdmin',NULL,NULL,CURRENT_DATE,'00000000-0000-0000-0000-000000000001'),
  ('55555555-5555-5555-5555-555555555555','Support',NULL,NULL,CURRENT_DATE,'00000000-0000-0000-0000-000000000001'),
  ('66666666-6666-6666-6666-666666666666','DataProtectionOfficer',NULL,NULL,CURRENT_DATE,'00000000-0000-0000-0000-000000000001'),
  ('77777777-7777-7777-7777-777777777777','FinanceOfficer',NULL,NULL,CURRENT_DATE,'00000000-0000-0000-0000-000000000001'),
  ('88888888-8888-8888-8888-888888888888','CareerServicesOfficer',NULL,NULL,CURRENT_DATE,'00000000-0000-0000-0000-000000000001')
ON CONFLICT DO NOTHING;

INSERT INTO credentials.signatories (user_id, role, certificate_ref, valid_from, valid_to, status)
VALUES
  ('22222222-2222-2222-2222-222222222222','Registrar','vault:signatory/test-registrar', now()-interval '1 day', now()+interval '1 year','active'),
  ('33333333-3333-3333-3333-333333333333','AcademicDirector','vault:signatory/test-ad', now()-interval '1 day', now()+interval '1 year','active')
ON CONFLICT (user_id, role) DO NOTHING;

CREATE TEMP TABLE t_family AS
SELECT f.id AS family_id, p.id AS programme_id, f.code AS family_code, f.domain_id
FROM org.programme_families f JOIN org.programmes p ON p.family_id = f.id
WHERE f.code = 'CLS-01';
CREATE TEMP TABLE t_other_family AS
SELECT id AS family_id FROM org.programme_families WHERE code = 'CLS-02';

CREATE TEMP TABLE t_intake AS SELECT id FROM academic.intakes ORDER BY starts_on LIMIT 1;
CREATE TEMP TABLE t_cohort AS
WITH ins AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  VALUES ((SELECT programme_id FROM t_family),(SELECT id FROM t_intake),'active')
  RETURNING id
) SELECT id FROM ins;

CREATE TEMP TABLE t_run_b AS
WITH ins AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, ends_on, status, kind)
  VALUES ((SELECT id FROM t_cohort),(SELECT family_id FROM t_family),(SELECT id FROM t_intake),'beginner',CURRENT_DATE-240,CURRENT_DATE-150,'planned','new_beginner')
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_run_i AS
WITH ins AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, ends_on, status, kind)
  VALUES ((SELECT id FROM t_cohort),(SELECT family_id FROM t_family),(SELECT id FROM t_intake),'intermediate',CURRENT_DATE-140,CURRENT_DATE-50,'planned','continuity')
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_run_a AS
WITH ins AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, ends_on, status, kind)
  VALUES ((SELECT id FROM t_cohort),(SELECT family_id FROM t_family),(SELECT id FROM t_intake),'advanced',CURRENT_DATE-40,CURRENT_DATE-30,'planned','continuity')
  RETURNING id
) SELECT id FROM ins;

CREATE TEMP TABLE t_course_b AS
WITH ins AS (
  INSERT INTO delivery.courses (code,title,hours,owner_id,domain_id)
  VALUES ('G-B1','Credential test course B',10,'22222222-2222-2222-2222-222222222222',(SELECT domain_id FROM t_family))
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_course_i AS
WITH ins AS (
  INSERT INTO delivery.courses (code,title,hours,owner_id,domain_id)
  VALUES ('G-I1','Credential test course I',10,'22222222-2222-2222-2222-222222222222',(SELECT domain_id FROM t_family))
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_course_a AS
WITH ins AS (
  INSERT INTO delivery.courses (code,title,hours,owner_id,domain_id)
  VALUES ('G-A1','Credential test course A',10,'22222222-2222-2222-2222-222222222222',(SELECT domain_id FROM t_family))
  RETURNING id
) SELECT id FROM ins;

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
INSERT INTO admissions.applications (applicant_id, family_id, level_run_id, entry_level, status)
VALUES
  ('11111111-1111-1111-1111-111111111111',(SELECT family_id FROM t_family),(SELECT id FROM t_run_b),'beginner','admitted'),
  ('11111111-1111-1111-1111-111111111112',(SELECT family_id FROM t_family),(SELECT id FROM t_run_b),'intermediate','admitted');

INSERT INTO admissions.offers (application_id, applicant_id, sent_at, expires_at, accepted_at, terms_version, weekly_effort_hours)
SELECT a.id, a.applicant_id, now()-interval '60 days', now()+interval '30 days', now()-interval '50 days', '2026-11-27', 8
FROM admissions.applications a
WHERE a.applicant_id IN ('11111111-1111-1111-1111-111111111111','11111111-1111-1111-1111-111111111112');

INSERT INTO admissions.enrolments (student_id, application_id, offer_id, programme_id, family_id, level_run_id, status, first_installment_paid_at)
SELECT a.applicant_id, a.id, o.id, (SELECT programme_id FROM t_family), (SELECT family_id FROM t_family),
       (SELECT id FROM t_run_b), 'active', now()-interval '30 days'
FROM admissions.applications a JOIN admissions.offers o ON o.application_id = a.id
WHERE a.applicant_id IN ('11111111-1111-1111-1111-111111111111','11111111-1111-1111-1111-111111111112');

INSERT INTO admissions.student_ids (person_id, student_number)
VALUES
  ('11111111-1111-1111-1111-111111111111','IOA-STU-G-0001'),
  ('11111111-1111-1111-1111-111111111112','IOA-STU-G-0002');

INSERT INTO admissions.advanced_standing (enrolment_id, student_id, programme_id, level, basis, approved_by)
SELECT e.id, e.student_id, e.programme_id, 'beginner', 'direct_entry_evidence', '33333333-3333-3333-3333-333333333333'
FROM admissions.enrolments e
WHERE e.student_id = '11111111-1111-1111-1111-111111111112';

INSERT INTO academic.student_level_progress (student_id, programme_id, family_id, level, level_run_id, result, status, access)
VALUES
  ('11111111-1111-1111-1111-111111111111',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'beginner',(SELECT id FROM t_run_b),'passed','active','full'),
  ('11111111-1111-1111-1111-111111111111',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'intermediate',(SELECT id FROM t_run_i),'passed','active','full'),
  ('11111111-1111-1111-1111-111111111111',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'advanced',(SELECT id FROM t_run_a),'passed','active','full'),
  ('11111111-1111-1111-1111-111111111112',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'beginner',(SELECT id FROM t_run_b),'passed','active','full'),
  ('11111111-1111-1111-1111-111111111112',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'intermediate',(SELECT id FROM t_run_i),'passed','active','full'),
  ('11111111-1111-1111-1111-111111111112',(SELECT programme_id FROM t_family),(SELECT family_id FROM t_family),'advanced',(SELECT id FROM t_run_a),'passed','active','full');

INSERT INTO assessment.level_results (student_id, level_run_id, tests_pct, project, exam, total, band, result, published_at, final_at)
VALUES
  ('11111111-1111-1111-1111-111111111111',(SELECT id FROM t_run_b),70,72,74,72,'distinction','passed',now()-interval '25 days',now()-interval '22 days'),
  ('11111111-1111-1111-1111-111111111111',(SELECT id FROM t_run_i),68,70,72,70,'distinction','passed',now()-interval '25 days',now()-interval '22 days'),
  ('11111111-1111-1111-1111-111111111111',(SELECT id FROM t_run_a),66,68,70,68,'merit','passed',now()-interval '25 days',now()-interval '22 days'),
  ('11111111-1111-1111-1111-111111111112',(SELECT id FROM t_run_b),60,62,64,62,'merit','passed',now()-interval '25 days',now()-interval '22 days'),
  ('11111111-1111-1111-1111-111111111112',(SELECT id FROM t_run_i),61,63,65,63,'merit','passed',now()-interval '25 days',now()-interval '22 days'),
  ('11111111-1111-1111-1111-111111111112',(SELECT id FROM t_run_a),64,66,68,66,'merit','passed',now()-interval '25 days',now()-interval '22 days');

INSERT INTO assessment.gradebook_entries (student_id, level_run_id, course_id, family_id, component, score)
VALUES
  ('11111111-1111-1111-1111-111111111111',(SELECT id FROM t_run_b),(SELECT id FROM t_course_b),(SELECT family_id FROM t_family),'project',72),
  ('11111111-1111-1111-1111-111111111111',(SELECT id FROM t_run_i),(SELECT id FROM t_course_i),(SELECT family_id FROM t_family),'project',70),
  ('11111111-1111-1111-1111-111111111111',(SELECT id FROM t_run_a),(SELECT id FROM t_course_a),(SELECT family_id FROM t_family),'project',68),
  ('11111111-1111-1111-1111-111111111112',(SELECT id FROM t_run_b),(SELECT id FROM t_course_b),(SELECT family_id FROM t_family),'project',62),
  ('11111111-1111-1111-1111-111111111112',(SELECT id FROM t_run_i),(SELECT id FROM t_course_i),(SELECT family_id FROM t_family),'project',63),
  ('11111111-1111-1111-1111-111111111112',(SELECT id FROM t_run_a),(SELECT id FROM t_course_a),(SELECT family_id FROM t_family),'project',66);

INSERT INTO admissions.leave_cases (enrolment_id, student_id, reason, starts_on, runs_requested, status, returned_on, decided_by)
SELECT e.id, e.student_id, 'Medical leave', CURRENT_DATE-120, 1, 'returned', CURRENT_DATE-90, '33333333-3333-3333-3333-333333333333'
FROM admissions.enrolments e WHERE e.student_id = '11111111-1111-1111-1111-111111111112';

INSERT INTO admissions.family_changes (enrolment_id, student_id, kind, from_family_id, to_family_id, status, decided_by, decided_at)
SELECT e.id, e.student_id, 'between_levels', (SELECT family_id FROM t_family), (SELECT family_id FROM t_other_family),
       'approved', '33333333-3333-3333-3333-333333333333', now()-interval '80 days'
FROM admissions.enrolments e WHERE e.student_id = '11111111-1111-1111-1111-111111111112';

SELECT pg_temp.as_user('77777777-7777-7777-7777-777777777777', true, true);
SELECT credentials.record_fee_clearance('11111111-1111-1111-1111-111111111111',(SELECT programme_id FROM t_family),true,0,'NGN','{}'::jsonb);
SELECT credentials.record_fee_clearance('11111111-1111-1111-1111-111111111112',(SELECT programme_id FROM t_family),true,0,'NGN','{}'::jsonb);

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);

-- ============================================================
-- G: DOCUMENT LIBRARY, MARKS AND STAMPS
-- ============================================================
SELECT is((SELECT count(*) FROM credentials.assert_marks_complete()), 0::bigint,
  'G: every document type has a mark row');
SELECT is((SELECT count(*) FROM credentials.templates WHERE status = 'approved'), 25::bigint,
  'G: every document type has an approved template');
SELECT is((SELECT count(*) FROM credentials.stamp_codes), 29::bigint,
  'G: the 29-stamp set is present');
SELECT is((SELECT count(*) FROM credentials.document_marks WHERE signature_rule = 'dual'), 2::bigint,
  'G: only certificates and transcripts are dual-signed');

SELECT throws_ok(
  $$ SELECT credentials.build_certificate('99999999-9999-9999-9999-999999999999'::uuid, (SELECT programme_id FROM t_family)) $$,
  '23514', NULL, 'G: a certificate requires a final pass in Advanced');

SELECT lives_ok(
  $$ SELECT credentials.issue_document('level_statement','11111111-1111-1111-1111-111111111111'::uuid,'{"level":"beginner"}'::jsonb) $$,
  'G: a level statement is issued after a final pass in that level');
UPDATE assessment.level_results SET final_at = NULL
WHERE student_id = '11111111-1111-1111-1111-111111111111' AND level_run_id = (SELECT id FROM t_run_b);
SELECT throws_ok(
  $$ SELECT credentials.issue_document('level_statement','11111111-1111-1111-1111-111111111111'::uuid,'{"level":"beginner"}'::jsonb) $$,
  '23514', NULL, 'G: a level statement is refused without a final pass');
UPDATE assessment.level_results SET final_at = now() - interval '22 days'
WHERE student_id = '11111111-1111-1111-1111-111111111111' AND level_run_id = (SELECT id FROM t_run_b);

SELECT throws_ok(
  $$ SELECT credentials.issue_document('circular','11111111-1111-1111-1111-111111111111'::uuid,'{"body":"This is a degree certificate"}'::jsonb) $$,
  '23514', NULL, 'G: no document may describe itself as a degree');

-- ============================================================
-- G: CERTIFICATE ISSUING AND DUAL PKI SIGNING
-- ============================================================
CREATE TEMP TABLE t_cert AS
SELECT credentials.issue_document('certificate','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) AS id;

SELECT is((SELECT status FROM credentials.documents WHERE id = (SELECT id FROM t_cert)), 'draft',
  'G: an unsigned certificate is not marked issued');
SELECT is((SELECT count(*) FROM credentials.documents WHERE id = (SELECT id FROM t_cert)
           AND data_snapshot::text ILIKE '%degree%'), 0::bigint,
  'G: the certificate snapshot contains no degree wording');
SELECT ok((SELECT data_snapshot ? 'asset_versions' FROM credentials.documents WHERE id = (SELECT id FROM t_cert)),
  'G: the snapshot records the asset versions used');
SELECT is((SELECT data_snapshot->'asset_versions'->>'seal' FROM credentials.documents WHERE id = (SELECT id FROM t_cert)),
  '1', 'G: the seal version is recorded on the document');

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
CREATE TEMP TABLE t_auth_r AS SELECT credentials.start_signing_authorisation('batch-cert') AS id;
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
CREATE TEMP TABLE t_auth_a AS SELECT credentials.start_signing_authorisation('batch-cert') AS id;

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT is(credentials.sign_document((SELECT id FROM t_cert),(SELECT id FROM t_auth_r)),
  'draft'::credentials.document_status,
  'G: one signature is not enough for a certificate');
SELECT throws_ok(
  $$ SELECT credentials.sign_document((SELECT id FROM t_cert),(SELECT id FROM t_auth_r)) $$,
  '23514', NULL, 'G: the same signatory cannot sign a certificate twice');
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT is(credentials.sign_document((SELECT id FROM t_cert),(SELECT id FROM t_auth_a)),
  'issued'::credentials.document_status,
  'G: the second required signature marks the certificate issued');
SELECT is((SELECT count(*) FROM credentials.document_signatures WHERE document_id = (SELECT id FROM t_cert)),
  2::bigint, 'G: the certificate carries two PKI signatures');
SELECT is((SELECT status FROM credentials.documents WHERE id = (SELECT id FROM t_cert)), 'issued',
  'G: the certificate status is issued');

SELECT throws_ok(
  $$ SELECT credentials.sign_document((SELECT id FROM t_cert), gen_random_uuid()) $$,
  '23514', NULL, 'G: an already-issued document cannot be signed again');

-- ============================================================
-- G: DETERMINISTIC HASH AND REISSUE
-- ============================================================
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT is(credentials.snapshot_hash(1,'{"a":1,"b":2}'::jsonb),
          credentials.snapshot_hash(1,'{"b":2,"a":1}'::jsonb),
  'G: the same snapshot and template version give the same hash');

CREATE TEMP TABLE t_cert2 AS
SELECT credentials.issue_document('certificate','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) AS id;
SELECT is((SELECT sha256 FROM credentials.documents WHERE id = (SELECT id FROM t_cert2)),
          (SELECT sha256 FROM credentials.documents WHERE id = (SELECT id FROM t_cert)),
  'G: two identical snapshots produce the same file hash');

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
CREATE TEMP TABLE t_auth_r2 AS SELECT credentials.start_signing_authorisation('batch-cert2') AS id;
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
CREATE TEMP TABLE t_auth_a2 AS SELECT credentials.start_signing_authorisation('batch-cert2') AS id;
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT credentials.sign_document((SELECT id FROM t_cert2),(SELECT id FROM t_auth_r2));
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT credentials.sign_document((SELECT id FROM t_cert2),(SELECT id FROM t_auth_a2));

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
CREATE TEMP TABLE t_reissue AS
SELECT credentials.reissue_document((SELECT id FROM t_cert),'Damaged PDF') AS id;
SELECT is((SELECT status FROM credentials.documents WHERE id = (SELECT id FROM t_cert)), 'superseded',
  'G: a reissue marks the earlier record superseded');
SELECT is((SELECT supersedes_id FROM credentials.documents WHERE id = (SELECT id FROM t_reissue)),
  (SELECT id FROM t_cert), 'G: the reissue links to the record it supersedes');
SELECT is((SELECT sha256 FROM credentials.documents WHERE id = (SELECT id FROM t_reissue)),
  (SELECT sha256 FROM credentials.documents WHERE id = (SELECT id FROM t_cert)),
  'G: a reissue keeps the original snapshot hash');

-- ============================================================
-- G: STATUS STAMPS
-- ============================================================
SELECT is(credentials.document_status_stamp((SELECT id FROM t_reissue)), 'DRAFT',
  'G: a draft document gets the DRAFT stamp');
SELECT is(credentials.document_status_stamp((SELECT id FROM t_cert)), 'SUPERSEDED',
  'G: a superseded document gets SUPERSEDED on lookup');
SELECT is(credentials.status_stamp('revoked', false), 'REVOKED',
  'G: a revoked document gets the REVOKED stamp');
SELECT is(credentials.status_stamp('issued', true), 'SPECIMEN',
  'G: a test document gets the SPECIMEN stamp');
SELECT ok(NOT EXISTS (
  SELECT 1 FROM credentials.documents d
  WHERE NOT d.is_test AND credentials.status_stamp(d.status, d.is_test) = 'SPECIMEN'
), 'G: SPECIMEN never appears on a non-test document');

-- ============================================================
-- G: UNAVAILABLE SIGNER CERTIFICATE
-- ============================================================
CREATE TEMP TABLE t_cert3 AS
SELECT credentials.issue_document('certificate','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) AS id;
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
CREATE TEMP TABLE t_auth_r3 AS SELECT credentials.start_signing_authorisation('batch-cert3') AS id;
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
CREATE TEMP TABLE t_auth_a3 AS SELECT credentials.start_signing_authorisation('batch-cert3') AS id;
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT credentials.sign_document((SELECT id FROM t_cert3),(SELECT id FROM t_auth_r3));
UPDATE credentials.signatories SET status = 'expired' WHERE role = 'AcademicDirector';
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT throws_ok(
  $$ SELECT credentials.sign_document((SELECT id FROM t_cert3),(SELECT id FROM t_auth_a3)) $$,
  '42501', NULL, 'G: an unavailable signer certificate cannot sign');
SELECT is((SELECT status FROM credentials.documents WHERE id = (SELECT id FROM t_cert3)), 'draft',
  'G: a document with an unavailable signer certificate is not marked issued');
UPDATE credentials.signatories SET status = 'active' WHERE role = 'AcademicDirector';

-- ============================================================
-- G: BADGES
-- ============================================================
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
CREATE TEMP TABLE t_badge AS SELECT credentials.issue_badge((SELECT id FROM t_cert2)) AS id;
SELECT ok(credentials.badge_valid((SELECT assertion_json FROM credentials.badges WHERE id = (SELECT id FROM t_badge))),
  'G: the badge validates against the Open Badges 3.0 structure');
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT credentials.revoke_badge((SELECT id FROM t_cert2),'Test revocation');
SELECT ok(NOT credentials.badge_valid((SELECT assertion_json FROM credentials.badges WHERE id = (SELECT id FROM t_badge))),
  'G: the badge fails validation after revocation');
SELECT is((SELECT assertion_json->'credentialStatus'->>'status' FROM credentials.badges WHERE id = (SELECT id FROM t_badge)),
  'revoked', 'G: the revoked badge assertion records the revoked status');
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT credentials.revoke_document((SELECT id FROM t_cert2),'Test revocation of the credential');

-- ============================================================
-- G: VERIFICATION PAGE
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, false);
INSERT INTO credentials.share_consents (document_id, show_name, show_grades)
VALUES ((SELECT id FROM t_cert2), true, false);
SELECT is((api.verify_document((SELECT reference_no FROM credentials.documents WHERE id = (SELECT id FROM t_cert2)))->>'result'),
  'revoked', 'G: the verification page shows a revoked document');
SELECT is((api.verify_document((SELECT reference_no FROM credentials.documents WHERE id = (SELECT id FROM t_cert)))->>'result'),
  'superseded', 'G: the verification page shows a superseded document');
SELECT is((api.verify_document('IOA-NOPE-2027-00000000')->>'result'), 'not_found',
  'G: an unknown reference returns not_found');
SELECT is((api.verify_document('Grace Student')->>'result'), 'not_found',
  'G: the verification page offers no search by name');
SELECT ok(NOT EXISTS (
  SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
  WHERE n.nspname IN ('credentials','api') AND p.proname ILIKE '%search%'
), 'G: no name-search function exists');

-- ============================================================
-- G: TRANSCRIPT CONTENT
-- ============================================================
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
CREATE TEMP TABLE t_tr AS
SELECT credentials.issue_document('transcript','11111111-1111-1111-1111-111111111112'::uuid,'{}'::jsonb) AS id;
SELECT is((SELECT data_snapshot->'exempt_levels' FROM credentials.documents WHERE id = (SELECT id FROM t_tr)),
  '["beginner"]'::jsonb, 'G: a direct entrant transcript shows exempt levels as exempt');
SELECT is((SELECT (data_snapshot->>'no_cumulative_gpa')::boolean FROM credentials.documents WHERE id = (SELECT id FROM t_tr)),
  true, 'G: the transcript has no cumulative GPA');
SELECT is((SELECT (data_snapshot->>'programme_result')::numeric FROM credentials.documents WHERE id = (SELECT id FROM t_tr)),
  64.5, 'G: the programme result averages only the levels taken');
SELECT ok(NOT EXISTS (
  SELECT 1 FROM credentials.documents d,
       jsonb_array_elements(d.data_snapshot->'levels') l,
       jsonb_array_elements(l->'courses') c
  WHERE d.id = (SELECT id FROM t_tr) AND c->>'listed_under' <> 'CLS-01'
), 'G: every course is listed under the student''s own family');
SELECT ok((SELECT jsonb_array_length(data_snapshot->'notes') FROM credentials.documents WHERE id = (SELECT id FROM t_tr)) >= 2,
  'G: leave and family change appear as dated notes');
SELECT ok(NOT EXISTS (
  SELECT 1 FROM credentials.documents d, jsonb_array_elements(d.data_snapshot->'notes') n
  WHERE d.id = (SELECT id FROM t_tr) AND (n ? 'reason' OR n ? 'narrative')
), 'G: leave and family change notes carry dates only');

-- ============================================================
-- G: VALID VERIFICATION WITH CONSENT
-- ============================================================
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
CREATE TEMP TABLE t_valid AS
SELECT credentials.issue_document('certificate','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) AS id;
CREATE TEMP TABLE t_auth_rv AS SELECT credentials.start_signing_authorisation('batch-valid') AS id;
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
CREATE TEMP TABLE t_auth_av AS SELECT credentials.start_signing_authorisation('batch-valid') AS id;
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT credentials.sign_document((SELECT id FROM t_valid),(SELECT id FROM t_auth_rv));
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT credentials.sign_document((SELECT id FROM t_valid),(SELECT id FROM t_auth_av));

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, false);
INSERT INTO credentials.share_consents (document_id, show_name, show_grades)
VALUES ((SELECT id FROM t_valid), true, false);
SELECT is((api.verify_document((SELECT reference_no FROM credentials.documents WHERE id = (SELECT id FROM t_valid)))->>'result'),
  'valid', 'G: the verification page shows a valid document');
SELECT is((api.verify_document((SELECT reference_no FROM credentials.documents WHERE id = (SELECT id FROM t_valid)))->>'holder_name'),
  'Grace Student', 'G: the holder name appears only with consent');
SELECT ok(NOT (api.verify_document((SELECT reference_no FROM credentials.documents WHERE id = (SELECT id FROM t_valid))) ? 'overall_result'),
  'G: grades are hidden until the holder switches them on');
UPDATE credentials.share_consents SET show_grades = true WHERE document_id = (SELECT id FROM t_valid);
SELECT ok((api.verify_document((SELECT reference_no FROM credentials.documents WHERE id = (SELECT id FROM t_valid))) ? 'overall_result'),
  'G: grades appear only when the holder switches them on');
UPDATE credentials.share_consents SET withdrawn_at = now() WHERE document_id = (SELECT id FROM t_valid);
SELECT ok(NOT (api.verify_document((SELECT reference_no FROM credentials.documents WHERE id = (SELECT id FROM t_valid))) ? 'holder_name'),
  'G: withdrawing sharing removes the holder name from verification');

-- ============================================================
-- G: FEE GATE AND CLEARANCE
-- ============================================================
SELECT pg_temp.as_user('77777777-7777-7777-7777-777777777777', true, true);
SELECT credentials.record_fee_clearance('11111111-1111-1111-1111-111111111111',(SELECT programme_id FROM t_family),false,5000000,'NGN','{"instalment":2}'::jsonb);
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT credentials.run_clearance('11111111-1111-1111-1111-111111111111',(SELECT programme_id FROM t_family));
SELECT is((SELECT passed FROM credentials.clearances
           WHERE student_id='11111111-1111-1111-1111-111111111111'
             AND programme_id=(SELECT programme_id FROM t_family) AND check_code='fees_clear'),
  false, 'G: an unpaid balance fails the fees_clear check');
SELECT is((SELECT detail FROM credentials.clearances
           WHERE student_id='11111111-1111-1111-1111-111111111111'
             AND programme_id=(SELECT programme_id FROM t_family) AND check_code='fees_clear'),
  'An instalment is unpaid or unverified', 'G: a blocked student sees the failed check');
SELECT throws_ok(
  $$ SELECT credentials.issue_document('transcript','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) $$,
  '23514', 'An unpaid balance blocks an official transcript',
  'G: an unpaid balance blocks an official transcript');
SELECT lives_ok(
  $$ SELECT credentials.issue_document('provisional_statement','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) $$,
  'G: an unpaid balance never blocks a provisional statement');
SELECT throws_ok(
  $$ SELECT credentials.issue_document('certificate','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) $$,
  '23514', 'Certificate clearance failed: fees_clear',
  'G: a certificate is not issued while any clearance check fails');
SELECT pg_temp.as_user('77777777-7777-7777-7777-777777777777', true, true);
SELECT credentials.record_fee_clearance('11111111-1111-1111-1111-111111111111',(SELECT programme_id FROM t_family),true,0,'NGN','{}'::jsonb);

-- ============================================================
-- G: PROOF MONTHLY CAP
-- ============================================================
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT lives_ok($$ SELECT credentials.issue_document('proof_of_enrolment','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) $$,
  'G: the first proof of enrolment is issued');
SELECT lives_ok($$ SELECT credentials.issue_document('proof_of_enrolment','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) $$,
  'G: the second proof of enrolment is issued');
SELECT lives_ok($$ SELECT credentials.issue_document('proof_of_enrolment','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) $$,
  'G: the third proof of enrolment is issued');
SELECT throws_ok(
  $$ SELECT credentials.issue_document('proof_of_enrolment','11111111-1111-1111-1111-111111111111'::uuid,'{}'::jsonb) $$,
  '23514', 'The monthly proof limit of 3 has been reached',
  'G: the fourth proof request in a month is refused');
SELECT is(credentials.setting_int('credentials.proofs.monthly_cap',0), 3,
  'G: the proof cap is data');

-- ============================================================
-- G: ASSET VAULT AUTHORISATION
-- ============================================================
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SET LOCAL ROLE authenticated;
SELECT throws_ok(
  $$ INSERT INTO credentials.vault_assets (kind, storage_path, version, uploaded_by)
     VALUES ('seal','test/registrar.png',1,'22222222-2222-2222-2222-222222222222') $$,
  '42501', NULL, 'G: only the Super Admin writes to the Asset Vault');
RESET ROLE;
SELECT pg_temp.as_user('44444444-4444-4444-4444-444444444444', true, true);
SELECT lives_ok($$ SELECT credentials.record_asset('seal','test/super-seal.png',NULL,'test') $$,
  'G: a verified Super Admin session writes to the Asset Vault');
SELECT pg_temp.as_user('44444444-4444-4444-4444-444444444444', false, false);
SELECT throws_ok($$ SELECT credentials.record_asset('seal','test/super-no-factor.png',NULL,'test') $$,
  '42501', NULL, 'G: a Super Admin without a fresh phishing-resistant factor cannot write');
SELECT is((SELECT count(*) FROM information_schema.columns
           WHERE table_schema='credentials' AND column_name ILIKE '%private%'), 0::bigint,
  'G: no credentials table stores a private key');
SELECT ok(NOT EXISTS (
  SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
  WHERE n.nspname='credentials' AND p.prosrc ILIKE '%PRIVATE KEY%'
), 'G: no function definition contains a private key');

-- ============================================================
-- G: PORTFOLIO CONSENT AND WITHDRAWAL
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, false);
CREATE TEMP TABLE t_item AS
WITH ins AS (
  INSERT INTO credentials.portfolio_items (student_id, title, file_path)
  VALUES ('11111111-1111-1111-1111-111111111111','Capstone project','portfolio/item.zip')
  RETURNING id
) SELECT id FROM ins;
SELECT throws_ok(
  $$ SELECT credentials.set_portfolio_visibility((SELECT id FROM t_item),'public',NULL) $$,
  '23514', NULL, 'G: sharing an item needs its own recorded consent');
CREATE TEMP TABLE t_consent AS SELECT platform.record_consent('portfolio_sharing') AS id;
SELECT lives_ok(
  $$ SELECT credentials.set_portfolio_visibility((SELECT id FROM t_item),'public',(SELECT id FROM t_consent)) $$,
  'G: an item may be shared with per-item consent');
SELECT throws_ok(
  $$ INSERT INTO credentials.portfolio_items (student_id, title, visibility)
     VALUES ('11111111-1111-1111-1111-111111111111','No consent','public') $$,
  '23514', NULL, 'G: the database refuses public visibility without consent');
SELECT lives_ok($$ SELECT credentials.withdraw_portfolio_item((SELECT id FROM t_item)) $$,
  'G: a student can withdraw an item');
SELECT is((SELECT visibility::text FROM credentials.portfolio_items WHERE id=(SELECT id FROM t_item)), 'private',
  'G: withdrawal makes the item private immediately');
SELECT ok((SELECT withdrawn_at IS NOT NULL FROM credentials.portfolio_items WHERE id=(SELECT id FROM t_item)),
  'G: withdrawal is recorded');
SELECT credentials.portfolio_withdrawal_sweep();
SELECT ok((SELECT public_hidden_at IS NOT NULL FROM credentials.portfolio_items WHERE id=(SELECT id FROM t_item)),
  'G: the sweep hides the withdrawn item from public and employer views');
SELECT is(credentials.setting_int('credentials.portfolio.withdrawal_days',0), 30,
  'G: the withdrawal window is data');

-- ============================================================
-- G: PORTFOLIO EXPORT AND ERASURE
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, false);
SELECT lives_ok($$ SELECT credentials.request_portfolio_export() $$,
  'G: a student downloads the whole portfolio after Advanced');
UPDATE assessment.level_results SET result='failed'
WHERE student_id='11111111-1111-1111-1111-111111111111'
  AND level_run_id=(SELECT id FROM t_run_a);
SELECT throws_ok($$ SELECT credentials.request_portfolio_export() $$,
  '23514', NULL, 'G: a portfolio download is refused before Advanced');
UPDATE assessment.level_results SET result='passed'
WHERE student_id='11111111-1111-1111-1111-111111111111'
  AND level_run_id=(SELECT id FROM t_run_a);

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111112', false, false);
INSERT INTO credentials.portfolio_items (student_id, title, file_path)
VALUES ('11111111-1111-1111-1111-111111111112','David capstone','portfolio/david.zip');
SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SELECT credentials.erase_person_data('11111111-1111-1111-1111-111111111112', false);
SELECT is((SELECT count(*) FROM credentials.documents WHERE id=(SELECT id FROM t_tr)), 1::bigint,
  'G: erasure keeps the minimal verification record');
SELECT is((SELECT holder_id FROM credentials.documents WHERE id=(SELECT id FROM t_tr)), NULL::uuid,
  'G: erasure removes the holder name unless asked to keep it');
SELECT is((SELECT storage_path FROM credentials.documents WHERE id=(SELECT id FROM t_tr)), NULL::text,
  'G: erasure removes the document file path');
SELECT ok(NOT (SELECT data_snapshot ? 'holder' FROM credentials.documents WHERE id=(SELECT id FROM t_tr)),
  'G: erasure strips the holder data from the snapshot');
SELECT ok((SELECT data_snapshot ? 'reference_no' AND data_snapshot ? 'sha256' AND data_snapshot ? 'type'
           FROM credentials.documents WHERE id=(SELECT id FROM t_tr)),
  'G: the minimal record keeps reference, hash and type');
SELECT is((SELECT count(*) FROM credentials.portfolio_items
           WHERE student_id='11111111-1111-1111-1111-111111111112'), 0::bigint,
  'G: erasure deletes portfolio items');
SELECT ok((SELECT count(*) FROM credentials.erasure_records
           WHERE person_id='11111111-1111-1111-1111-111111111112') = 1,
  'G: erasure is recorded');

-- ============================================================
-- G: RLS AND SUPPORT LIMITS
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, false);
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*) FROM credentials.documents),
          (SELECT count(*) FROM credentials.documents WHERE holder_id='11111111-1111-1111-1111-111111111111'),
          'G: a holder sees only their own documents');
RESET ROLE;

SELECT pg_temp.as_user('55555555-5555-5555-5555-555555555555', true, true);
SELECT set_config('test.valid_ref',(SELECT reference_no FROM credentials.documents WHERE id=(SELECT id FROM t_valid)),true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*) FROM credentials.documents) > 0,
  'G: Support can read documents to resend a link');
UPDATE credentials.documents SET status='revoked' WHERE reference_no=current_setting('test.valid_ref');
RESET ROLE;
SELECT is((SELECT status FROM credentials.documents WHERE reference_no=current_setting('test.valid_ref')), 'issued',
  'G: Support cannot edit a document');

-- ============================================================
-- G: ID CARD TOKEN
-- ============================================================
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
CREATE TEMP TABLE t_idcard AS
SELECT credentials.issue_id_card('11111111-1111-1111-1111-111111111111',
  (SELECT id FROM admissions.enrolments WHERE student_id='11111111-1111-1111-1111-111111111111' LIMIT 1)) AS id;
CREATE TEMP TABLE t_token AS SELECT credentials.new_id_card_token((SELECT id FROM t_idcard)) AS token;
SELECT is((api.id_card_lookup((SELECT token FROM t_token))->>'holder_name'), 'Grace Student',
  'G: a short-lived ID card token returns the holder card');
SELECT is((api.id_card_lookup((SELECT token FROM t_token))->>'photo_allowed'), 'false',
  'G: the ID card photo needs its own consent');

-- ============================================================
-- G: REVOKED STATUS STAMP AND FINAL
-- ============================================================
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT credentials.revoke_document((SELECT id FROM t_cert3),'Proven malpractice finding');
SELECT is(credentials.document_status_stamp((SELECT id FROM t_cert3)), 'REVOKED',
  'G: a revoked document gets the REVOKED stamp on lookup');
SELECT is((api.verify_document((SELECT reference_no FROM credentials.documents WHERE id=(SELECT id FROM t_cert3)))->>'result'),
  'revoked', 'G: the verification page shows the revoked status');

SELECT * FROM finish();
ROLLBACK;
