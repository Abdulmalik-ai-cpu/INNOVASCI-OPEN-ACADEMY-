-- Seed 0002: SM-B catalogue, intakes, calendar, nearest-family map and
-- B/K settings. Generated from Master Prompt v1.9 §5A and Annex A.
-- Run after supabase/seed/seed.sql (which creates the synthetic founder).

-- Seed as the synthetic founder so audit triggers can record the actor.
SELECT set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', FALSE),
       set_config('request.jwt.claim.role', 'authenticated', FALSE);

-- Domains (rows in org.units are created by seed.sql)
INSERT INTO org.domains (id, code, name, status)
SELECT u.id, 'CLS', 'Computational Life Sciences', 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.domains (id, code, name, status)
SELECT u.id, 'CMS', 'Computational Molecular Sciences', 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.domains (id, code, name, status)
SELECT u.id, 'DAS', 'Digital Agriculture', 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (code) DO NOTHING;

-- CLS: 11 families
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000001'::uuid, 'ProgrammeFamily', 'CLS-01', 'Bioinformatics', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-01', 'Bioinformatics', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-01'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000001'::uuid, 'Programme', 'PROG-CLS-01', 'Bioinformatics', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-01'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-01'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-01'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-01'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-01'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-01'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000002'::uuid, 'ProgrammeFamily', 'CLS-02', 'Computational Biology', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-02', 'Computational Biology', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-02'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000002'::uuid, 'Programme', 'PROG-CLS-02', 'Computational Biology', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-02'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-02'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-02'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-02'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-02'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-02'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000003'::uuid, 'ProgrammeFamily', 'CLS-03', 'Computational Genomics & Omics', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-03', 'Computational Genomics & Omics', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-03'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000003'::uuid, 'Programme', 'PROG-CLS-03', 'Computational Genomics & Omics', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-03'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-03'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-03'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-03'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-03'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-03'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000004'::uuid, 'ProgrammeFamily', 'CLS-04', 'Structural Bioinformatics & Computational Biophysics', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-04', 'Structural Bioinformatics & Computational Biophysics', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-04'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000004'::uuid, 'Programme', 'PROG-CLS-04', 'Structural Bioinformatics & Computational Biophysics', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-04'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-04'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-04'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-04'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-04'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-04'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000005'::uuid, 'ProgrammeFamily', 'CLS-05', 'Systems Biology & Network Biology', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-05', 'Systems Biology & Network Biology', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-05'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000005'::uuid, 'Programme', 'PROG-CLS-05', 'Systems Biology & Network Biology', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-05'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-05'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-05'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-05'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-05'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-05'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000006'::uuid, 'ProgrammeFamily', 'CLS-06', 'Computational Cell & Molecular Biology', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-06', 'Computational Cell & Molecular Biology', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-06'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000006'::uuid, 'Programme', 'PROG-CLS-06', 'Computational Cell & Molecular Biology', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-06'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-06'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-06'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-06'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-06'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-06'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000007'::uuid, 'ProgrammeFamily', 'CLS-07', 'Computational Neuroscience', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-07', 'Computational Neuroscience', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-07'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000007'::uuid, 'Programme', 'PROG-CLS-07', 'Computational Neuroscience', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-07'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-07'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-07'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-07'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-07'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-07'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000008'::uuid, 'ProgrammeFamily', 'CLS-08', 'Mathematical & Theoretical Biology', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-08', 'Mathematical & Theoretical Biology', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-08'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000008'::uuid, 'Programme', 'PROG-CLS-08', 'Mathematical & Theoretical Biology', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-08'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-08'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-08'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-08'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-08'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-08'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000009'::uuid, 'ProgrammeFamily', 'CLS-09', 'Computational Ecology & Evolutionary Biology', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-09', 'Computational Ecology & Evolutionary Biology', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-09'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000009'::uuid, 'Programme', 'PROG-CLS-09', 'Computational Ecology & Evolutionary Biology', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-09'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-09'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-09'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-09'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-09'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-09'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000010'::uuid, 'ProgrammeFamily', 'CLS-10', 'Biological Data Science & Artificial Intelligence', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-10', 'Biological Data Science & Artificial Intelligence', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-10'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000010'::uuid, 'Programme', 'PROG-CLS-10', 'Biological Data Science & Artificial Intelligence', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-10'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-10'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-10'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-10'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-10'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-10'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000011'::uuid, 'ProgrammeFamily', 'CLS-11', 'Computational Life-Science Software & Scientific Computing', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CLS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CLS-11', 'Computational Life-Science Software & Scientific Computing', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CLS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CLS-11'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000011'::uuid, 'Programme', 'PROG-CLS-11', 'Computational Life-Science Software & Scientific Computing', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CLS-11'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CLS-11'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CLS-11'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-11'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-11'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CLS-11'
ON CONFLICT (programme_id, level) DO NOTHING;

