-- pgTAP tests for SM-E: question bank, exams, marking, moderation, results,
-- extenuating circumstances, incidents, conduct and integrity.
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
  ('11111111-1111-1111-1111-111111111111','00000000-0000-0000-0000-000000000000','authenticated','authenticated','s1@example.test',now(),'{}','{}'),
  ('11111111-1111-1111-1111-111111111112','00000000-0000-0000-0000-000000000000','authenticated','authenticated','s2@example.test',now(),'{}','{}'),
  ('11111111-1111-1111-1111-111111111113','00000000-0000-0000-0000-000000000000','authenticated','authenticated','s3@example.test',now(),'{}','{}'),
  ('22222222-2222-2222-2222-222222222222','00000000-0000-0000-0000-000000000000','authenticated','authenticated','i@example.test',now(),'{}','{}'),
  ('33333333-3333-3333-3333-333333333333','00000000-0000-0000-0000-000000000000','authenticated','authenticated','pl@example.test',now(),'{}','{}'),
  ('44444444-4444-4444-4444-444444444444','00000000-0000-0000-0000-000000000000','authenticated','authenticated','cql@example.test',now(),'{}','{}'),
  ('55555555-5555-5555-5555-555555555555','00000000-0000-0000-0000-000000000000','authenticated','authenticated','ad@example.test',now(),'{}','{}'),
  ('66666666-6666-6666-6666-666666666666','00000000-0000-0000-0000-000000000000','authenticated','authenticated','eo@example.test',now(),'{}','{}'),
  ('77777777-7777-7777-7777-777777777777','00000000-0000-0000-0000-000000000000','authenticated','authenticated','reg@example.test',now(),'{}','{}'),
  ('88888888-8888-8888-8888-888888888888','00000000-0000-0000-0000-000000000000','authenticated','authenticated','fin@example.test',now(),'{}','{}'),
  ('99999999-9999-9999-9999-999999999999','00000000-0000-0000-0000-000000000000','authenticated','authenticated','mod@example.test',now(),'{}','{}'),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','00000000-0000-0000-0000-000000000000','authenticated','authenticated','marker@example.test',now(),'{}','{}'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb','00000000-0000-0000-0000-000000000000','authenticated','authenticated','mentor@example.test',now(),'{}','{}'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc','00000000-0000-0000-0000-000000000000','authenticated','authenticated','sys@example.test',now(),'{}','{}')
ON CONFLICT (id) DO NOTHING;

INSERT INTO core.profiles (user_id, legal_name, display_name, kind, status)
SELECT u.id, u.email, u.email,
       CASE WHEN u.email LIKE 's%@example.test' THEN 'student'::core.profile_kind ELSE 'staff'::core.profile_kind END,
       'active'::core.profile_status
FROM auth.users u
WHERE u.id IN (
  '11111111-1111-1111-1111-111111111111','11111111-1111-1111-1111-111111111112','11111111-1111-1111-1111-111111111113',
  '22222222-2222-2222-2222-222222222222','33333333-3333-3333-3333-333333333333',
  '44444444-4444-4444-4444-444444444444','55555555-5555-5555-5555-555555555555',
  '66666666-6666-6666-6666-666666666666','77777777-7777-7777-7777-777777777777',
  '88888888-8888-8888-8888-888888888888','99999999-9999-9999-9999-999999999999',
  'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
  'cccccccc-cccc-cccc-cccc-cccccccccccc'
)
ON CONFLICT (user_id) DO NOTHING;

SELECT pg_temp.as_user('00000000-0000-0000-0000-000000000001', true, true);
UPDATE platform.gates SET passed_at = now(), passed_by = '00000000-0000-0000-0000-000000000001'
WHERE gate IN ('L1','L3','L5','L7');
UPDATE platform.feature_flags SET enabled = true
WHERE key = 'proctoring.enabled' AND environment = 'local';

CREATE TEMP TABLE t_academy AS SELECT id FROM org.units WHERE unit_type = 'Academy' LIMIT 1;
CREATE TEMP TABLE t_cls AS
SELECT f.id AS family_id, p.id AS programme_id, l.id AS level_id
FROM org.programme_families f
JOIN org.programmes p ON p.family_id = f.id
JOIN org.levels l ON l.programme_id = p.id AND l.level = 'beginner'
WHERE f.code = 'CLS-01';
CREATE TEMP TABLE t_domain AS
SELECT d.id FROM org.domains d JOIN org.programme_families f ON f.domain_id = d.id
WHERE f.id = (SELECT family_id FROM t_cls);

