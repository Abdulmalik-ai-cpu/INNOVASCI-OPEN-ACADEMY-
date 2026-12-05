#!/usr/bin/env node
// SM-K guard: destructive migrations need an approved note.
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const dir = 'supabase/migrations';
const failures = [];
for (const file of readdirSync(dir).filter((f) => f.endsWith('.sql')).sort()) {
  const lines = readFileSync(join(dir, file), 'utf8').split('\n');
  lines.forEach((line, i) => {
    const destructive = /^\s*(DROP\s+TABLE|DROP\s+COLUMN|TRUNCATE)\b/i.test(line)
      || (/^\s*DELETE\s+FROM\b/i.test(line) && !/%I/.test(line));
    if (!destructive) return;
    const approved = lines.slice(Math.max(0, i - 3), i).some((l) => /--\s*approved:/i.test(l));
    if (!approved) failures.push(`${file}:${i + 1}: ${line.trim()}`);
  });
}

if (failures.length) {
  console.error('SM-K migration safety guard failed (add a "-- approved: reason" note):');
  for (const f of failures) console.error(' - ' + f);
  process.exit(1);
}
console.log('SM-K migration safety guard passed.');
