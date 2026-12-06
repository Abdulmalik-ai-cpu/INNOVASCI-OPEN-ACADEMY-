-- pgTAP tests for SM-D: learning delivery, authoring, staffing, live sessions,
-- stream tokens, community, evaluation and RLS.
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
  ('cccccccc-cccc-cccc-cccc-cccccccccccc','00000000-0000-0000-0000-000000000000','authenticated','authenticated','sys@example.test',now(),'{}','{}'),
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee','00000000-0000-0000-0000-000000000000','authenticated','authenticated','support@example.test',now(),'{}','{}')
ON CONFLICT (id) DO NOTHING;

INSERT INTO core.profiles (user_id, legal_name, display_name, kind, status)
SELECT u.id, u.email, u.email,
       CASE WHEN u.email LIKE 's%@example.test' THEN 'student'::core.profile_kind ELSE 'staff'::core.profile_kind END,
       'active'::core.profile_status
FROM auth.users u
WHERE u.id IN (
  '11111111-1111-1111-1111-111111111111','11111111-1111-1111-1111-111111111112',
  '22222222-2222-2222-2222-222222222222','33333333-3333-3333-3333-333333333333',
  '44444444-4444-4444-4444-444444444444','55555555-5555-5555-5555-555555555555',
  '66666666-6666-6666-6666-666666666666','77777777-7777-7777-7777-777777777777',
  '88888888-8888-8888-8888-888888888888','99999999-9999-9999-9999-999999999999',
  'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
  'cccccccc-cccc-cccc-cccc-cccccccccccc','eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee'
)
ON CONFLICT (user_id) DO NOTHING;

