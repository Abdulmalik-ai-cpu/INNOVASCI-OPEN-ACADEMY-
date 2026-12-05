#!/usr/bin/env node
// SM-C guard: admissions tables are row-gated, the browser surface is api only,
// and the thresholds live in platform.settings rather than in code.
import { readFileSync } from 'node:fs';

const migration = readFileSync('supabase/migrations/0006_admissions.sql', 'utf8');
const seed = readFileSync('supabase/seed/0003_admissions.sql', 'utf8');
const config = readFileSync('supabase/config.toml', 'utf8');

const failures = [];

const tables = [...migration.matchAll(/CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?admissions\.([a-z_]+)\s*\(/gi)]
  .map((m) => m[1]);
for (const table of tables) {
  const re = new RegExp(`ALTER\\s+TABLE\\s+admissions\\.${table}\\s+ENABLE\\s+ROW\\s+LEVEL\\s+SECURITY`, 'i');
  if (!re.test(migration)) failures.push(`admissions.${table} has no RLS enable statement`);
}

const money = /CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?admissions\.[a-z_]+\s*\(([\s\S]*?)\n\);/gi;
for (const m of migration.matchAll(money)) {
  const body = m[1];
  if (/\b(price|amount|fee|discount|total|cost)\w*\s+(numeric|decimal|money)/i.test(body)) {
    failures.push('an admissions table stores a money value; Finance owns prices and invoices');
  }
}

const requiredSettings = [
  'admissions.min_age',
  'admissions.document.allowed_mimes',
  'admissions.document.max_size_mb',
  'admissions.document.required_groups',
  'admissions.readiness.min_speed_mbps',
  'admissions.readiness.min_memory_mb',
  'admissions.leave.max_runs',
  'admissions.leave.void_before_week',
  'admissions.readmission.credit_months',
  'student.id.prefix',
  'student.id.digits'
];
for (const key of requiredSettings) {
  if (!seed.includes(key) && !migration.includes(key)) failures.push(`setting ${key} is not seeded`);
}

const schemaLine = config.match(/^schemas\s*=\s*\[([^\]]*)\]/m);
if (!schemaLine) {
  failures.push('config.toml has no schemas line');
} else if (/admissions/.test(schemaLine[1])) {
  failures.push('the admissions schema must not be exposed by PostgREST');
}

const registered = new Set(
  [...migration.matchAll(/\('admissions',\s*'([a-z_]+)',\s*'[a-z_]+'/g)].map((m) => m[1])
);
for (const table of ['leads', 'enrolments', 'advanced_standing', 'family_changes', 'leave_cases', 'readmission_cases']) {
  if (!registered.has(table)) failures.push(`admissions.${table} is not in platform.export_registry`);
}

if (failures.length) {
  console.error('SM-C admissions guard failed:');
  for (const f of failures) console.error(' - ' + f);
  process.exit(1);
}

console.log(`SM-C admissions guard passed (${tables.length} tables, ${requiredSettings.length} settings).`);