-- CMS: 10 families
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000012'::uuid, 'ProgrammeFamily', 'CMS-01', 'Quantum Chemistry', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-01', 'Quantum Chemistry', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-01'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000012'::uuid, 'Programme', 'PROG-CMS-01', 'Quantum Chemistry', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-01'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-01'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-01'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-01'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-01'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-01'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000013'::uuid, 'ProgrammeFamily', 'CMS-02', 'Molecular Modeling', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-02', 'Molecular Modeling', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-02'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000013'::uuid, 'Programme', 'PROG-CMS-02', 'Molecular Modeling', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-02'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-02'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-02'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-02'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-02'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-02'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000014'::uuid, 'ProgrammeFamily', 'CMS-03', 'Molecular Simulation & Dynamics', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-03', 'Molecular Simulation & Dynamics', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-03'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000014'::uuid, 'Programme', 'PROG-CMS-03', 'Molecular Simulation & Dynamics', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-03'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-03'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-03'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-03'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-03'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-03'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000015'::uuid, 'ProgrammeFamily', 'CMS-04', 'Computational Materials Science', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-04', 'Computational Materials Science', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-04'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000015'::uuid, 'Programme', 'PROG-CMS-04', 'Computational Materials Science', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-04'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-04'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-04'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-04'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-04'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-04'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000016'::uuid, 'ProgrammeFamily', 'CMS-05', 'Biomolecular Simulation', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-05', 'Biomolecular Simulation', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-05'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000016'::uuid, 'Programme', 'PROG-CMS-05', 'Biomolecular Simulation', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-05'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-05'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-05'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-05'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-05'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-05'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000017'::uuid, 'ProgrammeFamily', 'CMS-06', 'Cheminformatics & Chemical Informatics', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-06', 'Cheminformatics & Chemical Informatics', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-06'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000017'::uuid, 'Programme', 'PROG-CMS-06', 'Cheminformatics & Chemical Informatics', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-06'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-06'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-06'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-06'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-06'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-06'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000018'::uuid, 'ProgrammeFamily', 'CMS-07', 'Multiscale Molecular Modeling', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-07', 'Multiscale Molecular Modeling', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-07'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000018'::uuid, 'Programme', 'PROG-CMS-07', 'Multiscale Molecular Modeling', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-07'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-07'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-07'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-07'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-07'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-07'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000019'::uuid, 'ProgrammeFamily', 'CMS-08', 'Molecular Data Science & Machine Learning', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-08', 'Molecular Data Science & Machine Learning', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-08'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000019'::uuid, 'Programme', 'PROG-CMS-08', 'Molecular Data Science & Machine Learning', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-08'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-08'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-08'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-08'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-08'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-08'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000020'::uuid, 'ProgrammeFamily', 'CMS-09', 'Molecular Science Software & Scientific Computing', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-09', 'Molecular Science Software & Scientific Computing', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-09'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000020'::uuid, 'Programme', 'PROG-CMS-09', 'Molecular Science Software & Scientific Computing', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-09'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-09'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-09'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-09'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-09'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-09'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000021'::uuid, 'ProgrammeFamily', 'CMS-10', 'Computational Drug Discovery', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'CMS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'CMS-10', 'Computational Drug Discovery', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'CMS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'CMS-10'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000021'::uuid, 'Programme', 'PROG-CMS-10', 'Computational Drug Discovery', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'CMS-10'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'CMS-10'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-CMS-10'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-10'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-10'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'CMS-10'
ON CONFLICT (programme_id, level) DO NOTHING;

