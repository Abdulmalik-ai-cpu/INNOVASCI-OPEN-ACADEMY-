#!/usr/bin/env node
// SM-K guard: every optional use has a consent purpose and a require_consent function.
import { readFileSync } from 'node:fs';

const sql = readFileSync('supabase/migrations/0005_infrastructure_security_compliance.sql', 'utf8');
const required = ['marketing', 'alumni_directory', 'session_voice_video', 'exam_face_check', 'portfolio_sharing', 'grade_display', 'sponsor_result_sharing'];
const missing = required.filter((p) => !new RegExp(`\\('${p}',`).test(sql));
const hasRequire = /CREATE OR REPLACE FUNCTION platform\.require_consent/.test(sql);

if (missing.length || !hasRequire) {
  console.error('SM-K consent guard failed:');
  if (missing.length) console.error(' - missing purposes: ' + missing.join(', '));
  if (!hasRequire) console.error(' - platform.require_consent is missing');
  process.exit(1);
}
console.log('SM-K consent guard passed.');
