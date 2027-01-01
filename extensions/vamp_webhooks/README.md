# Durable webhooks

[Install `vamp_webhooks` v0.0.1](https://vampiric.dev/ecosystem/webhooks/) with `vamp add webhooks` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This Blood package accepts signed test events and records deliveries. The [Web consumer](../../framework/test/fixtures/webhooks/consumer_tests.blood.in) is an executable example. The package has no live HTTP transport.

## Receive an event

Apply `vamp_webhooks.schema(false)` in a new SQLite migration. Install the Web job schema in the same database. SQLite is the tested target. The PostgreSQL identity variant is unverified.

Bind `vamp_webhooks.Queue.enqueue` to `vamp_server.enqueue_in` using the supplied transaction. Pass only the receipt ID to a job. Propagate any failure so both writes roll back. Wake workers after commit if desired. Polling remains authoritative.

Choose the adapter, endpoint, account, mode and secret from trusted application configuration. Pass the unchanged request body, headers and current Unix seconds to `stripe` or `resend`. Verification uses the existing provider packages. The Connect envelope must match the configured account. Separate live and test configuration and storage. These fixtures authorize no live transactions.

The unique key is provider, account and upstream event ID. A byte-identical redelivery returns the existing receipt with `created` set to false. A changed body conflicts. Keep payloads in private storage, restrict reader access and set a retention policy. Only an application job that checks the current account and reconciles authoritative state can change an entitlement.

## Deliver a notification

1. Call `register` for a trusted account and destination name. Resolve names to configured transports in application code. Events cannot provide a target URL.
2. In the same transaction as the domain change call `schedule` with a stable event ID and an allowlisted public projection of at most 64 KiB.
3. Call `claim(account, destination, now)` to reserve one due record. Send outside the transaction. Use the event ID as the receiver's deduplication key. Disabling a destination blocks new claims. It cannot recall a request already in flight.
4. Call `finish` with `Accepted`, `Retry` or `Rejected`. A retry waits ten seconds. A missing response expires after thirty seconds. A late completion cannot finish another attempt. Three unsuccessful attempts or a permanent rejection park the record.
5. Bind `ReplayPolicy` to a fresh permission check in the application transaction. Only a parked delivery at an enabled destination can be replayed. A replay gives it a new budget while retaining its ID, payload and attempt history.

Delivery is at least once. The example receiver records deduplication and applies a strictly newer revision together. A delayed notification cannot replace newer state.

## Verify locally

Use Blood 0.0.24. From this directory run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen` and `blood test --frozen --engine native`. From `framework/` run `blood test --frozen --engine native test/webhook_tests.blood`. The disposable app resolves its dependencies offline using the package lock and the local cache. The tests use fictional data, recorded signatures, SQLite and an in-process receiver.