-- DAS: 12 families
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000022'::uuid, 'ProgrammeFamily', 'DAS-01', 'Computational Crop Science', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-01', 'Computational Crop Science', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-01'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000022'::uuid, 'Programme', 'PROG-DAS-01', 'Computational Crop Science', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-01'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-01'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-01'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-01'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-01'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-01'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000023'::uuid, 'ProgrammeFamily', 'DAS-02', 'Computational Soil Science', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-02', 'Computational Soil Science', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-02'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000023'::uuid, 'Programme', 'PROG-DAS-02', 'Computational Soil Science', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-02'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-02'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-02'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-02'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-02'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-02'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000024'::uuid, 'ProgrammeFamily', 'DAS-03', 'Computational Plant Breeding & Agricultural Genomics', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-03', 'Computational Plant Breeding & Agricultural Genomics', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-03'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000024'::uuid, 'Programme', 'PROG-DAS-03', 'Computational Plant Breeding & Agricultural Genomics', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-03'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-03'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-03'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-03'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-03'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-03'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000025'::uuid, 'ProgrammeFamily', 'DAS-04', 'Precision Agriculture & Digital Farming', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-04', 'Precision Agriculture & Digital Farming', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-04'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000025'::uuid, 'Programme', 'PROG-DAS-04', 'Precision Agriculture & Digital Farming', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-04'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-04'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-04'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-04'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-04'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-04'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000026'::uuid, 'ProgrammeFamily', 'DAS-05', 'Agricultural Remote Sensing & Geospatial Intelligence', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-05', 'Agricultural Remote Sensing & Geospatial Intelligence', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-05'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000026'::uuid, 'Programme', 'PROG-DAS-05', 'Agricultural Remote Sensing & Geospatial Intelligence', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-05'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-05'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-05'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-05'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-05'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-05'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000027'::uuid, 'ProgrammeFamily', 'DAS-06', 'Agricultural Systems Modeling & Simulation', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-06', 'Agricultural Systems Modeling & Simulation', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-06'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000027'::uuid, 'Programme', 'PROG-DAS-06', 'Agricultural Systems Modeling & Simulation', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-06'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-06'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-06'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-06'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-06'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-06'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000028'::uuid, 'ProgrammeFamily', 'DAS-07', 'Computational Plant Health & Agricultural Biosecurity', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-07', 'Computational Plant Health & Agricultural Biosecurity', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-07'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000028'::uuid, 'Programme', 'PROG-DAS-07', 'Computational Plant Health & Agricultural Biosecurity', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-07'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-07'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-07'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-07'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-07'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-07'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000029'::uuid, 'ProgrammeFamily', 'DAS-08', 'Computational Livestock Science', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-08', 'Computational Livestock Science', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-08'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000029'::uuid, 'Programme', 'PROG-DAS-08', 'Computational Livestock Science', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-08'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-08'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-08'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-08'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-08'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-08'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000030'::uuid, 'ProgrammeFamily', 'DAS-09', 'Computational Agricultural Ecology & Agroecology', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-09', 'Computational Agricultural Ecology & Agroecology', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-09'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000030'::uuid, 'Programme', 'PROG-DAS-09', 'Computational Agricultural Ecology & Agroecology', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-09'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-09'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-09'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-09'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-09'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-09'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000031'::uuid, 'ProgrammeFamily', 'DAS-10', 'Agricultural Data Science & Artificial Intelligence', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-10', 'Agricultural Data Science & Artificial Intelligence', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-10'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000031'::uuid, 'Programme', 'PROG-DAS-10', 'Agricultural Data Science & Artificial Intelligence', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-10'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-10'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-10'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-10'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-10'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-10'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000032'::uuid, 'ProgrammeFamily', 'DAS-11', 'Agricultural Robotics & Autonomous Systems', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-11', 'Agricultural Robotics & Autonomous Systems', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-11'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000032'::uuid, 'Programme', 'PROG-DAS-11', 'Agricultural Robotics & Autonomous Systems', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-11'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-11'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-11'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-11'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-11'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-11'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '20000000-0000-0000-0001-000000000033'::uuid, 'ProgrammeFamily', 'DAS-12', 'Computational Agriculture Software & Scientific Computing', 'Domain', u.id, 'active'
FROM org.units u WHERE u.unit_type = 'Domain' AND u.code = 'DAS'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programme_families (id, code, name, domain_id, status)
SELECT u.id, 'DAS-12', 'Computational Agriculture Software & Scientific Computing', d.id, 'active'
FROM org.units u
JOIN org.domains d ON d.code = 'DAS'
WHERE u.unit_type = 'ProgrammeFamily' AND u.code = 'DAS-12'
ON CONFLICT (code) DO NOTHING;
INSERT INTO org.units (id, unit_type, code, name, parent_type, parent_id, status)
SELECT '30000000-0000-0000-0001-000000000033'::uuid, 'Programme', 'PROG-DAS-12', 'Computational Agriculture Software & Scientific Computing', 'ProgrammeFamily',
       f.id, 'active'
