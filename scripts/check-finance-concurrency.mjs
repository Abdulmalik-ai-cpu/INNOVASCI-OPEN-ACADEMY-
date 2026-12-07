#!/usr/bin/env node
// SM-F guard: invoice and receipt counters stay gap-free under concurrent calls.
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';

const execFileAsync = promisify(execFile);
const CONCURRENCY = 16;
const DOC_TYPE = 'finance-concurrency-ci';

function fail(message) {
  console.error(`SM-F concurrency guard failed: ${message}`);
  process.exit(1);
}

const containers = (
  await execFileAsync('docker', [
    'ps',
    '--filter',
    'name=supabase_db_',
    '--format',
    '{{.Names}}',
  ])
).stdout
  .split('\n')
  .map((name) => name.trim())
  .filter(Boolean);

if (containers.length !== 1) {
  fail(`expected one local Supabase database container, found ${containers.length}`);
}

const container = containers[0];
const psql = (sql) =>
  execFileAsync(
    'docker',
    ['exec', container, 'psql', '-U', 'postgres', '-d', 'postgres', '-tAc', sql],
    { maxBuffer: 1024 * 1024 }
  );

await psql(`DELETE FROM finance.number_sequences WHERE doc_type = '${DOC_TYPE}'`);

const results = await Promise.all(
  Array.from({ length: CONCURRENCY }, () =>
    psql(`SELECT finance.next_document_number('${DOC_TYPE}', 'CNC', now())`)
  )
);

const numbers = results.map((result) => result.stdout.trim()).filter(Boolean);
if (numbers.length !== CONCURRENCY) {
  fail(`expected ${CONCURRENCY} numbers, received ${numbers.length}`);
}

const unique = new Set(numbers);
if (unique.size !== CONCURRENCY) {
  fail(`duplicate numbers issued: ${numbers.join(', ')}`);
}

const sequences = numbers
  .map((number) => Number.parseInt(number.split('/')[2], 10))
  .sort((a, b) => a - b);

if (sequences[0] !== 1 || sequences[sequences.length - 1] !== CONCURRENCY) {
  fail(`sequence did not start at 1 and end at ${CONCURRENCY}: ${sequences.join(', ')}`);
}

for (let i = 1; i < sequences.length; i += 1) {
  if (sequences[i] !== sequences[i - 1] + 1) {
    fail(`gap in sequence: ${sequences.join(', ')}`);
  }
}

const { stdout } = await psql(
  `SELECT last_value FROM finance.number_sequences WHERE doc_type = '${DOC_TYPE}'`
);
if (Number.parseInt(stdout.trim(), 10) !== CONCURRENCY) {
  fail(`counter ended at ${stdout.trim()}, expected ${CONCURRENCY}`);
}

console.log(
  `SM-F concurrency guard passed (${CONCURRENCY} concurrent calls, unique and gap-free).`
);
