-- SM-F, SM-D and SM-E defaults. Every threshold, fee and rate is data.
-- The synthetic founder must exist (seed.sql, or the bootstrap in 0003).
SELECT set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', FALSE),
       set_config('request.jwt.claim.role', 'authenticated', FALSE);

DO $$
DECLARE
  v_founder uuid := '00000000-0000-0000-0000-000000000001';
BEGIN
  IF NOT EXISTS (SELECT 1 FROM auth.users WHERE id = v_founder) THEN
    RAISE EXCEPTION 'Run seed.sql (or 0003_admissions.sql) before 0004';
  END IF;

  INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
  SELECT v.key, v.value, NULL, NULL, now(), v_founder, 'SM-F/D/E defaults'
  FROM (VALUES
    ('finance.fee_level_ngn', '5000000'::jsonb),
    ('finance.fee_level_usd', '6000'::jsonb),
    ('finance.fee_change_approval_pct', '20'::jsonb),
    ('finance.reminder_days', '[7,3,1]'::jsonb),
    ('finance.restrict_after_due_days', '3'::jsonb),
    ('finance.refund_band_first_two_weeks_pct', '50'::jsonb),
    ('finance.refund_execution_working_days', '10'::jsonb),
    ('finance.promo_approval_pct', '20'::jsonb),
    ('finance.group_discount_5_pct', '5'::jsonb),
    ('finance.group_discount_10_pct', '10'::jsonb),
    ('finance.premium_max_pct', '50'::jsonb),
    ('finance.dispute_access_grace_days', '7'::jsonb),
    ('finance.scholarship_intake_limit_pct', '10'::jsonb),
    ('finance.scholarship_director_approval_minor', '7500000'::jsonb),
    ('finance.repeat_fee_pct', '50'::jsonb),
    ('finance.credit_expiry_days', '365'::jsonb),
    ('delivery.premium_max_pct', '50'::jsonb),
    ('delivery.evaluation_min_responses', '5'::jsonb),
    ('delivery.recruitment_threshold_pct', '10'::jsonb),
    ('delivery.evaluation_limit_low', '2'::jsonb),
    ('delivery.evaluation_limit_normal', '4'::jsonb),
    ('delivery.evaluation_low_score', '3.5'::jsonb),
    ('delivery.assignment_max_hours', '12'::jsonb),
    ('delivery.assignment_max_active', '4'::jsonb),
    ('assessment.moderation_tolerance', '5'::jsonb),
    ('assessment.pass_mark', '50'::jsonb),
    ('assessment.project_pass_mark', '50'::jsonb),
    ('assessment.weight_assignments', '0.20'::jsonb),
    ('assessment.weight_tests', '0.40'::jsonb),
    ('assessment.weight_exam', '0.40'::jsonb),
    ('assessment.moderation_min_sample', '5'::jsonb),
    ('assessment.moderation_sample_pct', '10'::jsonb),
    ('assessment.outage_min_minutes', '15'::jsonb),
    ('assessment.extenuating_max_accepted', '2'::jsonb),
    ('assessment.distinction_mark', '70'::jsonb),
    ('assessment.mid_band_low', '45'::jsonb),
    ('assessment.mid_band_high', '55'::jsonb),
    ('assessment.fail_mark', '40'::jsonb)
  ) AS v(key, value)
  WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = v.key);

  INSERT INTO finance.fee_lines (
    scope_type, scope_id, level, currency, amount_minor, version, created_by, reason
  )
  SELECT NULL, NULL, v.level::academic.level, v.currency, v.amount, 1, v_founder, 'SM-F default'
  FROM (VALUES
    ('beginner', 'NGN', 5000000::bigint),
    ('intermediate', 'NGN', 5000000::bigint),
    ('advanced', 'NGN', 5000000::bigint),
    ('beginner', 'USD', 6000::bigint),
    ('intermediate', 'USD', 6000::bigint),
    ('advanced', 'USD', 6000::bigint)
  ) AS v(level, currency, amount)
  WHERE NOT EXISTS (
    SELECT 1 FROM finance.fee_lines f
    WHERE f.level = v.level::academic.level AND f.currency = v.currency
      AND f.scope_type IS NULL AND f.scope_id IS NULL
  );

  INSERT INTO finance.fx_rates (pair, rate, set_by)
  SELECT 'USDNGN', 1500, v_founder
  WHERE NOT EXISTS (SELECT 1 FROM finance.fx_rates WHERE pair = 'USDNGN');

  INSERT INTO finance.consumer_rules (country_code, cooling_off_days, refund_min_pct) VALUES
    ('NG', 14, 0), ('GB', 14, 14), ('US', 0, 0),
    ('CA', 0, 0), ('GH', 0, 0), ('KE', 0, 0)
  ON CONFLICT (country_code) DO NOTHING;

  INSERT INTO finance.rate_card (role, item, amount_minor, per_student_minor, light_flat_minor)
  SELECT v.role, v.item, v.amount, v.per_student, v.light
  FROM (VALUES
    ('instructor', 'course', 5000000::bigint, 100000::bigint, 3000000::bigint),
    ('mentor', 'section', 3500000::bigint, 100000::bigint, NULL::bigint),
    ('associate_moderator', 'remark', 200000::bigint, 0::bigint, NULL::bigint),
    ('build_fee', 'course', 5000000::bigint, 0::bigint, NULL::bigint)
  ) AS v(role, item, amount, per_student, light)
  WHERE NOT EXISTS (
    SELECT 1 FROM finance.rate_card r WHERE r.role = v.role AND r.item = v.item
  );

  INSERT INTO finance.scholarship_catalogue (code, name, kind, value) VALUES
    ('NEED', 'Need-based scholarship', 'percent', 50),
    ('MERIT', 'Merit scholarship', 'percent', 25)
  ON CONFLICT (code) DO NOTHING;
END;
$$;