FROM org.programme_families f WHERE f.code = 'DAS-12'
ON CONFLICT (unit_type, code) DO NOTHING;
INSERT INTO org.programmes (id, family_id, duration_months, status)
SELECT u.id, f.id, 9, 'active'
FROM org.units u
JOIN org.programme_families f ON f.code = 'DAS-12'
WHERE u.unit_type = 'Programme' AND u.code = 'PROG-DAS-12'
ON CONFLICT (id) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'beginner'::academic.level, 1, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-12'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'intermediate'::academic.level, 2, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-12'
ON CONFLICT (programme_id, level) DO NOTHING;
INSERT INTO org.levels (programme_id, level, level_order, weeks, status)
SELECT p.id, 'advanced'::academic.level, 3, 13, 'draft'
FROM org.programmes p
JOIN org.programme_families f ON f.id = p.family_id
WHERE f.code = 'DAS-12'
ON CONFLICT (programme_id, level) DO NOTHING;

-- Intakes (dates are data)
INSERT INTO academic.intakes (label, starts_on, applications_open_on, status) VALUES
  ('July 2027', DATE '2027-07-05', DATE '2027-03-01', 'open'),
  ('January 2028', DATE '2028-01-03', DATE '2027-08-30', 'open')
ON CONFLICT (label) DO NOTHING;

-- 13-week template (Master §7). Total 112.5 h; buckets course 66, project 25,
-- assessment 21.5, reserve 7.
INSERT INTO academic.calendar_templates (code, weeks)
VALUES ('standard-13-week', '[{"week_no":1,"learning":"Content block 1 opens; orientation","project":"Brief released","assessment":"n/a","course_h":7,"project_h":1,"assess_h":0,"total_h":8},{"week_no":2,"learning":"Content block 1","project":"Planning","assessment":"n/a","course_h":7,"project_h":1,"assess_h":0,"total_h":8},{"week_no":3,"learning":"Content block 1","project":"Planning","assessment":"n/a","course_h":7,"project_h":1,"assess_h":0,"total_h":8},{"week_no":4,"learning":"Block 1 closes","project":"Proposal due","assessment":"Monthly Test 1","course_h":5,"project_h":1.5,"assess_h":3.5,"total_h":10},{"week_no":5,"learning":"Content block 2","project":"Building","assessment":"n/a","course_h":7,"project_h":2.5,"assess_h":0,"total_h":9.5},{"week_no":6,"learning":"Content block 2","project":"Building","assessment":"n/a","course_h":7,"project_h":2.5,"assess_h":0,"total_h":9.5},{"week_no":7,"learning":"Content block 2","project":"Building","assessment":"n/a","course_h":7,"project_h":2.5,"assess_h":0,"total_h":9.5},{"week_no":8,"learning":"Block 2 closes","project":"Checkpoint","assessment":"Monthly Test 2","course_h":5,"project_h":2,"assess_h":3,"total_h":10},{"week_no":9,"learning":"Content block 3","project":"Finishing","assessment":"n/a","course_h":7,"project_h":3,"assess_h":0,"total_h":10},{"week_no":10,"learning":"Content block 3","project":"Finishing","assessment":"n/a","course_h":7,"project_h":3,"assess_h":0,"total_h":10},{"week_no":11,"learning":"Revision","project":"Project submitted","assessment":"n/a","course_h":0,"project_h":5,"assess_h":5,"total_h":10},{"week_no":12,"learning":"Live review session","project":"n/a","assessment":"Level final CBT exam","course_h":0,"project_h":0,"assess_h":10,"total_h":10},{"week_no":13,"learning":"Marking, moderation, results","project":"Marked and moderated","assessment":"Results published","course_h":0,"project_h":0,"assess_h":0,"total_h":0}]'::jsonb)
ON CONFLICT (code) DO NOTHING;

-- Public holidays (sample; the Academic Director maintains the list as data)
INSERT INTO academic.public_holidays (holiday_on, name) VALUES
  (DATE '2027-01-01', 'New Year''s Day'),
  (DATE '2027-05-01', 'Workers'' Day'),
  (DATE '2027-06-12', 'Democracy Day'),
  (DATE '2027-10-01', 'Independence Day'),
  (DATE '2027-12-25', 'Christmas Day'),
  (DATE '2027-12-26', 'Boxing Day'),
  (DATE '2028-01-01', 'New Year''s Day')
ON CONFLICT (holiday_on) DO NOTHING;

