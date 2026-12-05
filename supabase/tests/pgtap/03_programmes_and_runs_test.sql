-- pgTAP tests for SM-B: programmes, runs, capacity, consolidation, run list,
-- progression and engagement.
-- Run after migrations and the catalogue seed.
BEGIN;

SELECT plan(31);

-- ============================================================
-- FIXTURES
-- ============================================================
CREATE TEMP TABLE b_cls01 AS
SELECT f.id AS family_id, p.id AS programme_id,
       (SELECT id FROM org.levels WHERE programme_id = p.id AND level = 'beginner') AS beginner_id,
       (SELECT id FROM org.levels WHERE programme_id = p.id AND level = 'intermediate') AS intermediate_id,
       (SELECT id FROM org.levels WHERE programme_id = p.id AND level = 'advanced') AS advanced_id
FROM org.programme_families f
JOIN org.programmes p ON p.family_id = f.id
WHERE f.code = 'CLS-01';

CREATE TEMP TABLE b_cls02 AS
SELECT f.id AS family_id, p.id AS programme_id,
       (SELECT id FROM org.levels WHERE programme_id = p.id AND level = 'beginner') AS beginner_id
FROM org.programme_families f
JOIN org.programmes p ON p.family_id = f.id
WHERE f.code = 'CLS-02';

CREATE TEMP TABLE b_cls03 AS
SELECT f.id AS family_id, p.id AS programme_id,
       (SELECT id FROM org.levels WHERE programme_id = p.id AND level = 'beginner') AS beginner_id
FROM org.programme_families f
JOIN org.programmes p ON p.family_id = f.id
WHERE f.code = 'CLS-03';

CREATE TEMP TABLE b_weeks AS
SELECT weeks FROM academic.calendar_templates WHERE code = 'standard-13-week';

CREATE TEMP TABLE b_test_intake AS
WITH ins AS (
  INSERT INTO academic.intakes (label, starts_on, applications_open_on, status)
  VALUES ('Test Intake 2099', DATE '2099-01-05', DATE '2098-09-01', 'open')
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE b_cons_intake AS
WITH ins AS (
  INSERT INTO academic.intakes (label, starts_on, applications_open_on, status)
  VALUES ('Test Consolidation 2099', DATE '2099-02-02', DATE '2098-10-01', 'open')
  RETURNING id
)
SELECT id FROM ins;

CREATE TEMP TABLE b_act_intake AS
WITH ins AS (
  INSERT INTO academic.intakes (label, starts_on, applications_open_on, status)
  VALUES ('Test Activation 2099', DATE '2099-03-02', DATE '2098-11-01', 'open')
  RETURNING id
)
SELECT id FROM ins;

-- A run used for seats and engagement.
CREATE TEMP TABLE b_run AS
WITH c AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  SELECT (SELECT programme_id FROM b_cls01), (SELECT id FROM b_test_intake), 'active'
  RETURNING id
), r AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, kind)
  SELECT c.id, (SELECT family_id FROM b_cls01), (SELECT id FROM b_test_intake),
         'beginner', DATE '2099-01-05', 'new_beginner'
  FROM c
  RETURNING id, family_id, intake_id
)
SELECT * FROM r;

-- Runs for the consolidation round.
CREATE TEMP TABLE b_cons_runs AS
WITH c1 AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  SELECT (SELECT programme_id FROM b_cls01), (SELECT id FROM b_cons_intake), 'active'
  RETURNING id
), r1 AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, kind)
  SELECT c1.id, (SELECT family_id FROM b_cls01), (SELECT id FROM b_cons_intake),
         'beginner', DATE '2099-02-02', 'new_beginner'
  FROM c1
  RETURNING id, family_id
), c3 AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  SELECT (SELECT programme_id FROM b_cls03), (SELECT id FROM b_cons_intake), 'active'
  RETURNING id
), r3 AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, kind)
  SELECT c3.id, (SELECT family_id FROM b_cls03), (SELECT id FROM b_cons_intake),
         'beginner', DATE '2099-02-02', 'new_beginner'
  FROM c3
  RETURNING id, family_id
)
SELECT * FROM r1 UNION ALL SELECT * FROM r3;

