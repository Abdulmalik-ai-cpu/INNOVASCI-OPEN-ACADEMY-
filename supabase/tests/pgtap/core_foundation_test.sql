-- pgTAP Tests for Core Foundation (SM-A)
-- Run with: pnpm test:db
BEGIN;

SELECT
  plan (1);

-- Test that pgTAP is available
SELECT
  has_extension ('pgtap', 'pgTAP extension is installed');

SELECT
  *
FROM
  finish ();

ROLLBACK;