-- Nearest-family map (Annex A, starting map, version 1)
INSERT INTO academic.nearest_family_map
  (family_id, rank, receiving_family_id, cross_domain, version)
SELECT sf.id, v.rank, rf.id, v.cross_domain, 1
FROM (VALUES
  ('CLS-01', 1, 'CLS-03', false),('CLS-01', 2, 'CLS-02', false),('CLS-01', 3, 'CLS-10', false),('CLS-02', 1, 'CLS-05', false),('CLS-02', 2, 'CLS-01', false),('CLS-02', 3, 'CLS-06', false),('CLS-03', 1, 'CLS-01', false),('CLS-03', 2, 'CLS-10', false),('CLS-03', 3, 'CLS-02', false),('CLS-04', 1, 'CMS-05', true),('CLS-04', 2, 'CLS-06', false),('CLS-04', 3, 'CLS-01', false),('CLS-05', 1, 'CLS-02', false),('CLS-05', 2, 'CLS-08', false),('CLS-05', 3, 'CLS-10', false),('CLS-06', 1, 'CLS-02', false),('CLS-06', 2, 'CLS-04', false),('CLS-06', 3, 'CLS-05', false),('CLS-07', 1, 'CLS-08', false),('CLS-07', 2, 'CLS-05', false),('CLS-07', 3, 'CLS-10', false),('CLS-08', 1, 'CLS-05', false),('CLS-08', 2, 'CLS-09', false),('CLS-08', 3, 'CLS-07', false),('CLS-09', 1, 'CLS-08', false),('CLS-09', 2, 'CLS-02', false),('CLS-09', 3, 'DAS-09', true),('CLS-10', 1, 'CLS-01', false),('CLS-10', 2, 'CLS-03', false),('CLS-10', 3, 'CMS-08', true),('CLS-11', 1, 'CLS-10', false),('CLS-11', 2, 'CLS-01', false),('CLS-11', 3, 'CMS-09', true),('CMS-01', 1, 'CMS-02', false),('CMS-01', 2, 'CMS-04', false),('CMS-01', 3, 'CMS-07', false),('CMS-02', 1, 'CMS-03', false),('CMS-02', 2, 'CMS-01', false),('CMS-02', 3, 'CMS-07', false),('CMS-03', 1, 'CMS-05', false),('CMS-03', 2, 'CMS-02', false),('CMS-03', 3, 'CMS-07', false),('CMS-04', 1, 'CMS-01', false),('CMS-04', 2, 'CMS-07', false),('CMS-04', 3, 'CMS-03', false),('CMS-05', 1, 'CMS-03', false),('CMS-05', 2, 'CLS-04', true),('CMS-05', 3, 'CMS-10', false),('CMS-06', 1, 'CMS-10', false),('CMS-06', 2, 'CMS-08', false),('CMS-06', 3, 'CMS-02', false),('CMS-07', 1, 'CMS-03', false),('CMS-07', 2, 'CMS-02', false),('CMS-07', 3, 'CMS-04', false),('CMS-08', 1, 'CMS-06', false),('CMS-08', 2, 'CMS-09', false),('CMS-08', 3, 'CLS-10', true),('CMS-09', 1, 'CMS-08', false),('CMS-09', 2, 'CMS-06', false),('CMS-09', 3, 'CLS-11', true),('CMS-10', 1, 'CMS-06', false),('CMS-10', 2, 'CMS-05', false),('CMS-10', 3, 'CMS-02', false),('DAS-01', 1, 'DAS-06', false),('DAS-01', 2, 'DAS-04', false),('DAS-01', 3, 'DAS-09', false),('DAS-02', 1, 'DAS-01', false),('DAS-02', 2, 'DAS-09', false),('DAS-02', 3, 'DAS-06', false),('DAS-03', 1, 'DAS-01', false),('DAS-03', 2, 'CLS-03', true),('DAS-03', 3, 'DAS-07', false),('DAS-04', 1, 'DAS-05', false),('DAS-04', 2, 'DAS-01', false),('DAS-04', 3, 'DAS-11', false),('DAS-05', 1, 'DAS-04', false),('DAS-05', 2, 'DAS-10', false),('DAS-05', 3, 'DAS-06', false),('DAS-06', 1, 'DAS-01', false),('DAS-06', 2, 'DAS-09', false),('DAS-06', 3, 'DAS-02', false),('DAS-07', 1, 'DAS-01', false),('DAS-07', 2, 'DAS-03', false),('DAS-07', 3, 'DAS-09', false),('DAS-08', 1, 'DAS-09', false),('DAS-08', 2, 'DAS-10', false),('DAS-08', 3, 'DAS-06', false),('DAS-09', 1, 'DAS-06', false),('DAS-09', 2, 'DAS-02', false),('DAS-09', 3, 'DAS-01', false),('DAS-10', 1, 'DAS-05', false),('DAS-10', 2, 'DAS-04', false),('DAS-10', 3, 'DAS-12', false),('DAS-11', 1, 'DAS-04', false),('DAS-11', 2, 'DAS-10', false),('DAS-11', 3, 'DAS-12', false),('DAS-12', 1, 'DAS-10', false),('DAS-12', 2, 'DAS-11', false),('DAS-12', 3, 'CLS-11', true)
) AS v(src, rank, recv, cross_domain)
JOIN org.programme_families sf ON sf.code = v.src
JOIN org.programme_families rf ON rf.code = v.recv
ON CONFLICT (family_id, rank, version) DO NOTHING;