-- A run used for the activation test.
CREATE TEMP TABLE b_act_run AS
WITH c AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  SELECT (SELECT programme_id FROM b_cls02), (SELECT id FROM b_act_intake), 'active'
  RETURNING id
), r AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, kind)
  SELECT c.id, (SELECT family_id FROM b_cls02), (SELECT id FROM b_act_intake),
         'beginner', DATE '2099-03-02', 'new_beginner'
  FROM c
  RETURNING id, family_id, intake_id
)
SELECT * FROM r;

-- ============================================================
-- 1-5. CATALOGUE AND COUNT VALIDATOR
-- ============================================================
SELECT is((SELECT count(*) FROM org.programme_families), 33::bigint, 'the seed has 33 programme families');
SELECT is((SELECT count(*) FROM org.levels), 99::bigint, 'the seed has 99 levels');
SELECT is((SELECT count(*) FROM org.domains), 3::bigint, 'the seed has 3 domains');
SELECT lives_ok('SELECT academic.validate_catalogue()', 'the catalogue count validator accepts 3/33/99');

SELECT throws_ok($$
  INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
  SELECT gen_random_uuid(), 'ProgrammeFamily', 'CLS-99', 'Extra family', 'Domain', u.id, 'active'
  FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS';
  INSERT INTO org.programme_families (id, code, name, domain_id, status)
  SELECT u.id, 'CLS-99', 'Extra family', d.id, 'active'
  FROM org.units u JOIN org.domains d ON d.code = 'CLS'
  WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-99';
  SELECT academic.validate_catalogue();
$$, '23514', NULL, 'a 34th family fails the catalogue count validator');

-- ============================================================
-- 6-8. CONTENT-HOURS VALIDATOR
-- ============================================================
SELECT throws_ok(
  format(
    'SELECT academic.publish_level(%L, (SELECT weeks FROM b_weeks), %L::jsonb)',
    (SELECT intermediate_id FROM b_cls01),
    '{"course":66,"project":25,"assessment":21.5,"reserve":7}'
  ),
  '23514', NULL, 'a level with fewer than two courses cannot be published'
);

INSERT INTO academic.level_course_slots (level_id, course_ref, course_hours)
SELECT intermediate_id, gen_random_uuid(), 33 FROM b_cls01
UNION ALL
SELECT intermediate_id, gen_random_uuid(), 33 FROM b_cls01;

SELECT throws_ok(
  format(
    'SELECT academic.publish_level(%L, %L::jsonb, %L::jsonb)',
    (SELECT intermediate_id FROM b_cls01),
    (SELECT jsonb_set(weeks, '{0,total_h}', '11') FROM b_weeks),
    '{"course":66,"project":25,"assessment":21.5,"reserve":7}'
  ),
  '23514', NULL, 'a week above the weekly cap cannot be published'
);

INSERT INTO academic.level_course_slots (level_id, course_ref, course_hours)
SELECT advanced_id, gen_random_uuid(), 33 FROM b_cls01
UNION ALL
SELECT advanced_id, gen_random_uuid(), 33 FROM b_cls01;

SELECT throws_ok(
  format(
    'SELECT academic.publish_level(%L, %L::jsonb, %L::jsonb)',
    (SELECT advanced_id FROM b_cls01),
    (SELECT jsonb_agg(jsonb_build_object('total_h', 10)) FROM generate_series(1, 13)),
    '{"course":66,"project":25,"assessment":21.5,"reserve":7}'
  ),
  '23514', NULL, 'a level above 120 hours cannot be published'
);

-- ============================================================
-- 9. CALENDAR: WEEK 1 SHIFTS AFTER A PUBLIC HOLIDAY
-- ============================================================
INSERT INTO academic.public_holidays (holiday_on, name)
VALUES (DATE '2099-01-05', 'Test public holiday')
ON CONFLICT (holiday_on) DO NOTHING;

SELECT academic.generate_run_weeks((SELECT id FROM b_run));

SELECT is(
  (SELECT starts_on FROM academic.run_weeks WHERE level_run_id = (SELECT id FROM b_run) AND week_no = 1),
  DATE '2099-01-06',
  'week 1 begins the next working day when the start is a public holiday'
);

-- ============================================================
-- 10-12. CAPACITY AND WAITLIST
-- ============================================================
INSERT INTO auth.users (id, email)
SELECT gen_random_uuid(), 'seat' || g || '@test.local'
FROM generate_series(1, 31) g;

