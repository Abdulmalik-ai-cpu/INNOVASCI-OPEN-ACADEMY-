#!/usr/bin/env node
// SM-K guard: the committed migration manifest matches the migration files.
import { readdirSync, readFileSync, writeFileSync, existsSync, mkdirSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { join } from 'node:path';

const dir = 'supabase/migrations';
const manifestPath = 'infra/schema-manifest.json';
const manifest = {};
for (const file of readdirSync(dir).filter((f) => f.endsWith('.sql')).sort()) {
  manifest[file] = createHash('sha256').update(readFileSync(join(dir, file))).digest('hex');
}

if (process.argv.includes('--update')) {
  mkdirSync('infra', { recursive: true });
  writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + '\n');
  console.log('SM-K drift manifest updated.');
  process.exit(0);
}

if (!existsSync(manifestPath)) {
  console.log('SM-K drift guard: no manifest yet; run node scripts/check-drift.mjs --update.');
  process.exit(0);
}

const committed = JSON.parse(readFileSync(manifestPath, 'utf8'));
const problems = [];
for (const [file, hash] of Object.entries(manifest)) {
  if (!committed[file]) problems.push(`new migration not in manifest: ${file}`);
  else if (committed[file] !== hash) problems.push(`changed migration not in manifest: ${file}`);
}
for (const file of Object.keys(committed)) {
  if (!manifest[file]) problems.push(`manifest lists a removed migration: ${file}`);
}

if (problems.length) {
  console.error('SM-K drift guard failed. Run: node scripts/check-drift.mjs --update');
  for (const p of problems) console.error(' - ' + p);
  process.exit(1);
}
console.log('SM-K drift guard passed.');