INSERT INTO academic.relationship_notes
  (family_id, receiving_family_id, sentence, version)
SELECT m.family_id, m.receiving_family_id,
       format('%s and %s share quantitative methods, scientific computing and transferable project work.',
              sf.name, rf.name),
       1
FROM academic.nearest_family_map m
JOIN org.programme_families sf ON sf.id = m.family_id
JOIN org.programme_families rf ON rf.id = m.receiving_family_id
WHERE m.version = 1
ON CONFLICT (family_id, receiving_family_id, version) DO NOTHING;

-- Settings added by SM-B and SM-K (existing settings are left unchanged)
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'admission.close_days_before', '7'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'admission.close_days_before' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'content.publish_weeks_before', '6'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'content.publish_weeks_before' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'bucket.course_max', '66'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'bucket.course_max' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'bucket.project_max', '25'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'bucket.project_max' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'bucket.assessment_max', '22'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'bucket.assessment_max' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'bucket.reserve_max', '7'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'bucket.reserve_max' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'course.max_hours', '50'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'course.max_hours' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'level.min_courses', '2'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'level.min_courses' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'engagement.recording_threshold', '80'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'engagement.recording_threshold' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'consolidation.reminder_days', '[2,4]'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'consolidation.reminder_days' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'capacity.sections_per_run', '1'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'capacity.sections_per_run' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'rights.service_level_days', '30'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'rights.service_level_days' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'breach.ndpc_notice_hours', '72'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'breach.ndpc_notice_hours' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'incident.p1_ack_minutes', '15'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'incident.p1_ack_minutes' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'incident.pir_working_days', '5'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'incident.pir_working_days' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'pen.critical_fix_days', '7'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'pen.critical_fix_days' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'pen.high_fix_days', '30'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'pen.high_fix_days' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'cost.anomaly_investigate_days', '2'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'cost.anomaly_investigate_days' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'load.simulated_sessions', '1485'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'load.simulated_sessions' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'load.p95_ms', '800'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'load.p95_ms' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'load.error_rate', '0.5'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'load.error_rate' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'load.db_cpu_pct', '70'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'load.db_cpu_pct' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'export.link_hours', '24'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'export.link_hours' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'freeze.hours_before_run', '24'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'freeze.hours_before_run' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'api.rate_limit', '60'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'api.rate_limit' AND s.scope_type IS NULL AND s.scope_id IS NULL);
INSERT INTO platform.settings (key, value, scope_type, scope_id, effective_from, set_by, reason)
SELECT 'consolidation.map_version', '1'::jsonb, NULL, NULL, now(),
       '00000000-0000-0000-0000-000000000001'::uuid, 'SM-B/SM-K defaults'
WHERE NOT EXISTS (SELECT 1 FROM platform.settings s WHERE s.key = 'consolidation.map_version' AND s.scope_type IS NULL AND s.scope_id IS NULL);

-- Both functions return void, so run them and report counts to make the seed
-- output verifiable.
DO $seed_catalogue_check$
BEGIN
  PERFORM academic.validate_catalogue ();
  PERFORM org.refresh_unit_closure ();
END
$seed_catalogue_check$;

SELECT
  (SELECT count(*) FROM org.domains) AS domains,
  (SELECT count(*) FROM org.programme_families) AS families,
  (SELECT count(*) FROM org.levels) AS levels,
  (SELECT count(*) FROM org.unit_closure) AS unit_closure_rows;