CREATE TEMP TABLE b_seat_students AS
SELECT id, row_number() OVER (ORDER BY email) AS rn
FROM auth.users WHERE email LIKE 'seat%@test.local';

SELECT academic.allocate_seat(id, (SELECT id FROM b_run))
FROM (SELECT id FROM b_seat_students WHERE rn <= 30) s;

SELECT is(
  (SELECT count(*) FROM academic.seat_allocations
   WHERE level_run_id = (SELECT id FROM b_run) AND released_at IS NULL),
  30::bigint,
  '30 seats are allocated up to the hard cap'
);

SELECT ok(
  academic.allocate_seat((SELECT id FROM b_seat_students WHERE rn = 31), (SELECT id FROM b_run)) IS NULL,
  'the 31st applicant receives no seat'
);

SELECT is(
  (SELECT count(*) FROM academic.waitlist WHERE level_run_id = (SELECT id FROM b_run) AND status = 'waiting'),
  1::bigint,
  'the 31st applicant is waitlisted'
);

-- ============================================================
-- 13-21. CONSOLIDATION
-- ============================================================
INSERT INTO auth.users (id, email)
SELECT gen_random_uuid(), 'cons' || g || '@test.local'
FROM generate_series(1, 30) g;

CREATE TEMP TABLE b_cons_students AS
SELECT id, row_number() OVER (ORDER BY email) AS rn
FROM auth.users WHERE email LIKE 'cons%@test.local';

-- 9 committed students in CLS-01, 10 in CLS-03 (so CLS-03 is a qualifying receiver).
INSERT INTO academic.commitments (student_id, intake_id, family_id, kind)
SELECT id, (SELECT id FROM b_cons_intake), (SELECT family_id FROM b_cls01), 'accepted_offer'
FROM b_cons_students WHERE rn <= 9;

INSERT INTO academic.commitments (student_id, intake_id, family_id, kind)
SELECT id, (SELECT id FROM b_cons_intake), (SELECT family_id FROM b_cls03), 'accepted_offer'
FROM b_cons_students WHERE rn BETWEEN 10 AND 19;

CREATE TEMP TABLE b_round AS
SELECT academic.run_consolidation((SELECT id FROM b_cons_intake)) AS id;

SELECT is(
  academic.run_consolidation((SELECT id FROM b_cons_intake)),
  (SELECT id FROM b_round),
  'running consolidation twice returns the same round'
);

SELECT is(
  (SELECT count(*) FROM academic.consolidation_offers WHERE round_id = (SELECT id FROM b_round)),
  9::bigint,
  'one offer is created per committed student in the small family'
);

SELECT is(
  (SELECT count(DISTINCT student_id) FROM academic.consolidation_offers WHERE round_id = (SELECT id FROM b_round)),
  9::bigint,
  'no duplicate offers are created'
);

-- Give the first student an old admission number so the move can supersede it.
CREATE TEMP TABLE b_first_offer AS
SELECT id, student_id FROM academic.consolidation_offers
WHERE round_id = (SELECT id FROM b_round) ORDER BY student_id LIMIT 1;

INSERT INTO academic.admission_numbers (student_id, family_id, intake_year, sequence, number)
SELECT student_id, (SELECT family_id FROM b_cls01), 2099, 1, 'ACA/2099/CLS-01/0001'
FROM b_first_offer;

SELECT academic.resolve_consolidation_offer((SELECT id FROM b_first_offer), 'accept');

SELECT is(
  (SELECT count(*) FROM academic.admission_numbers
   WHERE student_id = (SELECT student_id FROM b_first_offer) AND superseded_at IS NOT NULL),
  1::bigint,
  'the old admission number is marked superseded after a move'
);

SELECT is(
  (SELECT count(*) FROM academic.admission_numbers
   WHERE student_id = (SELECT student_id FROM b_first_offer)
     AND superseded_at IS NULL AND family_id = (SELECT family_id FROM b_cls03)),
  1::bigint,
  'a new admission number is issued in the receiving family'
);

SELECT ok(
  (SELECT fee_before = fee_after AND scholarship_intact
   FROM academic.student_moves WHERE student_id = (SELECT student_id FROM b_first_offer)),
  'the fee is not higher and the scholarship is intact after a move'
);

