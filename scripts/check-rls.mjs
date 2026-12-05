#!/usr/bin/env node
// SM-K guard: every table has RLS; every function has a fixed search_path.
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const dir = 'supabase/migrations';
const files = readdirSync(dir).filter((f) => f.endsWith('.sql')).sort();
const text = files.map((f) => readFileSync(join(dir, f), 'utf8')).join('\n');

const failures = [];
const tables = [...text.matchAll(/CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?([a-z_]+)\.([a-z_]+)/gi)];
for (const m of tables) {
  const [, schema, table] = m;
  const enable = new RegExp(`ALTER\\s+TABLE\\s+${schema}\\.${table}\\s+ENABLE\\s+ROW\\s+LEVEL\\s+SECURITY`, 'i');
  if (!enable.test(text)) failures.push(`table ${schema}.${table} has no ENABLE ROW LEVEL SECURITY`);
}

const funcs = [...text.matchAll(/CREATE\s+(?:OR\s+REPLACE\s+)?FUNCTION\s+([a-z_]+)\.([a-z_]+)\s*\(/gi)];
for (const m of funcs) {
  const start = m.index;
  const end = text.indexOf('$$;', start);
  const body = end === -1 ? text.slice(start) : text.slice(start, end + 3);
  if (!/SET\s+search_path\s*=/i.test(body)) {
    failures.push(`function ${m[1]}.${m[2]} has no SET search_path`);
  }
}

if (failures.length) {
  console.error('SM-K RLS/search_path guard failed:');
  for (const f of failures) console.error(' - ' + f);
  process.exit(1);
}
console.log(`SM-K RLS guard passed (${tables.length} tables, ${funcs.length} functions).`);
