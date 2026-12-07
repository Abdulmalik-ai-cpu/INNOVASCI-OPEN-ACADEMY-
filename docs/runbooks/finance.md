# Finance runbook (SM-F)

This runbook covers the money system in `finance.*` and the reports exposed through `api.report_finance_*`. The database is the source of truth. The browser never writes a fee, a discount or a payment status directly.

## Roles and separation of duties

| Role              | May do                                                                                                     | May not do                                                                            |
| ----------------- | ---------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| Finance Officer   | Quote, issue invoices, confirm payments, refund, hold and apply credits, reconcile, prepare payout batches | Approve the payout batch they prepared; approve a fee change over the threshold alone |
| Academic Director | Approve fee changes over `finance.fee.change.approval_pct`, approve payouts, ratify scholarships           | Confirm a payment or prepare the same payout batch                                    |
| Admission Officer | Request a quote for an applicant                                                                           | Change a fee or confirm money                                                         |
| Student / sponsor | Read their own quotes, invoices, payments, receipts, credits and statements                                | Read another person's money, set an exchange rate, issue a credit                     |

Staff authorisation uses `core.has_role()` and `core.in_scope()`. Row-level security is the row gate. Every write is audited through `core.audit()`.

## Money rules

- Every fee, band, cap and offset is a `platform.settings` value. Do not hard-code money in an application.
- The base currency is `finance.currency.base` (NGN). The allowed charge currencies are `finance.currency.allowed` (NGN and USD). Any other currency is an indicative quote only.
- A fixed USD fee line is charged in USD and stores the market `USD/NGN` rate on the quote and payment. Scholarships, promotions and credits held in NGN are converted at that rate.
- A repeat of a failed level is charged at `finance.repeat.fee_pct` (50%) of the level fee. `finance.issue_repeat_invoice()` creates the repeat invoice and applies available `provisional_prepay` credits.
- The course build fee is `rate_card.build_fee` (NGN 50,000). It is added once to the first completed run of a course, to the course owner, inside `finance.compute_run_cost()`.
- Credits are non-cash, expire after `finance.credit.expiry_months` (12 months), and apply oldest first. A referral credit never stacks with a promotion on one invoice.
- Refunds use the greater of the Academy band and the country minimum. A full refund outside the band is allowed only for postponement, consolidation, duplicate payment or dispute.
- A payout batch needs final results, Gate L4, and a different person to prepare and approve it. Every payout line has a statement.

## Payment events

Paystack posts a nested payload:

```json
{
  "event": "charge.success",
  "data": {
    "reference": "gateway-reference",
    "amount": 5000000,
    "currency": "NGN",
    "status": "success"
  }
}
```

`finance.process_payment_event(event_id, gateway, signature_ok, payload)`:

1. Rejects a duplicate `event_id`.
2. Stores only the sanitised fields from `finance.safe_event_payload()`; card data and the raw nested object are not stored.
3. Rejects a bad signature.
4. Rejects an unknown reference.
5. Rejects an amount or currency that differs from the quote. The payment stays pending and the event records `amount_mismatch` or `currency_mismatch`.
6. Confirms the payment exactly once. The amount shown to the student equals the amount charged.

The browser must never call this function. It is for the gateway adapter or the Finance Officer only.

## Reports for SM-H

The `api.report_finance_*` views are the staff-facing surface:

- `report_finance_revenue_by_intake`
- `report_finance_repeat_revenue`
- `report_finance_refunds_by_basis`
- `report_finance_credits_outstanding`
- `report_finance_reconciliation_ageing`
- `report_finance_dispute_outcomes`
- `report_finance_scholarship_spend`
- `report_finance_run_cost`
- `report_finance_run_margin`
- `report_finance_payout_totals`

The views are `security_invoker`, so RLS decides which rows a viewer may see. Finance and the Academic Director see the full picture; other staff see only rows they are entitled to.

## Daily checks

1. Open `api.report_finance_reconciliation_ageing`. Resolve every `0-2 days` item first. Assign an owner to anything older than two days.
2. Check `finance.payment_events` for `rejected_bad_signature`, `unknown_reference`, `amount_mismatch`, `currency_mismatch` and `invalid_payload`.
3. Check `finance.disputes` for open items and confirm `access_unchanged_until` has not passed.
4. Check `finance.payments` for pending payments older than `finance.payment.poll_minutes`.

## Refund procedure

1. Open the payment and choose the band (`full_before_start`, `first_two_weeks`, `after`) or a full-refund basis.
2. Call `finance.refund_quote(payment_id, basis)` and read the amount and the country minimum.
3. Record the approval. The refund is due within `finance.refund.execute_working_days` (10 working days).
4. Execute the refund and record the reference. The refund is not a credit and does not restore access.

## Credit procedure

1. Use `finance.hold_fee()` only for a confirmed payment and a recorded reason (leave, deferral, provisional prepay, move difference).
2. The credit expiry is `finance.credit.expiry_months` unless a shorter period is recorded.
3. Apply a credit with `finance.apply_credit(invoice_id, credit_id)`. The credit belongs to the person on the invoice. Never move a credit to another person.
4. A referral credit is released only after the first payment clears the refund window, within the cap and before the 12-month expiry.

## Repeat procedure

1. The student needs a failed attempt at the level and an application and enrolment for the repeat run.
2. Finance calls `finance.issue_repeat_invoice(application_id, level, due_on)`.
3. The invoice is 50% of the level fee. Any `provisional_prepay` credit is applied oldest first.
4. If the repeat run is full, keep the repeat fee held as a credit and issue the invoice when a seat opens.

## Payout procedure

1. Run `finance.compute_run_cost(run_id)` after the final result date. Confirm the direct costs and the build fee.
2. Prepare the batch with `finance.build_payout_batch(run_id)`.
3. A different Academic Director approves it with `finance.approve_payout_batch(batch_id)` after Gate L4.
4. Finance records the bank file reference with `finance.pay_payout_batch(batch_id, bank_file_ref)`.
5. Every payee gets a statement. Statements are in `api.my_payout_statements` for the payee and in the payout report for Finance.

## Month-end procedure

1. Reconcile every settlement. Every open item has an owner and a resolution.
2. Review `report_finance_revenue_by_intake`, `report_finance_refunds_by_basis` and `report_finance_scholarship_spend`.
3. Review `report_finance_run_margin`. Investigate any run with a negative margin.
4. Review `report_finance_credits_outstanding` and expire credits past their date.
5. Confirm every payout batch is paid or has a recorded reason for remaining open.

## Tests and guards

Run these before merging a finance change:

```bash
npx supabase db reset
npx supabase test db
node scripts/check-finance.mjs
node scripts/check-finance-concurrency.mjs
node scripts/check-drift.mjs
```

`10_finance_test.sql` covers the acceptance criteria: quote and checkout, amount shown equals charged, refunds, credits, promotions and scholarships, group and sponsor money, reconciliation and disputes, final-result payouts, Gate L4, maker-checker, gap-free numbering, payment privacy, the repeat fee, the build fee and the SM-H reports. `check-finance-concurrency.mjs` opens 16 concurrent database sessions and proves the numbering is unique and gap-free.