-- Silence: an unanswered offer past the deadline becomes deferred_by_silence.
CREATE TEMP TABLE b_silent_offer AS
SELECT id, student_id FROM academic.consolidation_offers
WHERE round_id = (SELECT id FROM b_round) AND answer = 'none'
ORDER BY student_id LIMIT 1;

UPDATE academic.consolidation_offers
SET sent_at = now() - interval '10 days'
WHERE id = (SELECT id FROM b_silent_offer);

SELECT academic.resolve_overdue_offers((SELECT id FROM b_cons_intake));

SELECT is(
  (SELECT resolved_as FROM academic.consolidation_offers WHERE id = (SELECT id FROM b_silent_offer)),
  'deferred_by_silence'::academic.offer_resolved,
  'silence at the deadline holds the fee and moves nobody'
);

-- Refund reaches the Finance outbox.
CREATE TEMP TABLE b_refund_offer AS
SELECT id FROM academic.consolidation_offers
WHERE round_id = (SELECT id FROM b_round) AND answer = 'none' AND resolved_as IS NULL
ORDER BY student_id LIMIT 1;

SELECT academic.resolve_consolidation_offer((SELECT id FROM b_refund_offer), 'refund');

SELECT ok(
  EXISTS (SELECT 1 FROM platform.outbox
          WHERE event_type = 'finance.refund_requested'
            AND payload->>'offer_id' = (SELECT id::text FROM b_refund_offer)),
  'a refund answer reaches the Finance outbox'
);

-- Receiving family at cap refuses an accepted move.
INSERT INTO academic.commitments (student_id, intake_id, family_id, kind)
SELECT id, (SELECT id FROM b_cons_intake), (SELECT family_id FROM b_cls02), 'accepted_offer'
FROM b_cons_students WHERE rn BETWEEN 1 AND 30;

CREATE TEMP TABLE b_cap_offer AS
WITH ins AS (
  INSERT INTO academic.consolidation_offers
    (round_id, student_id, source_family_id, receiving_family_id, reason)
  VALUES (
    (SELECT id FROM b_round),
    (SELECT id FROM b_cons_students WHERE rn = 30),
    (SELECT family_id FROM b_cls01),
    (SELECT family_id FROM b_cls02),
    'cap_test'
  )
  RETURNING id
)
SELECT id FROM ins;

SELECT throws_ok(
  format('SELECT academic.resolve_consolidation_offer(%L, ''accept'')', (SELECT id FROM b_cap_offer)),
  '23514', NULL, 'a receiving family at the cap refuses a move'
);

-- ============================================================
-- 22-23. LEVEL ORDER AND SECOND FAILURE
-- ============================================================
INSERT INTO auth.users (id, email) VALUES ('aaaaaaaa-0000-0000-0000-000000000001', 'progress@test.local');

INSERT INTO academic.student_level_progress
  (student_id, programme_id, family_id, level, attempt_number, level_run_id, result, status, access)
VALUES
  ('aaaaaaaa-0000-0000-0000-000000000001', (SELECT programme_id FROM b_cls01),
   (SELECT family_id FROM b_cls01), 'beginner', 1, (SELECT id FROM b_run), 'in_progress', 'active', 'restricted');

SELECT throws_ok($$
  INSERT INTO academic.student_level_progress
    (student_id, programme_id, family_id, level, attempt_number, level_run_id, result, status, access)
  VALUES
    ('aaaaaaaa-0000-0000-0000-000000000001', (SELECT programme_id FROM b_cls01),
     (SELECT family_id FROM b_cls01), 'intermediate', 1, (SELECT id FROM b_run), 'in_progress', 'active', 'restricted')
$$, '23514', NULL, 'Intermediate cannot start before Beginner is passed');

UPDATE academic.student_level_progress
SET result = 'passed'
WHERE student_id = 'aaaaaaaa-0000-0000-0000-000000000001' AND level = 'beginner';

INSERT INTO academic.student_level_progress
  (student_id, programme_id, family_id, level, attempt_number, level_run_id, result, status, access)
VALUES
  ('aaaaaaaa-0000-0000-0000-000000000001', (SELECT programme_id FROM b_cls01),
   (SELECT family_id FROM b_cls01), 'intermediate', 1, (SELECT id FROM b_run), 'in_progress', 'active', 'restricted');

