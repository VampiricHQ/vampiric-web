# Subscription history for a sandbox order

[Install `vamp_billing` v0.0.1](https://vampiric.dev/ecosystem/billing/) with `vamp add billing` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

Use this Blood package to compare an independently fetched subscription with a server-owned order. The [membership example](../../examples/memberships/billing/reconcile.blood) supplies the checkout reader and the access rule. The package has no payment client or credential handling. It rejects live snapshots.

## Record and reconcile

1. Add `vamp_billing.schema()` to a migration in the application's database. Use `expect(tx, tenant, order, terms)` with trusted IDs, the provider account, customer, checkout, subscription, order reference, lowercase currency and total in minor units. Repeating identical terms is safe. A checkout or subscription cannot back another order on the same account.
2. Fetch current provider state outside the write transaction. Check the returned account, resource IDs, mode and payment evidence. Keep credentials and raw event bodies out of the log. The example uses the existing Stripe test client for checkout details and a separate recorded subscription. The latter supplies customer, revision and dates.
3. In a write transaction call `reconcile(tx, tenant, order, snapshot, now)`. Use one consistent time unit for all dates. The result is true for a new period and false for a previously stored revision. Changed terms, live data, conflicting revisions, future observations and inconsistent effective dates fail. A late renewal can fill a gap before a cancellation.
4. Read `as_of(tx, tenant, order, now)` to project the latest effective revision, or no period before the first one. Keep membership checks, trials, grace periods and renewal policy in the app. The example treats the end of a period as exclusive. It admits a current trial or paid period and denies overdue, cancelled and refunded periods.
5. Periodically read current snapshots for known subscriptions, even without a webhook. A current snapshot restores the current decision. Reconstructing missing historical periods requires obtaining those revisions separately.

This version records a single subscription and price per order. A price change or replacement subscription needs a new binding. It has no proration, tax, exchange-rate or live-provider logic. SQLite is the tested backend.

## Verify

Run these checks here with Blood 0.0.24.

```sh
blood check --frozen
blood lint --frozen
blood test --frozen
blood test --frozen --engine native
```

The [Web integration](../../framework/test/billing_tests.blood) builds a disposable consumer from this package, the [webhook package](../vamp_webhooks/README.md), the Web job queue and the membership checkout migration. Run `blood test --frozen --engine native test/billing_tests.blood` from `framework/` after caching the webhook dependencies. Use `VAMP_EXAMPLE_SOURCES` to point a separate CLI workspace at this checkout's `examples/` directory. The checkout HTTP client is stubbed throughout.
