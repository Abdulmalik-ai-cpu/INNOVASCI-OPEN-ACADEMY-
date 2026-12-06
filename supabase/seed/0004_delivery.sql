-- Seed data for SM-D: learning delivery and staffing settings.
-- Only synthetic values; all thresholds are data in platform.settings.

SELECT set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', false),
       set_config('request.jwt.claim.role', 'authenticated', false);

INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT v.key, v.value, NULL, NULL, now(), '00000000-0000-0000-0000-000000000001',
       'SM-D seed default'
FROM (VALUES
  ('section.cap', '30'::jsonb),
  ('delivery.stream.token_ttl_s', '300'::jsonb),
  ('delivery.session.replacement_days', '7'::jsonb),
  ('delivery.onboarding.modules', '5'::jsonb),
  ('delivery.pool.min_eval', '3.5'::jsonb),
  ('delivery.pool.recruitment_threshold_pct', '10'::jsonb),
  ('delivery.assignment.max_deliveries', '3'::jsonb),
  ('delivery.assignment.max_deliveries_proven', '4'::jsonb),
  ('delivery.assignment.proven_runs', '2'::jsonb),
  ('delivery.assignment.proven_eval', '4.0'::jsonb),
  ('delivery.assignment.weekly_hours', '12'::jsonb),
  ('delivery.premium.max_pct', '50'::jsonb),
  ('delivery.community.report_ack_days', '2'::jsonb),
  ('delivery.evaluation.response_threshold', '5'::jsonb),
  ('delivery.forum.instructor_days', '2'::jsonb),
  ('delivery.forum.mentor_days', '1'::jsonb),
  ('delivery.link.fix_days', '7'::jsonb),
  ('delivery.takedown.ack_days', '2'::jsonb),
  ('delivery.annual_review.months', '12'::jsonb),
  ('delivery.annual_review.runs', '2'::jsonb),
  ('delivery.live.light_mode_weeks', '2'::jsonb),
  ('delivery.live.min_weekly', '1'::jsonb)
) AS v(key, value)
WHERE NOT EXISTS (
  SELECT 1 FROM platform.settings s
  WHERE s.key = v.key AND s.scope_type IS NULL AND s.scope_id IS NULL
);
