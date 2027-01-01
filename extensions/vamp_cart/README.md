# Quotes and inventory holds

[Install `vamp_cart` v0.0.1](https://vampiric.dev/ecosystem/cart/) with `vamp add cart` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This package manages inventory for sandbox checkout. Prices and amounts use integer minor units. A shop chooses one three-letter currency per quote. The [stationery app](../../framework/test/fixtures/cart/consumer_tests.blood.in) provides a fictional catalog, a volume discount and a fixed delivery charge.

## Checkout

1. Authorize the shop, buyer and unique order ID on the server. Decode only variant IDs and quantities with the [nested form](../../framework/web/CRUD.md). Use one to sixteen distinct lines and quantities from 1 to 99.
2. Bind `vamp_cart.Pricing` to trusted application data. Call `quote` inside a transaction. Each listed variant supplies its own currency, unit price and provider price ID. The application sets the quote expiry. Store the quote on the server.
3. Call `reserve` before contacting the provider. This recalculates the full quote, including the current discount and delivery. The hold and inventory deductions commit together. The hold can last at most one hour. A repeated reservation with identical inputs returns false. A changed or expired offer requires a fresh quote.
4. Use the order reference as a provider idempotency key. Use configured provider prices for each item and delivery. Call `attach` to bind the sandbox session. Schedule an expiry even if session creation fails.
5. Accept signed notifications through [webhooks](../vamp_webhooks/README.md). In the job, load the order in the provider account's scope and fetch the current checkout independently. Pass the verified test evidence to `confirm`. Only an active reservation with matching reference, session, currency and total can insert a fulfillment record.
6. Handle a verified cancellation with `cancel` or a timer with `expire`. At the exact hold deadline, expiry wins. A late payment does not recreate inventory or fulfillment. Route it to an application-owned review or refund process.

The fulfillment table records one local intent per order. Shipping, tax, refunds and live payments are outside this package. The tested database is SQLite.

## Verify

Use Blood 0.0.24. Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen` and `blood test --frozen --engine native` here. After caching the webhook package dependencies run `blood test --frozen --engine native test/cart_tests.blood` from `framework/`. The trial uses two connections, a start barrier, one remaining variant and a stubbed Stripe checkout.