UPDATE academic.student_level_progress
SET result = 'failed'
WHERE student_id = 'aaaaaaaa-0000-0000-0000-000000000001' AND level = 'intermediate' AND attempt_number = 1;

INSERT INTO academic.student_level_progress
  (student_id, programme_id, family_id, level, attempt_number, level_run_id, result, status, access)
VALUES
  ('aaaaaaaa-0000-0000-0000-000000000001', (SELECT programme_id FROM b_cls01),
   (SELECT family_id FROM b_cls01), 'intermediate', 2, (SELECT id FROM b_run), 'in_progress', 'active', 'restricted');

UPDATE academic.student_level_progress
SET result = 'failed'
WHERE student_id = 'aaaaaaaa-0000-0000-0000-000000000001' AND level = 'intermediate' AND attempt_number = 2;

SELECT ok(
  (SELECT status = 'completed' AND access = 'restricted'
   FROM academic.student_level_progress
   WHERE student_id = 'aaaaaaaa-0000-0000-0000-000000000001' AND level = 'intermediate' AND attempt_number = 2)
  AND EXISTS (SELECT 1 FROM academic.programme_endings
              WHERE student_id = 'aaaaaaaa-0000-0000-0000-000000000001'),
  'a second failure ends the programme and pauses access'
);

-- ============================================================
-- 24-25. ENGAGEMENT
-- ============================================================
INSERT INTO auth.users (id, email) VALUES
  ('bbbbbbbb-0000-0000-0000-000000000001', 'engage1@test.local'),
  ('bbbbbbbb-0000-0000-0000-000000000002', 'engage2@test.local');

CREATE TEMP TABLE b_eng_run AS
WITH c AS (
  INSERT INTO academic.cohorts (programme_id, intake_id, status)
  SELECT (SELECT programme_id FROM b_cls02), (SELECT id FROM b_test_intake), 'active'
  RETURNING id
), r AS (
  INSERT INTO academic.level_runs (cohort_id, family_id, intake_id, level, starts_on, kind)
  SELECT c.id, (SELECT family_id FROM b_cls02), (SELECT id FROM b_test_intake),
         'beginner', DATE '2099-01-05', 'new_beginner'
  FROM c
  RETURNING id
)
SELECT * FROM r;

SELECT academic.allocate_seat('bbbbbbbb-0000-0000-0000-000000000001', (SELECT id FROM b_eng_run));
SELECT academic.allocate_seat('bbbbbbbb-0000-0000-0000-000000000002', (SELECT id FROM b_eng_run));

INSERT INTO academic.engagement_evidence
  (student_id, level_run_id, week_no, live_attended, recording_pct, milestone_submitted)
VALUES
  ('bbbbbbbb-0000-0000-0000-000000000001', (SELECT id FROM b_eng_run), 1, true, 0, false),
  ('bbbbbbbb-0000-0000-0000-000000000001', (SELECT id FROM b_eng_run), 2, false, 100, false),
  ('bbbbbbbb-0000-0000-0000-000000000002', (SELECT id FROM b_eng_run), 1, false, 0, false),
  ('bbbbbbbb-0000-0000-0000-000000000002', (SELECT id FROM b_eng_run), 2, false, 0, false);

SELECT academic.compute_engagement((SELECT id FROM b_eng_run), 1);
SELECT academic.compute_engagement((SELECT id FROM b_eng_run), 2);

SELECT is(
  (SELECT count(*) FROM academic.at_risk_alerts
   WHERE student_id = 'bbbbbbbb-0000-0000-0000-000000000001'
     AND level_run_id = (SELECT id FROM b_eng_run)),
  0::bigint,
  'a student who watches every recording is not flagged'
);

SELECT is(
  (SELECT count(*) FROM academic.at_risk_alerts
   WHERE student_id = 'bbbbbbbb-0000-0000-0000-000000000002'
     AND level_run_id = (SELECT id FROM b_eng_run)),
  1::bigint,
  'two consecutive non-engaged weeks create exactly one alert'
);

-- ============================================================
-- 26-28. RUN APPROVAL LIST AND ACTIVATION
-- ============================================================
INSERT INTO auth.users (id, email)
SELECT gen_random_uuid(), 'act' || g || '@test.local'
FROM generate_series(1, 10) g;