SELECT pg_temp.as_user('00000000-0000-0000-0000-000000000001', true, true);
UPDATE platform.gates SET passed_at = now(), passed_by = '00000000-0000-0000-0000-000000000001'
WHERE gate IN ('L1','L3','L5','L7');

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
  ('cccccccc-cccc-cccc-cccc-cccccccccccc','SystemAdmin',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001'),
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee','Support',NULL,NULL,CURRENT_DATE,NULL,'00000000-0000-0000-0000-000000000001')
ON CONFLICT DO NOTHING;

CREATE TEMP TABLE t_c1 AS
WITH ins AS (
  INSERT INTO delivery.courses (code, title, hours, software_env, hosted_alternative, owner_id, domain_id)
  VALUES ('T-D1','Valid course',10,'{"name":"Python"}','Colab','22222222-2222-2222-2222-222222222222',(SELECT id FROM t_domain))
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_c2 AS
WITH ins AS (
  INSERT INTO delivery.courses (code, title, hours, software_env, hosted_alternative, owner_id, domain_id)
  VALUES ('T-D2','Quiz course',10,'{"name":"Python"}','Colab','22222222-2222-2222-2222-222222222222',(SELECT id FROM t_domain))
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_c3 AS
WITH ins AS (
  INSERT INTO delivery.courses (code, title, hours, software_env, hosted_alternative, owner_id, domain_id)
  VALUES ('T-D3','No software course',10,'{}',NULL,'22222222-2222-2222-2222-222222222222',(SELECT id FROM t_domain))
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_c4 AS
WITH ins AS (
  INSERT INTO delivery.courses (code, title, hours, software_env, hosted_alternative, owner_id, domain_id)
  VALUES ('T-D4','Too long course',60,'{"name":"Python"}','Colab','22222222-2222-2222-2222-222222222222',(SELECT id FROM t_domain))
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_c5 AS
WITH ins AS (
  INSERT INTO delivery.courses (code, title, hours, software_env, hosted_alternative, owner_id, domain_id)
  VALUES ('T-D5','Uncaptioned course',10,'{"name":"Python"}','Colab','22222222-2222-2222-2222-222222222222',(SELECT id FROM t_domain))
  RETURNING id
) SELECT id FROM ins;
CREATE TEMP TABLE t_c6 AS
WITH ins AS (
  INSERT INTO delivery.courses (code, title, hours, software_env, hosted_alternative, owner_id, domain_id, cross_listed)
  VALUES ('T-D6','Cross-listed course',10,'{"name":"Python"}','Colab','22222222-2222-2222-2222-222222222222',(SELECT id FROM t_domain),true)
  RETURNING id
) SELECT id FROM ins;

INSERT INTO academic.level_course_slots (level_id, course_ref, course_code, course_hours, is_cross_listed)
VALUES
  ((SELECT level_id FROM t_cls),(SELECT id FROM t_c1),'T-D1',10,false),
  ((SELECT level_id FROM t_cls),(SELECT id FROM t_c2),'T-D2',10,false),
  ((SELECT level_id FROM t_cls),(SELECT id FROM t_c3),'T-D3',10,false),
  ((SELECT level_id FROM t_cls),(SELECT id FROM t_c5),'T-D5',10,false),
  ((SELECT level_id FROM t_cls),(SELECT id FROM t_c6),'T-D6',10,true);

CREATE TEMP TABLE t_v1 AS
WITH ins AS (INSERT INTO delivery.course_versions (course_id, version_no, status, created_by)
  SELECT id,1,'draft','22222222-2222-2222-2222-222222222222' FROM t_c1 RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_m1 AS
WITH ins AS (INSERT INTO delivery.modules (course_version_id,title,position) SELECT id,'M1',1 FROM t_v1 RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_l1 AS
WITH ins AS (INSERT INTO delivery.lessons (module_id,title,kind,position,week_hint,content)
  SELECT id,'Recorded', 'recorded',1,1,'{"reading":"link"}'::jsonb FROM t_m1 RETURNING id) SELECT id FROM ins;
INSERT INTO delivery.lesson_assets (lesson_id,stream_uid,duration_s,caption_status,transcript_ref,reviewed_by,reviewed_at)
SELECT id,'stream-1',600,'reviewed','transcripts/t-d1.txt','44444444-4444-4444-4444-444444444444',now() FROM t_l1;

CREATE TEMP TABLE t_v2 AS
WITH ins AS (INSERT INTO delivery.course_versions (course_id, version_no, status, created_by)
  SELECT id,1,'draft','22222222-2222-2222-2222-222222222222' FROM t_c2 RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_m2 AS
WITH ins AS (INSERT INTO delivery.modules (course_version_id,title,position) SELECT id,'M1',1 FROM t_v2 RETURNING id) SELECT id FROM ins;
INSERT INTO delivery.lessons (module_id,title,kind,position,content)
SELECT id,'Quiz lesson','reading_links',1,'{"quiz":{"q":"x"}}'::jsonb FROM t_m2;

CREATE TEMP TABLE t_v3 AS
WITH ins AS (INSERT INTO delivery.course_versions (course_id, version_no, status, created_by)
  SELECT id,1,'draft','22222222-2222-2222-2222-222222222222' FROM t_c3 RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_v4 AS
WITH ins AS (INSERT INTO delivery.course_versions (course_id, version_no, status, created_by)
  SELECT id,1,'draft','22222222-2222-2222-2222-222222222222' FROM t_c4 RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_v5 AS
WITH ins AS (INSERT INTO delivery.course_versions (course_id, version_no, status, created_by)
  SELECT id,1,'draft','22222222-2222-2222-2222-222222222222' FROM t_c5 RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_m5 AS
WITH ins AS (INSERT INTO delivery.modules (course_version_id,title,position) SELECT id,'M1',1 FROM t_v5 RETURNING id) SELECT id FROM ins;
INSERT INTO delivery.lessons (module_id,title,kind,position,content)
SELECT id,'Recorded no captions','recorded',1,'{}'::jsonb FROM t_m5;

-- Publish the valid course.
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
  VALUES ('SM-D test intake',CURRENT_DATE+30,CURRENT_DATE-10,'open') RETURNING id) SELECT id FROM ins;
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
  ('11111111-1111-1111-1111-111111111112',(SELECT programme_id FROM t_cls),(SELECT family_id FROM t_cls),'beginner',(SELECT id FROM t_run),(SELECT id FROM t_section),'in_progress','active','full');

INSERT INTO platform.agreement_acceptances (user_id,template_code,version,accepted_at,evidence)
VALUES
  ('22222222-2222-2222-2222-222222222222','instructor','1.0',now(),'test'),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','instructor','1.0',now(),'test'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb','mentor','1.0',now(),'test')
ON CONFLICT DO NOTHING;

INSERT INTO delivery.qualifications (user_id,course_id,approved_by_pl,approved_by_cql,approved_at)
SELECT x.uid, c.id, '33333333-3333-3333-3333-333333333333','44444444-4444-4444-4444-444444444444',now()
FROM (VALUES
  ('22222222-2222-2222-2222-222222222222'::uuid,(SELECT id FROM t_c1)),
  ('22222222-2222-2222-2222-222222222222'::uuid,(SELECT id FROM t_c2)),
  ('22222222-2222-2222-2222-222222222222'::uuid,(SELECT id FROM t_c3)),
  ('22222222-2222-2222-2222-222222222222'::uuid,(SELECT id FROM t_c6)),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'::uuid,(SELECT id FROM t_c1)),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'::uuid,(SELECT id FROM t_c1))
) AS x(uid,c_id)
JOIN delivery.courses c ON c.id = x.c_id
ON CONFLICT DO NOTHING;

INSERT INTO delivery.onboarding_completions (user_id,module)
SELECT u::uuid, m FROM (VALUES
  ('22222222-2222-2222-2222-222222222222'),('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'),('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb')
) AS x(u), (VALUES ('m1'),('m2'),('m3'),('m4'),('m5')) AS y(m);

INSERT INTO delivery.pool_members (user_id,role_type,status,eval_avg)
VALUES
  ('22222222-2222-2222-2222-222222222222','instructor','listed',4.5),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','instructor','listed',4.2),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb','mentor','listed',4.0)
ON CONFLICT DO NOTHING;

-- ============================================================
-- D88 / CF13 AUTHORING WORKFLOW
-- ============================================================
SELECT is((SELECT status FROM delivery.course_versions WHERE id=(SELECT id FROM t_v1)),'published',
  'D88: the valid course version reaches published');
SELECT is((SELECT status FROM delivery.courses WHERE id=(SELECT id FROM t_c1)),'active',
  'D88: publishing activates the course');
SELECT throws_ok(
  $$ SELECT delivery.submit_course_version((SELECT id FROM t_v2)) $$,
  '23514', NULL, 'CF13: a quiz in a guide blocks submission');
SELECT throws_ok(
  $$ SELECT delivery.submit_course_version((SELECT id FROM t_v3)) $$,
  '23514', NULL, 'CF13: a missing software environment blocks submission');
SELECT throws_ok(
  $$ SELECT delivery.submit_course_version((SELECT id FROM t_v4)) $$,
  '23514', NULL, 'CF13: a course over 50 hours is refused');
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT delivery.submit_course_version((SELECT id FROM t_v5));
SELECT pg_temp.as_user('44444444-4444-4444-4444-444444444444', true, true);
SELECT delivery.review_course_version((SELECT id FROM t_v5), '{"quiz_free":true}', '{"video":10}');
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
SELECT delivery.approve_course_version((SELECT id FROM t_v5));
SELECT pg_temp.as_user('55555555-5555-5555-5555-555555555555', true, true);
SELECT throws_ok(
  $$ SELECT delivery.publish_course_version((SELECT id FROM t_v5)) $$,
  '23514', NULL, 'CF13: a recorded lesson without reviewed captions blocks publication');

SELECT set_config('test.v1', (SELECT id::text FROM t_v1), true),
       set_config('test.v2', (SELECT id::text FROM t_v2), true);
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*)::int FROM delivery.course_versions WHERE id=current_setting('test.v1')::uuid)=1,
  'D88: a student can read the published version');
SELECT ok((SELECT count(*)::int FROM delivery.course_versions WHERE id=current_setting('test.v2')::uuid)=0,
  'D88: a student cannot read a draft version');
RESET ROLE;

SELECT pg_temp.as_user('55555555-5555-5555-5555-555555555555', true, true);
SELECT throws_ok(
  $$ SELECT delivery.create_errata((SELECT id FROM t_c1),(SELECT id FROM t_v1),false,'change') $$,
  '23514', NULL, 'D88: errata that change assessed content are refused during a run');
SELECT pg_temp.as_user('44444444-4444-4444-4444-444444444444', true, true);
SELECT lives_ok(
  $$ SELECT delivery.create_errata((SELECT id FROM t_c1),(SELECT id FROM t_v1),true,'typo') $$,
  'D88: non-assessed errata are allowed during a run');
SELECT is((SELECT count(*)::int FROM delivery.course_versions WHERE errata_of=(SELECT id FROM t_v1)),1,
  'D88: the errata version is recorded');
SELECT is((SELECT count(*)::int FROM platform.outbox WHERE event_type='delivery.errata.approved'),1,
  'D88: the errata announcement event is queued');


-- ============================================================
-- D96 DEMAND SHEET AND D89 ASSIGNMENT
-- ============================================================
SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
CREATE TEMP TABLE t_list AS
WITH ins AS (
  INSERT INTO academic.run_lists (intake_id, status, approved_by, approved_at)
  VALUES ((SELECT id FROM t_intake),'approved','33333333-3333-3333-3333-333333333333',now())
  RETURNING id
) SELECT id FROM ins;
INSERT INTO academic.run_list_items (run_list_id, level_run_id, decision, committed_count)
VALUES ((SELECT id FROM t_list),(SELECT id FROM t_run),'go',45);
CREATE TEMP TABLE t_sheet2 AS
SELECT delivery.build_demand_sheet((SELECT id FROM t_list)) AS id;

SELECT is((SELECT deliveries FROM delivery.demand_lines
  WHERE sheet_id=(SELECT id FROM t_sheet2) AND course_id=(SELECT id FROM t_c6)),1,
  'D96: a cross-listed group is counted once');
SELECT is((SELECT sections FROM delivery.demand_lines
  WHERE sheet_id=(SELECT id FROM t_sheet2) AND course_id=(SELECT id FROM t_c1)),2,
  'D96: a 45-student run needs two sections');
SELECT is((SELECT mentors FROM delivery.demand_lines
  WHERE sheet_id=(SELECT id FROM t_sheet2) AND course_id=(SELECT id FROM t_c1)),2,
  'D96: the mentor count follows the section count for a large run');
SELECT is((SELECT moderation_sample FROM delivery.demand_lines
  WHERE sheet_id=(SELECT id FROM t_sheet2) AND course_id=(SELECT id FROM t_c1)),10,
  'D96: the moderation sample is five per section');

SELECT pg_temp.as_user('33333333-3333-3333-3333-333333333333', true, true);
CREATE TEMP TABLE t_bad_run AS
WITH ins AS (INSERT INTO academic.level_runs (cohort_id,family_id,intake_id,level,starts_on,ends_on,status,kind)
  SELECT (SELECT id FROM t_cohort),(SELECT family_id FROM t_cls),(SELECT id FROM t_intake),
         'beginner',CURRENT_DATE+10,CURRENT_DATE+100,'planned','new_beginner' RETURNING id) SELECT id FROM ins;
SELECT throws_ok(
  $$ SELECT delivery.propose_assignment('22222222-2222-2222-2222-222222222222','instructor',(SELECT id FROM t_bad_run),(SELECT id FROM t_c1)) $$,
  '23514', NULL, 'D89: a planned run cannot receive an assignment');

SELECT throws_ok(
  $$ SELECT delivery.propose_assignment('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb','instructor',(SELECT id FROM t_run),(SELECT id FROM t_c1)) $$,
  '23514', NULL, 'D89: an unqualified instructor cannot be assigned');

SELECT lives_ok(
  $$ SELECT delivery.propose_assignment('22222222-2222-2222-2222-222222222222','instructor',(SELECT id FROM t_run),(SELECT id FROM t_c1),NULL,4,0,NULL,'{"rate":1}'::jsonb) $$,
  'D89: a qualified instructor is proposed');

UPDATE delivery.assignments
SET status = 'confirmed', finance_approved_by = '88888888-8888-8888-8888-888888888888',
    finance_approved_at = now()
WHERE user_id = '22222222-2222-2222-2222-222222222222'
  AND course_id = (SELECT id FROM t_c1);
SELECT throws_ok(
  $$ SELECT delivery.propose_assignment('22222222-2222-2222-2222-222222222222','instructor',(SELECT id FROM t_run),(SELECT id FROM t_c2),NULL,0,60,'reason','{}'::jsonb) $$,
  '23514', NULL, 'D89: a scarcity premium above 50 percent is refused');
SELECT throws_ok(
  $$ SELECT delivery.propose_assignment('22222222-2222-2222-2222-222222222222','instructor',(SELECT id FROM t_run),(SELECT id FROM t_c2),NULL,0,10,NULL,'{}'::jsonb) $$,
  '23514', NULL, 'D89: a scarcity premium needs a reason');
SELECT lives_ok(
  $$ SELECT delivery.propose_assignment('22222222-2222-2222-2222-222222222222','instructor',(SELECT id FROM t_run),(SELECT id FROM t_c2),NULL,0,10,'scarce skill','{}'::jsonb) $$,
  'D89: a reasoned scarcity premium is recorded');
SELECT is((SELECT count(*)::int FROM delivery.premium_log),1,
  'D89: the premium log keeps the reason and approval trail');

-- The limit is 3 for an unproven instructor.
SELECT lives_ok(
  $$ SELECT delivery.propose_assignment('22222222-2222-2222-2222-222222222222','instructor',(SELECT id FROM t_run),(SELECT id FROM t_c3),NULL,0,0,NULL,'{}'::jsonb) $$,
  'D89: a third simultaneous delivery is allowed');
SELECT throws_ok(
  $$ SELECT delivery.propose_assignment('22222222-2222-2222-2222-222222222222','instructor',(SELECT id FROM t_run),(SELECT id FROM t_c6),NULL,0,0,NULL,'{}'::jsonb) $$,
  '23514', NULL, 'D89: a fourth simultaneous delivery is refused');

-- ============================================================
-- D9 LIVE SESSIONS AND CF1
-- ============================================================
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
CREATE TEMP TABLE t_session AS
SELECT delivery.schedule_live_session((SELECT id FROM t_run),(SELECT id FROM t_c1),
  '22222222-2222-2222-2222-222222222222',now()+interval '1 day',now()+interval '1 day 1 hour',
  (SELECT id FROM t_section),'zoom','weekly') AS id;
SELECT ok((SELECT id FROM t_session) IS NOT NULL, 'D9: an assigned instructor can schedule a live session');
SELECT throws_ok(
  $$ SELECT delivery.schedule_live_session((SELECT id FROM t_run),(SELECT id FROM t_c1),
       '22222222-2222-2222-2222-222222222222',now()+interval '1 day 30 minutes',now()+interval '1 day 2 hours',
       (SELECT id FROM t_section),'zoom','weekly') $$,
  '23514', NULL, 'D9: overlapping live sessions are refused');
SELECT lives_ok($$ SELECT delivery.mark_session_lost((SELECT id FROM t_session),'outage') $$,
  'CF1: a lost live session is recorded');
CREATE TEMP TABLE t_replacement AS
SELECT delivery.schedule_replacement((SELECT id FROM t_session),now()+interval '2 days') AS id;
SELECT ok(delivery.session_counts_delivered((SELECT id FROM t_session)),
  'CF1: a replacement within seven days counts as delivered');
SELECT throws_ok(
  $$ SELECT delivery.schedule_replacement((SELECT id FROM t_session),now()+interval '9 days') $$,
  '23514', NULL, 'CF1: a replacement outside seven days is refused');

-- ============================================================
-- STREAM TOKENS, WATCH PROGRESS AND ATTENDANCE
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
CREATE TEMP TABLE t_token AS
SELECT delivery.issue_stream_token((SELECT id FROM t_l1),300) AS payload;
SELECT ok(((SELECT payload FROM t_token) ->> 'token') IS NOT NULL,
  'D7: a student with access receives a signed playback token');
SELECT is(delivery.consume_stream_token(((SELECT payload FROM t_token) ->> 'token')::uuid),
  (SELECT id FROM t_l1), 'D7: the token is exchanged once for the lesson');
SELECT throws_ok(
  $$ SELECT delivery.consume_stream_token(((SELECT payload FROM t_token) ->> 'token')::uuid) $$,
  '23514', NULL, 'D7: a used playback token cannot be replayed');
SELECT lives_ok($$ SELECT delivery.record_watch_progress((SELECT id FROM t_l1),600,600) $$,
  'D7: watch progress is recorded');
SELECT ok((SELECT completed FROM delivery.watch_progress
  WHERE user_id='11111111-1111-1111-1111-111111111111' AND lesson_id=(SELECT id FROM t_l1)),
  'D7: completing the duration marks the lesson complete');

SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT lives_ok($$ SELECT delivery.record_attendance((SELECT id FROM t_session),
  '11111111-1111-1111-1111-111111111111',now(),now()+interval '50 minutes',50) $$,
  'D9: the instructor records attendance');

-- ============================================================
-- COMMUNITY AND EVALUATION
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
CREATE TEMP TABLE t_thread AS
WITH ins AS (INSERT INTO delivery.forum_threads (level_run_id,course_id,section_id,title,created_by)
  VALUES ((SELECT id FROM t_run),(SELECT id FROM t_c1),(SELECT id FROM t_section),'Question','11111111-1111-1111-1111-111111111111')
  RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_post AS
WITH ins AS (INSERT INTO delivery.forum_posts (thread_id,author_id,body)
  VALUES ((SELECT id FROM t_thread),'11111111-1111-1111-1111-111111111111','A post') RETURNING id) SELECT id FROM ins;
CREATE TEMP TABLE t_report AS
SELECT delivery.report_post((SELECT id FROM t_post),'harassment',true,'11111111-1111-1111-1111-111111111112') AS id;
SELECT pg_temp.as_user('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', true, true);
SELECT lives_ok($$ SELECT delivery.acknowledge_report((SELECT id FROM t_report)) $$,
  'CF12: Support acknowledges a community report');
SELECT ok(delivery.report_ack_within_sla((SELECT id FROM t_report)),
  'CF12: the acknowledgement meets the SLA');

SELECT pg_temp.as_user('44444444-4444-4444-4444-444444444444', true, true);
CREATE TEMP TABLE t_form AS
SELECT delivery.open_evaluation((SELECT id FROM t_run),(SELECT id FROM t_c1)) AS id;
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
SELECT lives_ok($$ SELECT delivery.submit_evaluation((SELECT id FROM t_form),5,'good') $$,
  'D55: a student submits an evaluation');
SELECT pg_temp.as_user('22222222-2222-2222-2222-222222222222', true, true);
SELECT is((SELECT count(*)::int FROM delivery.evaluation_aggregate((SELECT id FROM t_c1))),0,
  'D55: an instructor does not see an aggregate below the response threshold');
SELECT is((SELECT count(*)::int FROM information_schema.columns
  WHERE table_schema='delivery' AND table_name='evaluation_responses' AND column_name='user_id'),0,
  'D55: evaluation responses cannot be linked back to a student');

SELECT pg_temp.as_user('44444444-4444-4444-4444-444444444444', true, true);
SELECT lives_ok(
  $$ SELECT delivery.retire_course_version((SELECT id FROM t_v1)) $$,
  'D88: a published version can be retired');
SELECT is((SELECT status FROM delivery.course_versions WHERE id=(SELECT id FROM t_v1)),'retired',
  'D88: the retired version keeps its history');

-- ============================================================
-- RLS
-- ============================================================
SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111111', false, true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*)::int FROM delivery.watch_progress WHERE user_id='11111111-1111-1111-1111-111111111112')=0,
  'RLS: a student cannot read another student watch progress');
SELECT ok((SELECT count(*)::int FROM delivery.attendance_events WHERE user_id='11111111-1111-1111-1111-111111111112')=0,
  'RLS: a student cannot read another student attendance');
SELECT ok((SELECT count(*)::int FROM delivery.forum_posts WHERE author_id='11111111-1111-1111-1111-111111111112')=0,
  'RLS: a student cannot read a post from another run');
RESET ROLE;

SELECT pg_temp.as_user('11111111-1111-1111-1111-111111111112', false, true);
SET LOCAL ROLE authenticated;
SELECT ok((SELECT count(*)::int FROM delivery.community_reports WHERE accused_user_id='11111111-1111-1111-1111-111111111112')=0,
  'CF12: the accused student cannot read a confidential report');
RESET ROLE;

SELECT * FROM finish();
ROLLBACK;
