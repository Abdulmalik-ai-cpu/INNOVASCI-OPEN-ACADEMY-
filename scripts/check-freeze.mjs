#!/usr/bin/env node
// SM-K guard: no release inside a declared freeze window.
import { readFileSync, existsSync } from 'node:fs';

if (!existsSync('infra/freeze-windows.json')) {
  console.log('SM-K freeze guard: no freeze-windows.json; nothing to check.');
  process.exit(0);
}
const data = JSON.parse(readFileSync('infra/freeze-windows.json', 'utf8'));
const now = new Date();
const active = (data.windows || []).filter((w) => new Date(w.starts_at) <= now && now <= new Date(w.ends_at));
if (active.length) {
  console.error('SM-K freeze guard failed: a release is blocked by an active freeze window.');
  for (const w of active) console.error(` - ${w.starts_at} to ${w.ends_at}: ${w.reason}`);
  process.exit(1);
}
console.log('SM-K freeze guard passed.');