CREATE TEMP TABLE b_act_students AS
SELECT id, row_number() OVER (ORDER BY email) AS rn
FROM auth.users WHERE email LIKE 'act%@test.local';

INSERT INTO academic.commitments (student_id, intake_id, family_id, kind)
SELECT id, (SELECT id FROM b_act_intake), (SELECT family_id FROM b_cls02), 'accepted_offer'
FROM b_act_students;

INSERT INTO academic.commitments (student_id, intake_id, family_id, kind)
SELECT id, (SELECT id FROM b_act_intake), (SELECT family_id FROM b_cls02), 'paid_installment'
FROM b_act_students WHERE rn = 1;

INSERT INTO academic.level_course_slots (level_id, course_ref, course_hours)
SELECT beginner_id, gen_random_uuid(), 33 FROM b_cls02
UNION ALL
SELECT beginner_id, gen_random_uuid(), 33 FROM b_cls02;

SELECT academic.publish_level(
  (SELECT beginner_id FROM b_cls02),
  (SELECT weeks FROM b_weeks),
  '{"course":66,"project":25,"assessment":21.5,"reserve":7}'::jsonb
);

CREATE TEMP TABLE b_act_list AS
SELECT academic.submit_run_list((SELECT id FROM b_act_intake)) AS id;

CREATE TEMP TABLE b_act_item AS
SELECT id FROM academic.run_list_items
WHERE run_list_id = (SELECT id FROM b_act_list)
  AND level_run_id = (SELECT id FROM b_act_run);

SELECT throws_ok(
  format('SELECT academic.activate_run(%L)', (SELECT id FROM b_act_run)),
  '23514', NULL, 'a run cannot be activated without an approved run list'
);

SELECT academic.content_confirm((SELECT id FROM b_act_item), 'go');
SELECT academic.finance_clear((SELECT id FROM b_act_item), 'go');
SELECT academic.approve_run_list((SELECT id FROM b_act_list));

SELECT lives_ok(
  format('SELECT academic.activate_run(%L)', (SELECT id FROM b_act_run)),
  'an approved run with a paid student can be activated'
);

SELECT is(
  (SELECT status FROM academic.level_runs WHERE id = (SELECT id FROM b_act_run)),
  'activated'::academic.run_status,
  'the run is activated'
);

-- ============================================================
-- 29. PROGRAMME LEAD SCOPE
-- ============================================================
INSERT INTO auth.users (id, email) VALUES ('cccccccc-0000-0000-0000-000000000001', 'lead@test.local');

SELECT set_config('request.jwt.claims',
  jsonb_build_object('sub', 'cccccccc-0000-0000-0000-000000000001',
                     'staff', true, 'mfa_verified', true, 'aal', 'aal2',
                     'amr', '{"webauthn"}')::text, true);

INSERT INTO core.role_assignments
  (user_id, role_type, org_unit_type, org_unit_id, assigned_by, status)
VALUES
  ('cccccccc-0000-0000-0000-000000000001', 'ProgrammeLead', 'ProgrammeFamily',
   (SELECT family_id FROM b_cls01), 'cccccccc-0000-0000-0000-000000000001', 'active');

SELECT throws_ok(
  format('SELECT academic.content_confirm(%L, ''go'')', (SELECT id FROM b_act_item)),
  '42501', NULL, 'a Programme Lead cannot confirm content outside their scope'
);

SELECT set_config('request.jwt.claims', '', true);

-- ============================================================
-- 30. PUBLIC STATUS VIEW HAS NO PERSONAL DATA
-- ============================================================
SELECT ok(
  NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'api' AND table_name = 'family_intake_status'
      AND column_name IN ('user_id', 'student_id', 'email', 'legal_name', 'phone', 'ip', 'admission_number')
  ),
  'the public status view contains no personal data columns'
);

-- ============================================================
-- 31. A NINE-COMMITMENT BEGINNER RUN IS CONSOLIDATED
-- ============================================================
SELECT is(
  (SELECT status FROM academic.level_runs
   WHERE intake_id = (SELECT id FROM b_cons_intake)
     AND family_id = (SELECT family_id FROM b_cls01)
     AND kind = 'new_beginner'),
  'consolidated'::academic.run_status,
  'a Beginner run with 9 committed students is consolidated, not activated'
);

SELECT * FROM finish();
ROLLBACK;