INSERT INTO core.role_assignments (user_id, role_type, org_unit_type, org_unit_id, scope_start_date, scope_end_date, assigned_by)
VALUES
  ('22222222-2222-2222-2222-222222222222','Instructor','ProgrammeFamily',(SELECT family_id FROM t_cls),CURRENT_DATE,CURRENT_DATE+365,'00000000-0000-0000-0000-000000000001'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb','MentorTA','ProgrammeFamily',(SELECT family_id FROM t_cls),CURRENT_DATE,CURRENT_DATE+365,'00000000-0000-0000-0000-000000000001'),
  ('99999999-9999-9999-9999-999999999999','AssociateModerator','Academy',(SELECT id FROM t_academy),CURRENT_DATE,CURRENT_DATE+365,'00000000-0000-0000-0000-000000000001'),
  ('33333333-3333-3333-3333-333333333333','ProgrammeLead','Academy',(SELECT id FROM t_academy),CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('44444444-4444-4444-4444-444444444444','CurriculumQualityLead',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('55555555-5555-5555-5555-555555555555','AcademicDirector',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('66666666-6666-6666-6666-666666666666','ExaminationOfficer',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('77777777-7777-7777-7777-777777777777','Registrar',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('88888888-8888-8888-8888-888888888888','FinanceOfficer',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc','SystemAdmin',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001')
ON CONFLICT DO NOTHING;

CREATE TEMP TABLE t_c1 AS
WITH ins AS (
  INSERT INTO delivery.courses (code,title,hours,software_env,hosted_alternative,owner_id,domain_id)
  VALUES ('T-E1','Assessment course',10,'{"name":"Python"}','Colab','22222222-2222-2222-2222-222222222222',(SELECT id FROM t_domain))
  RETURNING id
) SELECT id FROM ins;
INSERT INTO academic.level_course_slots (level_id,course_ref,course_code,course_hours)
VALUES ((SELECT level_id FROM t_cls),(SELECT id FROM t_c1),'T-E1',10);
CREATE TEMP TABLE t_c2 AS
WITH ins AS (
  INSERT INTO delivery.courses (code,title,hours,software_env,hosted_alternative,owner_id,domain_id)
  VALUES ('T-E2','Second assessment course',10,'{"name":"Python"}','Colab','22222222-2222-2222-2222-222222222222',(SELECT id FROM t_domain))
  RETURNING id
) SELECT id FROM ins;
INSERT INTO academic.level_course_slots (level_id,course_ref,course_code,course_hours)
VALUES ((SELECT level_id FROM t_cls),(SELECT id FROM t_c2),'T-E2',10);
CREATE TEMP TABLE t_v1 AS
WITH ins AS (INSERT INTO delivery.course_versions (course_id,version_no,status,created_by)
  SELECT id,1,'draft','22222222-2222-2222-2222-222222222222' FROM t_c1 RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_m1 AS
WITH ins AS (INSERT INTO delivery.modules (course_version_id,title,position) SELECT id,'M1',1 FROM t_v1 RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_l1 AS
WITH ins AS (INSERT INTO delivery.lessons (module_id,title,kind,position,week_hint,content)
  SELECT id,'Recorded','recorded',1,1,'{}'::jsonb FROM t_m1 RETURNING id) SELECT id FROM ins;
INSERT INTO delivery.lesson_assets (lesson_id,stream_uid,duration_s,caption_status,transcript_ref,reviewed_by,reviewed_at)
SELECT id,'stream-e1',600,'reviewed','transcripts/t-e1.txt','44444444-4444-4444-4444-444444444444',now() FROM t_l1;

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT delivery.submit_course_version((SELECT id FROM t_v1));
SELECT pg_temp.as_user('44444444-4444-4444-4444-444444444444', true, true);
SELECT delivery.review_course_version((SELECT id FROM t_v1), '{"quiz_free":true}', '{"video":10}');
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT delivery.approve_course_version((SELECT id FROM t_v1));
SELECT pg_temp.as_user('55555555-5555-5555-5555-555555555555', true, true);
SELECT delivery.publish_course_version((SELECT id FROM t_v1));

CREATE TEMP TABLE t_intake AS
WITH ins AS (INSERT INTO academic.intakes (label,starts_on,applications_open_on,status)
  VALUES ('SM-E test intake',CURRENT_DATE+30,CURRENT_DATE-10,'open') RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_cohort AS
WITH ins AS (INSERT INTO academic.cohorts (programme_id,intake_id,status)
  SELECT (SELECT programme_id FROM t_cls),(SELECT id FROM t_intake),'active' RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_run AS
WITH ins AS (INSERT INTO academic.level_runs (cohort_id,family_id,intake_id,level,starts_on,ends_on,status,kind)
  SELECT (SELECT id FROM t_cohort),(SELECT family_id FROM t_cls),(SELECT id FROM t_intake),
         'beginner',CURRENT_DATE-7,CURRENT_DATE+90,'approved','new_beginner' RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_section AS
WITH ins AS (INSERT INTO academic.sections (level_run_id,label,cap,status)
  SELECT id,'A',30,'open' FROM t_run RETURNING id) SELECT id FROM ins;
INSERT INTO academic.student_level_progress (student_id,programme_id,family_id,level,level_run_id,section_id,result,status,access)
VALUES
  ('11111111-1111-1111-1111-111111111111',(SELECT programme_id FROM t_cls),(SELECT family_id FROM t_cls),'beginner',(SELECT id FROM t_run),(SELECT id FROM t_section),'in_progress','active','full'),
  ('11111111-1111-1111-1111-111111111112',(SELECT programme_id FROM t_cls),(SELECT family_id FROM t_cls),'beginner',(SELECT id FROM t_run),(SELECT id FROM t_section),'in_progress','active','full'),
  ('11111111-1111-1111-1111-111111111113',(SELECT programme_id FROM t_cls),(SELECT family_id FROM t_cls),'beginner',(SELECT id FROM t_run),(SELECT id FROM t_section),'in_progress','active','full');

INSERT INTO platform.agreement_acceptances (user_id,template_code,version,accepted_at,evidence)
VALUES
  ('22222222-2222-2222-2222-222222222222','instructor','1.0',now(),'test'),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','instructor','1.0',now(),'test')
ON CONFLICT DO NOTHING;
INSERT INTO delivery.qualifications (user_id,course_id,approved_by_pl,approved_by_cql,approved_at)
VALUES
  ('22222222-2222-2222-2222-222222222222',(SELECT id FROM t_c1),'33333333-3333-3333-3333-333333333333','44444444-4444-4444-4444-444444444444',now()),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',(SELECT id FROM t_c1),'33333333-3333-3333-3333-333333333333','44444444-4444-4444-4444-444444444444',now())
ON CONFLICT DO NOTHING;
INSERT INTO delivery.onboarding_completions (user_id,module)
SELECT u::uuid,m FROM (VALUES ('22222222-2222-2222-2222-222222222222'),('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa')) AS x(u),
  (VALUES ('m1'),('m2'),('m3'),('m4'),('m5')) AS y(m);

INSERT INTO platform.consents (user_id,purpose_code,wording_version,granted_at,channel)
VALUES
  ('11111111-1111-1111-1111-111111111111','exam_face_check','v1',now(),'portal'),
  ('11111111-1111-1111-1111-111111111112','exam_face_check','v1',now(),'portal')
ON CONFLICT DO NOTHING;

CREATE TEMP TABLE t_assessment AS
WITH ins AS (INSERT INTO assessment.assessments (level_run_id,course_id,kind,weight,duration_min,status)
  VALUES ((SELECT id FROM t_run),(SELECT id FROM t_c1),'final',40,90,'open') RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_slot AS
WITH ins AS (INSERT INTO assessment.assessment_slots (assessment_id,starts_at,ends_at,capacity,status)
  SELECT id,now()-interval '5 minutes',now()+interval '2 hours',30,'open' FROM t_assessment RETURNING id) SELECT id FROM ins;
INSERT INTO assessment.blueprints (assessment_id,rules) SELECT id,'{"count":4}'::jsonb FROM t_assessment;

SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SELECT assessment.put_question((SELECT id FROM t_c1),'mcq','Q1','A','["A","B","C","D"]'::jsonb);
SELECT assessment.put_question((SELECT id FROM t_c1),'mcq','Q2','B','["A","B","C","D"]'::jsonb);
SELECT assessment.put_question((SELECT id FROM t_c1),'mcq','Q3','C','["A","B","C","D"]'::jsonb);
SELECT assessment.put_question((SELECT id FROM t_c1),'short','Q4','D',NULL);

-- ============================================================
-- QUESTION BANK
-- ============================================================
SELECT ok((SELECT body_enc IS NOT NULL FROM assessment.questions WHERE body_enc IS NOT NULL LIMIT 1),
  'D56: question bodies are stored encrypted');
SELECT is((SELECT count(*)::int FROM assessment.questions
  WHERE extensions.pgp_sym_decrypt(body_enc, assessment.bank_key()) LIKE '%Q1%'),1,
  'D56: the Examination Officer key decrypts the bank');
SELECT ok((SELECT count(*)::int FROM assessment.questions
  WHERE encode(body_enc,'escape') LIKE '%Q1%')=0,
  'D56: plaintext is absent from the encrypted column');
SELECT ok((SELECT count(*)::int FROM assessment.bank_access_log)>0,
  'D56: question-bank access is logged');

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SET LOCAL ROLE authenticated;
SELECT is((SELECT count(*)::int FROM assessment.questions),0,'D56: an instructor cannot read the question bank');
RESET ROLE;
SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*)::int FROM assessment.questions)=4,'D56: the Examination Officer can read the question bank');
RESET ROLE;

-- ============================================================
-- EXAM START, RESUME, TIMER, CONSENT AND RANDOMISATION
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, false);
SELECT throws_ok(
  $$ SELECT assessment.exam_start((SELECT id FROM t_assessment),(SELECT id FROM t_slot),'s1') $$,
  '23514', NULL, 'D7: a session without step-up cannot start an exam');

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111113', false, true);
SELECT throws_ok(
  $$ SELECT assessment.exam_start((SELECT id FROM t_assessment),(SELECT id FROM t_slot),'s3') $$,
  '23514', NULL, 'D7: consent or an approved alternative is required when proctoring is on');

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
CREATE TEMP TABLE t_instance AS
SELECT assessment.exam_start((SELECT id FROM t_assessment),(SELECT id FROM t_slot),'s1') AS id;
SELECT ok((SELECT id FROM t_instance) IS NOT NULL, 'D7: a consented, stepped-up student starts the exam');
SELECT is((SELECT cardinality(question_ids) FROM assessment.exam_instances WHERE id=(SELECT id FROM t_instance)),4,
  'D7: the blueprint draws four questions');
SELECT ok((SELECT ends_at > now() FROM assessment.exam_instances WHERE id=(SELECT id FROM t_instance)),
  'D7: the server sets the authoritative end time');
SELECT is((SELECT count(*)::int FROM jsonb_object_keys((SELECT option_orders FROM assessment.exam_instances WHERE id=(SELECT id FROM t_instance)))),4,
  'D7: option order is recorded for every question');
SELECT is(assessment.exam_start((SELECT id FROM t_assessment),(SELECT id FROM t_slot),'s1'),
  (SELECT id FROM t_instance), 'D7: the same session resumes the same instance');

CREATE TEMP TABLE t_instance2 AS
SELECT assessment.exam_start((SELECT id FROM t_assessment),(SELECT id FROM t_slot),'s1b') AS id;
SELECT is((SELECT status FROM assessment.exam_instances WHERE id=(SELECT id FROM t_instance)),'ended',
  'D7: a second session ends the first one');
SELECT ok((SELECT count(*)::int FROM assessment.proctor_events WHERE instance_id=(SELECT id FROM t_instance) AND event_type='second_session')=1,
  'D7: the second-session event is logged');
SELECT is(assessment.exam_start((SELECT id FROM t_assessment),(SELECT id FROM t_slot),'s1b'),
  (SELECT id FROM t_instance2), 'D7: the second session resumes its own instance');

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
SELECT assessment.save_answer((SELECT id FROM t_instance2),
  (SELECT question_ids[1] FROM assessment.exam_instances WHERE id=(SELECT id FROM t_instance2)),'A');
SELECT ok((SELECT count(*)::int FROM assessment.exam_answers WHERE instance_id=(SELECT id FROM t_instance2))=1,
  'D7: an answer is saved inside the timer');
UPDATE assessment.exam_instances SET ends_at = now() - interval '1 minute' WHERE id=(SELECT id FROM t_instance2);
SELECT throws_ok(
  $$ SELECT assessment.save_answer((SELECT id FROM t_instance2),
       (SELECT question_ids[2] FROM assessment.exam_instances WHERE id=(SELECT id FROM t_instance2)),'B') $$,
  '23514', NULL, 'D7: an answer after the timer is refused');

-- Capacity and provisional monthly test.
CREATE TEMP TABLE t_a2 AS
WITH ins AS (INSERT INTO assessment.assessments (level_run_id,course_id,kind,weight,duration_min,status)
  VALUES ((SELECT id FROM t_run),(SELECT id FROM t_c1),'monthly_1',20,45,'open') RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_slot2 AS
WITH ins AS (INSERT INTO assessment.assessment_slots (assessment_id,starts_at,ends_at,capacity,status)
  SELECT id,now()-interval '5 minutes',now()+interval '1 hour',1,'open' FROM t_a2 RETURNING id) SELECT id FROM ins;
INSERT INTO assessment.blueprints (assessment_id,rules) SELECT id,'{"count":1}'::jsonb FROM t_a2;
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
SELECT assessment.exam_start((SELECT id FROM t_a2),(SELECT id FROM t_slot2),'cap1');
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111112', false, true);
SELECT throws_ok(
  $$ SELECT assessment.exam_start((SELECT id FROM t_a2),(SELECT id FROM t_slot2),'cap2') $$,
  '23514', NULL, 'D7: a full slot refuses another start');

CREATE TEMP TABLE t_a5 AS
WITH ins AS (INSERT INTO assessment.assessments (level_run_id,course_id,kind,weight,duration_min,status)
  VALUES ((SELECT id FROM t_run),(SELECT id FROM t_c2),'monthly_1',20,45,'open') RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_slot5 AS
WITH ins AS (INSERT INTO assessment.assessment_slots (assessment_id,starts_at,ends_at,capacity,status)
  SELECT id,now()-interval '5 minutes',now()+interval '1 hour',30,'open' FROM t_a5 RETURNING id) SELECT id FROM ins;
INSERT INTO assessment.blueprints (assessment_id,rules) SELECT id,'{"count":1}'::jsonb FROM t_a5;
INSERT INTO assessment.level_results (student_id,level_run_id,result,final_at)
VALUES ('11111111-1111-1111-1111-111111111113',(SELECT id FROM t_run),'provisional',now()+interval '10 days')
ON CONFLICT DO NOTHING;
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111113', false, true);
SELECT throws_ok(
  $$ SELECT assessment.exam_start((SELECT id FROM t_a5),(SELECT id FROM t_slot5),'s3b') $$,
  '23514', NULL, 'D7: a provisional monthly result blocks the next monthly test');

-- Accommodation extra time.
CREATE TEMP TABLE t_a3 AS
WITH ins AS (INSERT INTO assessment.assessments (level_run_id,course_id,kind,weight,duration_min,status)
  VALUES ((SELECT id FROM t_run),(SELECT id FROM t_c1),'monthly_2',20,60,'open') RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_slot3 AS
WITH ins AS (INSERT INTO assessment.assessment_slots (assessment_id,starts_at,ends_at,capacity,status)
  SELECT id,now()-interval '5 minutes',now()+interval '3 hours',30,'open' FROM t_a3 RETURNING id) SELECT id FROM ins;
INSERT INTO assessment.blueprints (assessment_id,rules) SELECT id,'{"count":1}'::jsonb FROM t_a3;
INSERT INTO assessment.accommodations (student_id,kind,value,approved_by,valid_from,valid_to)
VALUES
  ('11111111-1111-1111-1111-111111111113','extra_time','{"extra_minutes":30}','66666666-6666-6666-6666-666666666666',CURRENT_DATE,CURRENT_DATE+30),
  ('11111111-1111-1111-1111-111111111113','alt_to_face_check','{}','66666666-6666-6666-6666-666666666666',CURRENT_DATE,CURRENT_DATE+30);
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111113', false, true);
CREATE TEMP TABLE t_instance3 AS
SELECT assessment.exam_start((SELECT id FROM t_a3),(SELECT id FROM t_slot3),'acc') AS id;
SELECT ok((SELECT ends_at - started_at >= interval '90 minutes' FROM assessment.exam_instances WHERE id=(SELECT id FROM t_instance3)),
  'D7: approved extra time is added to the timer');

-- ============================================================
-- MARKING AND MODERATION
-- ============================================================
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT assessment.assign_marker((SELECT id FROM t_run),(SELECT id FROM t_c1),(SELECT id FROM t_section),'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa');
SELECT assessment.assign_moderator((SELECT id FROM t_run),(SELECT id FROM t_section),'99999999-9999-9999-9999-999999999999');

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT throws_ok(
  $$ SELECT assessment.submit_marks((SELECT id FROM t_run),(SELECT id FROM t_c1),(SELECT id FROM t_section),
       '[{"student_id":"11111111-1111-1111-1111-111111111111","component":"project","score":60}]'::jsonb) $$,
  '42501', NULL, 'D70: an unassigned user cannot submit marks');

INSERT INTO core.recusal_facts (user_id,case_ref,fact_type,source_table,source_id,acting_role)
VALUES ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','section:' || (SELECT id::text FROM t_section),'marked','assessment.marks',gen_random_uuid(),'Instructor');
SELECT pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', true, true);
SELECT throws_ok(
  $$ SELECT assessment.submit_marks((SELECT id FROM t_run),(SELECT id FROM t_c1),(SELECT id FROM t_section),
       '[{"student_id":"11111111-1111-1111-1111-111111111111","component":"project","score":60}]'::jsonb) $$,
  '23514', NULL, 'D22: a recused marker cannot submit marks');

DELETE FROM core.recusal_facts WHERE user_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
SELECT pg_temp.as_user('99999999-9999-9999-9999-999999999999', true, true);
SELECT throws_ok(
  $$ SELECT assessment.submit_marks((SELECT id FROM t_run),(SELECT id FROM t_c1),(SELECT id FROM t_section),
       '[{"student_id":"11111111-1111-1111-1111-111111111111","component":"project","score":60}]'::jsonb) $$,
  '42501', NULL, 'D22: the moderator cannot also mark the section');

SELECT pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', true, true);
SELECT is(assessment.submit_marks((SELECT id FROM t_run),(SELECT id FROM t_c1),(SELECT id FROM t_section), jsonb_build_array(
  jsonb_build_object('student_id','11111111-1111-1111-1111-111111111111','component','monthly_1','score',70),
  jsonb_build_object('student_id','11111111-1111-1111-1111-111111111111','component','monthly_2','score',80),
  jsonb_build_object('student_id','11111111-1111-1111-1111-111111111111','component','project','score',60),
  jsonb_build_object('student_id','11111111-1111-1111-1111-111111111111','component','final','score',75),
  jsonb_build_object('student_id','11111111-1111-1111-1111-111111111112','component','monthly_1','score',80),
  jsonb_build_object('student_id','11111111-1111-1111-1111-111111111112','component','monthly_2','score',80),
  jsonb_build_object('student_id','11111111-1111-1111-1111-111111111112','component','project','score',40),
  jsonb_build_object('student_id','11111111-1111-1111-1111-111111111112','component','final','score',80)
)), 8, 'D70: the assigned marker submits eight marks');

SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SELECT is(assessment.build_moderation_sample((SELECT id FROM t_run),(SELECT id FROM t_section)),2,
  'D70: the sample covers the fail and random project marks');
SELECT ok((SELECT count(*)::int FROM assessment.moderation_samples WHERE reason='fail')>=1,
  'D70: a failing project is always sampled');
SELECT ok((SELECT count(*)::int FROM assessment.moderation_samples WHERE reason='random')>=1,
  'D70: a random sample is added');

SELECT pg_temp.as_user('99999999-9999-9999-9999-999999999999', true, true);
SELECT lives_ok(
  $$ SELECT assessment.record_moderation(id, 70) FROM assessment.moderation_samples
     WHERE level_run_id=(SELECT id FROM t_run) AND reason='fail' $$,
  'D70: the moderator records a second opinion');
SELECT ok(assessment.moderation_tolerance_failed((SELECT id FROM t_run),(SELECT id FROM t_section)),
  'D70: a delta above tolerance marks the sample as failed');

SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT lives_ok(
  $$ SELECT assessment.force_full_remark((SELECT id FROM t_run),(SELECT id FROM t_section),
     '22222222-2222-2222-2222-222222222222') $$,
  'D70: a full re-mark is assigned to a different marker');
SELECT lives_ok($$ SELECT assessment.signoff_list((SELECT id FROM t_run)) $$,
  'D70: the Programme Lead signs off the mark list');
SELECT pg_temp.as_user('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', true, true);
SELECT throws_ok(
  $$ SELECT assessment.submit_marks((SELECT id FROM t_run),(SELECT id FROM t_c1),(SELECT id FROM t_section),
       '[{"student_id":"11111111-1111-1111-1111-111111111111","component":"project","score":61}]'::jsonb) $$,
  '23514', NULL, 'D70: marks are read-only after sign-off');

SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SELECT lives_ok(
  $$ SELECT assessment.correct_mark((SELECT id FROM assessment.marks WHERE student_id='11111111-1111-1111-1111-111111111111' AND component='project'), 65, 'addendum') $$,
  'D70: a correction is made through a recorded addendum');
SELECT is((SELECT count(*)::int FROM assessment.mark_addenda),1,
  'D70: the addendum records the old and new score');

-- ============================================================
-- RESULTS, REMARKS AND SUPPLEMENTARY
-- ============================================================
SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SELECT assessment.compile_results((SELECT id FROM t_run));
SELECT is((SELECT total::int FROM assessment.level_results WHERE student_id='11111111-1111-1111-1111-111111111111'),
  71, 'D2: the weighted total uses 20/20/40/40');
SELECT is((SELECT result FROM assessment.level_results WHERE student_id='11111111-1111-1111-1111-111111111112'),
  'failed', 'D2: a project below 50 fails even when the total is above 50');

SELECT pg_temp.as_user('77777777-7777-7777-7777-777777777777', true, true);
SELECT assessment.publish_results((SELECT id FROM t_run));
SELECT is((SELECT result FROM assessment.level_results WHERE student_id='11111111-1111-1111-1111-111111111111'),
  'passed', 'D2: publishing releases a passed result');
SELECT is((SELECT result FROM assessment.level_results WHERE student_id='11111111-1111-1111-1111-111111111112'),
  'failed', 'D2: publishing releases a failed result');

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
CREATE TEMP TABLE t_remark AS
SELECT assessment.request_remark((SELECT id FROM assessment.level_results WHERE student_id='11111111-1111-1111-1111-111111111111'),'second opinion') AS id;
SELECT ok((SELECT id FROM t_remark) IS NOT NULL, 'D73: a student can request a remark inside the window');
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT lives_ok(
  $$ SELECT assessment.submit_remark((SELECT id FROM t_remark),72) $$,
  'D73: a second marker decides the remark');

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111112', false, true);
CREATE TEMP TABLE t_supp AS
SELECT assessment.request_supplementary((SELECT id FROM assessment.level_results WHERE student_id='11111111-1111-1111-1111-111111111112')) AS id;
SELECT ok((SELECT id FROM t_supp) IS NOT NULL, 'D54: a failed project with 50+ tests and exam is eligible');
SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SELECT assessment.submit_supplementary((SELECT id FROM t_supp),60);
SELECT is((SELECT total::int FROM assessment.level_results WHERE student_id='11111111-1111-1111-1111-111111111112'),
  68, 'D54: the supplementary project is capped at 50 and the total is recomputed');
SELECT is((SELECT result FROM assessment.level_results WHERE student_id='11111111-1111-1111-1111-111111111112'),
  'passed', 'D54: the supplementary pass updates the level result');

SELECT pg_temp.as_user('77777777-7777-7777-7777-777777777777', true, true);
SELECT assessment.finalise_results((SELECT id FROM t_run));
SELECT is((SELECT count(*)::int FROM assessment.level_results WHERE level_run_id=(SELECT id FROM t_run) AND final_at IS NULL),0,
  'D2: every released result has a final result date');
SELECT ok((SELECT count(*)::int FROM platform.outbox WHERE event_type='academic.repeat_required')>0,
  'D2: the results-repeat event is queued');

-- ============================================================
-- EXTENUATING CIRCUMSTANCES, INCIDENTS AND CONDUCT
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
SELECT assessment.exam_submit((SELECT id FROM t_instance2));
CREATE TEMP TABLE t_claim AS
SELECT assessment.file_extenuating_claim((SELECT id FROM t_assessment),'illness') AS id;
SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SELECT assessment.decide_extenuating_claim((SELECT id FROM t_claim),'accepted',(SELECT id FROM t_slot));
SELECT ok((SELECT count(*)::int FROM assessment.exam_instances WHERE student_id='11111111-1111-1111-1111-111111111111' AND status='active')>=1,
  'CF1: an accepted extenuating claim creates a makeup slot');

INSERT INTO assessment.extenuating_claims (student_id,assessment_id,reason,decision)
VALUES
  ('11111111-1111-1111-1111-111111111111',(SELECT id FROM t_assessment),'second','accepted'),
  ('11111111-1111-1111-1111-111111111111',(SELECT id FROM t_assessment),'third','accepted');
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
CREATE TEMP TABLE t_claim2 AS
SELECT assessment.file_extenuating_claim((SELECT id FROM t_assessment),'fourth') AS id;
SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SELECT throws_ok(
  $$ SELECT assessment.decide_extenuating_claim((SELECT id FROM t_claim2),'accepted',(SELECT id FROM t_slot)) $$,
  '23514', NULL, 'CF1: a third accepted claim is refused');

SELECT pg_temp.as_user('66666666-6666-6666-6666-666666666666', true, true);
SELECT throws_ok(
  $$ SELECT assessment.declare_incident(now()-interval '10 minutes',now(),ARRAY[(SELECT id FROM t_slot)]::uuid[],
       'cccccccc-cccc-cccc-cccc-cccccccccccc','66666666-6666-6666-6666-666666666666','extension') $$,
  '23514', NULL, 'CF1: an incident shorter than fifteen minutes is not extended');
CREATE TEMP TABLE t_incident AS
SELECT assessment.declare_incident(now()-interval '20 minutes',now(),ARRAY[(SELECT id FROM t_slot)]::uuid[],
  'cccccccc-cccc-cccc-cccc-cccccccccccc','66666666-6666-6666-6666-666666666666','extension') AS id;
SELECT ok((SELECT count(*)::int FROM platform.outbox WHERE event_type='assessment.incident.declared')>0,
  'CF1: a qualifying incident is logged and announced');

CREATE TEMP TABLE t_case AS
SELECT assessment.open_conduct_case('11111111-1111-1111-1111-111111111112','plagiarism','evidence/e.pdf') AS id;
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111112', false, true);
SELECT throws_ok(
  $$ SELECT assessment.request_supplementary((SELECT id FROM assessment.level_results WHERE student_id='11111111-1111-1111-1111-111111111112')) $$,
  '23514', NULL, 'D79: an open conduct case blocks supplementary assessment');
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT lives_ok($$ SELECT assessment.record_pl_opinion((SELECT id FROM t_case),'Academic opinion') $$,
  'D79: the Programme Lead records an academic opinion');
SELECT throws_ok(
  $$ SELECT assessment.decide_conduct_case((SELECT id FROM t_case),'expulsion',NULL::uuid) $$,
  '42501', NULL, 'D79: only the Academic Director can expel');
SELECT pg_temp.as_user('55555555-5555-5555-5555-555555555555', true, true);
SELECT lives_ok($$ SELECT assessment.decide_conduct_case((SELECT id FROM t_case),'warning','55555555-5555-5555-5555-555555555555'::uuid) $$,
  'D79: the Academic Director decides the conduct case');

-- ============================================================
-- INTEGRITY, MILESTONES AND LOAD TEST
-- ============================================================
CREATE TEMP TABLE t_project AS
WITH ins AS (INSERT INTO assessment.projects (level_run_id,section_id,brief_ref,status)
  SELECT id,(SELECT id FROM t_section),'briefs/e.pdf','open' FROM t_run RETURNING id) SELECT id FROM ins;
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
SELECT throws_ok(
  $$ SELECT assessment.submit_milestone((SELECT id FROM t_project),'submission','files/e.pdf',NULL) $$,
  '23514', NULL, 'CF5: a project submission needs an AI-use declaration');
SELECT lives_ok(
  $$ SELECT assessment.submit_milestone((SELECT id FROM t_project),'submission','files/e.pdf','{"tool":"none","purpose":"none","how_checked":"none"}'::jsonb) $$,
  'CF5: a declared project submission is accepted');
UPDATE assessment.projects SET deadline_at = now() - interval '1 day' WHERE id=(SELECT id FROM t_project);
SELECT throws_ok(
  $$ SELECT assessment.submit_milestone((SELECT id FROM t_project),'submission','files/e2.pdf','{"tool":"none","purpose":"none","how_checked":"none"}'::jsonb) $$,
  '23514', NULL, 'CF5: a late milestone is refused');
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT lives_ok(
  $$ SELECT assessment.approve_milestone_extension('11111111-1111-1111-1111-111111111111',(SELECT id FROM t_project),'submission',now()+interval '2 days','illness') $$,
  'CF5: an approved extension is recorded');
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
SELECT lives_ok(
  $$ SELECT assessment.submit_milestone((SELECT id FROM t_project),'submission','files/e3.pdf','{"tool":"none","purpose":"none","how_checked":"none"}'::jsonb) $$,
  'CF5: a late submission with an approved extension is accepted');

INSERT INTO assessment.similarity_reports (submission_id,provider,score,matches)
SELECT id,'turnitin',90,'[]'::jsonb FROM assessment.milestone_submissions
WHERE student_id='11111111-1111-1111-1111-111111111111' LIMIT 1;
SELECT is((SELECT count(*)::int FROM assessment.conduct_cases WHERE subject_id='11111111-1111-1111-1111-111111111111'),0,
  'D62: a similarity score never opens a case automatically');
INSERT INTO assessment.ai_detection_scores (submission_id,provider,score)
SELECT id,'detector',0.99 FROM assessment.milestone_submissions
WHERE student_id='11111111-1111-1111-1111-111111111111' LIMIT 1;
SELECT is((SELECT count(*)::int FROM assessment.conduct_cases WHERE subject_id='11111111-1111-1111-1111-111111111111'),0,
  'D62: an AI-detector score never opens a case automatically');

SELECT is((SELECT simulated_sessions FROM platform.load_tests ORDER BY tested_at DESC LIMIT 1),1485,
  'D7: the load test records 990 users at 1.5 times concurrency');

SELECT * FROM finish();
ROLLBACK;
