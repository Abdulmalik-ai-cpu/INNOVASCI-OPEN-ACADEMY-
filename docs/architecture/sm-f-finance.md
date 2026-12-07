# SM-F Finance architecture

SM-F owns every amount of money that moves through the Academy. The database is the source of truth: a browser, an Edge Function or a scheduled job can ask for a money state change, but it cannot invent a price, a discount or a confirmed payment.

## Layers

| Layer         | Surface                                                              | Responsibility                                                                                                                                                                                  |
| ------------- | -------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Data          | `finance.*` tables                                                   | Fee versions, quotes, price locks, invoices, payments, receipts, credits, refunds, scholarships, promotions, sponsor invoices, cost register, payouts, reconciliation, disputes, gateway events |
| Rules         | `finance.*` functions                                                | The only price calculator, invoice issuer, payment confirmer, refund calculator, credit ledger, payout maker-checker and numbering counter                                                      |
| Browser       | `api.my_*`, `api.public_fees`, `api.sponsor_results`                 | Student, sponsor and public read models. No write surface                                                                                                                                       |
| Staff reports | `api.report_finance_*`                                               | SM-H reports over `reporting.finance_*` views                                                                                                                                                   |
| Guards        | `scripts/check-finance.mjs`, `scripts/check-finance-concurrency.mjs` | Static money rules and a real concurrent numbering test                                                                                                                                         |

## Core flow

1. `finance.fee_line_for()` chooses the most specific current fee line.
2. `finance.quote()` freezes the fee, FX rate and discounts for 24 hours. It is the only price calculator.
3. `finance.checkout()` creates an invoice and a pending payment, or settles a zero-value quote without a gateway.
4. `finance.process_payment_event()` or `finance.paystack_poll()` confirms the payment. The amount and currency must match the quote.
5. `finance.record_receipt()` creates a receipt. The numbering function is gap-free and safe under concurrency.
6. `finance.execute_refund()` pays the longer of the Academy band and the buyer-country minimum.
7. `finance.hold_fee()` and `finance.apply_credit()` move value without cash.
8. `finance.compute_run_cost()` and `finance.build_payout_batch()` pay the people who delivered the run.

## Roles

- The Finance Officer owns money state changes: quotes, invoices, confirmations, refunds, credits, reconciliation and payout preparation.
- The Academic Director approves fee changes over the threshold, ratifies scholarships and approves payouts.
- The Admission Officer may request a quote for an applicant.
- Students and sponsors read only their own money. A sponsor sees results only for consenting nominees.
- A DPO may read a payment only inside an open case, and the read is audited.

The row gate is RLS. The action gate is `core.has_role()`, `core.in_scope()` and `finance.is_finance_officer()`. A student cannot confirm a payment, mint a credit, set an exchange rate or issue a repeat invoice.

## Money rules

- Every fee, band, cap and date offset is a `platform.settings` value.
- The charge currency is NGN or USD. Any other currency is an indicative quote and cannot be charged.
- A fixed USD fee keeps its USD price and stores the market `USD/NGN` rate. NGN scholarships, promotions and credits are converted at that rate.
- A repeat of a failed level pays `finance.repeat.fee_pct` of the level fee. A `provisional_prepay` credit is applied to the repeat invoice.
- The course build fee is paid once, to the course owner, on the first completed run of a course.
- A referral credit is released only after the first payment clears the refund window, with a cap and a 12-month expiry.
- Promotions plus scholarships never exceed 100% of the fee. A referral credit does not stack with a promotion on one invoice.
- A payout batch needs final results, Gate L4, a separate preparer and approver, and a statement for every line.

## Gateway contract

Paystack posts a nested `charge.success` payload. `finance.process_payment_event()` reads `data.reference`, `data.amount`, `data.currency` and `data.status`, stores only sanitised fields, and rejects a bad signature, an unknown reference, a duplicate event, an amount mismatch or a currency mismatch. A rejected event leaves the payment pending. The 15-minute poll recovers a missed webhook.

The browser never sees the Paystack secret key and never posts a webhook. Card data is never stored in a table, a log or an event payload.

## Acceptance traceability

| Criterion                                                                                             | Implementation                                                                              | Test                                           |
| ----------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------- | ---------------------------------------------- |
| A card number never appears in a table, log or event                                                  | `finance.safe_event_payload()`, no card columns                                             | `10_finance_test.sql` sections 1 and 16        |
| Amount shown equals amount charged and stored FX; only NGN or USD is charged                          | `finance.quote()`, `finance.checkout()`, `finance.confirm_payment()`                        | Sections 2, 17 and 16                          |
| Replay is idempotent; poll recovers a missed webhook; bad signature is logged                         | `finance.process_payment_event()`, `finance.paystack_poll()`                                | Section 3                                      |
| A fee change never alters an existing invoice or price lock; over 20% needs approval                  | `finance.enforce_fee_line_change()`, `finance.lock_prices_for_enrolment()`                  | Section 4                                      |
| Access needs the instalment; reminders at 7, 3 and 1 days; restriction 3 days after due               | `finance.job_deadline_reminders()`, `finance.job_deadline_restrict()`                       | Section 5                                      |
| Refund is the longer of the band and country minimum; full refunds outside the band; 10 working days  | `finance.refund_band_pct()`, `finance.country_refund_min_pct()`, `finance.execute_refund()` | Section 6                                      |
| A D94 move never costs more; the difference is a credit; scholarships and referrals follow            | `finance.trg_student_move_price()`                                                          | Section 7                                      |
| Promotions plus scholarships cap at 100%; over 20% needs approval; referral does not stack            | `finance.quote()`, `finance.activate_promo_code()`                                          | Section 8                                      |
| Payout needs separate preparer and approver, Gate L4 and a statement per line                         | `finance.build_payout_batch()`, `finance.approve_payout_batch()`                            | Section 9                                      |
| Invoice and receipt numbers are gap-free under concurrency                                            | `finance.next_document_number()`                                                            | Section 10 and `check-finance-concurrency.mjs` |
| Daily reconciliation raises a case; a lost dispute restricts only after 7 days                        | `finance.daily_reconcile()`, `finance.job_apply_dispute_restrictions()`                     | Section 11                                     |
| Sponsor sees only consenting results; group rates at 5 and 10 seats                                   | `finance.sponsor_results()`, `finance.group_rate_pct()`                                     | Section 12                                     |
| Instructor, mentor and moderator pay matches the rate card, light mode, shared groups and premium cap | `finance.rate_for()`, `finance.compute_run_cost()`                                          | Sections 13 and 19                             |
| Only Finance reads payments; a DPO reads only inside an open case                                     | RLS policies, `finance.dpo_read_payment()`                                                  | Section 13                                     |

## Operational notes

The runbook is `docs/runbooks/finance.md`. It covers daily reconciliation, refunds, credits, repeats, payouts and month-end.

The database functions are the contract used by the gateway adapter, the scheduled jobs and SM-H. The adapter and scheduler are deployment glue; they must call these functions and must not duplicate their rules.
