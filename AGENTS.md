# InnovaSci Open Academy — Agent Notes

## Stack

- pnpm monorepo: Next.js apps under `apps/`, shared packages under `packages/`.
- Supabase (Postgres 17, Auth, Edge Functions) + Vercel.
- Database schemas: `core`, `org`, `academic`, `platform`, `delivery`, `assessment`. The exposed API schema is `api` only.

## Database

- Migrations: `supabase/migrations/0001_core_foundation.sql` through `0008_assessment.sql`. SM-D lives in `0007_learning_delivery.sql`; SM-E lives in `0008_assessment.sql`.
- Seed: `supabase/seed/seed.sql` (synthetic founder and settings), then `supabase/seed/0002_catalogue.sql` (3 domains, 33 families, 99 levels, intakes, 13-week calendar, nearest-family map), `supabase/seed/0003_admissions.sql` (admissions thresholds and public webinars), `supabase/seed/0004_delivery.sql` (delivery settings and the load-test record), and `supabase/seed/0005_assessment.sql` (assessment settings).
- `supabase/config.toml` sets `[db.seed].sql_paths`; `npx supabase db reset` applies all five seed files.
- Audit triggers call `core.audit()` with `auth.uid()`. Seed scripts that insert audited rows must set `request.jwt.claim.sub` and `request.jwt.claim.role` transaction-locally.
- pgTAP suites live in `supabase/tests/pgtap/`; run with `npx supabase db test` or `psql -f` against a seeded database. `06_delivery_test.sql` covers SM-D and `07_assessment_test.sql` covers SM-E.

## Guards

- `node scripts/check-secrets.mjs` — secret scan.
- `node scripts/check-rls.mjs` — every table has RLS; every function has `SET search_path`.
- `node scripts/check-migration-safety.mjs` — destructive migrations need `-- approved: reason`.
- `node scripts/check-export-registry.mjs` — personal-data tables are in `platform.export_registry`.
- `node scripts/check-consent-purposes.mjs`, `check-retention-registry.mjs`, `check-freeze.mjs`.
- `node scripts/check-admissions.mjs` — SM-C tables are row-gated, the browser surface is `api` only, and admissions thresholds are seeded.
- After changing migrations: `node scripts/check-drift.mjs --update`.

## Rules that shape the code

- Every threshold, fee, cap and date offset is a `platform.settings` value.
- Staff authorisation goes through `core.has_role()` and `core.in_scope()`; RLS is the row gate.
- No student is moved without a recorded answer; silence defers with the fee held.
- A run is activated only from the approved run list, with published content and at least one paid student.
- Student and staff exports read only `platform.export_registry` tables.
