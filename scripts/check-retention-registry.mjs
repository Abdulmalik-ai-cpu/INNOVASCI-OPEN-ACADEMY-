#!/usr/bin/env node
// SM-K guard: the confirmed retention periods exist and the sweep is present.
import { readFileSync } from 'node:fs';

const sql = readFileSync('supabase/migrations/0005_infrastructure_security_compliance.sql', 'utf8');
const required = [
  /'delivery',\s*'session_recordings',\s*'created_at',\s*365/,
  /'assessment',\s*'exam_recordings',\s*'created_at',\s*180/,
  /'assessment',\s*'exam_instances',\s*'created_at',\s*730/,
];
const missing = required.filter((re) => !re.test(sql));
const hasSweep = /CREATE OR REPLACE FUNCTION platform\.retention_sweep/.test(sql);

if (missing.length || !hasSweep) {
  console.error('SM-K retention guard failed:');
  if (missing.length) console.error(' - confirmed retention rows are missing');
  if (!hasSweep) console.error(' - platform.retention_sweep is missing');
  process.exit(1);
}
console.log('SM-K retention guard passed.');
