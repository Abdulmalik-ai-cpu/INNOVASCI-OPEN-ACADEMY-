#!/usr/bin/env node
// SM-K guard: every table that holds a person id is in the export registry.
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const dir = 'supabase/migrations';
const files = readdirSync(dir).filter((f) => f.endsWith('.sql')).sort();
const text = files.map((f) => readFileSync(join(dir, f), 'utf8')).join('\n');

const registered = new Set();
for (const m of text.matchAll(/\('([a-z_]+)',\s*'([a-z_]+)',\s*'(?:user_id|student_id|actor_user_id)'/g)) {
  registered.add(`${m[1]}.${m[2]}`);
}

const personTables = new Set();
const tableRe = /CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?([a-z_]+)\.([a-z_]+)\s*\(([\s\S]*?)\n\);/gi;
for (const m of text.matchAll(tableRe)) {
  const [, schema, table, body] = m;
  if (['auth', 'api', 'extensions'].includes(schema)) continue;
  if (/\b(user_id|student_id|actor_user_id)\b/.test(body)) personTables.add(`${schema}.${table}`);
}

const missing = [...personTables].filter((t) => !registered.has(t));
if (missing.length) {
  console.error('SM-K export registry guard failed. Register these tables in platform.export_registry:');
  for (const t of missing) console.error(' - ' + t);
  process.exit(1);
}
console.log(`SM-K export registry guard passed (${personTables.size} personal-data tables registered).`);
