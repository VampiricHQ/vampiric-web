# Paper mill

Paper mill sells notebooks with two covers. Its public landing page contains links to both editions. Prices come from the server. Two shoppers can review the same book before either one pays.

## Try a purchase

Use Blood 0.0.24, Vamp CLI 0.0.19 and a matching Chromium and ChromeDriver pair. Set `VAMP_CLI` to the absolute CLI executable path if needed. From `framework/` run the following command with the pinned Blood dependencies cached.

```text
blood test --frozen --engine native test/storefront_tests.blood
```

The [test](../../framework/test/storefront_tests.blood) calls the [fresh app helper](../../framework/test/application_trial_tests.blood). It generates a SQLite project named `storefront`, copies this overlay, adds [vamp_cart](../../extensions/vamp_cart/README.md) as a local workspace member and registers the [routes](config/routes/shop.blood), [schema and seed](database/changes/001_shop.blood). It tests the generated app, builds a release, moves the packaged files and runs with an empty tool path.

The release's `export-shop` command writes only `site/index.html`. The server reads the exported bytes once at startup and serves them at `/`. The trial compares the HTTP response with the file and opens the shop in Chromium with scripts disabled. It provisions two random shop sessions directly in the disposable database.

## Follow an order

1. Open `/en/books/1/` in both sessions. The [product reader](app/data/order.blood) checks current listing status and price before reusing a cached page. The public HTML includes a generic form. The cache holds no cookie, quote, purchase or buyer-specific state.
2. Add one book in each session. Each basket is a separate server-side quote in Canadian cents. A price change invalidates both quotes. Revisit the book, add it again and explicitly confirm the new total.
3. Close the browser on the payment page before following the return link. The return redirect can only open order history. Only a recorded sandbox payment can settle the hold. The callback carries an opaque ticket for a separately provisioned record. A second delivery has no further effect.
4. Open `/orders` and follow the receipt. Requests without the buyer's session receive a 404. [Private handlers](app/actions/shop.blood) set `private, no-store`.

This trial models a one-item basket, a small fixed catalog and a local payment recorder. The separate [cart consumer](../../framework/test/fixtures/cart/consumer_tests.blood.in) exercises a signed provider fixture, reservation races and expiration. Production checkout needs real session management, authenticated delivery, a sweeper for abandoned holds and its own tax and shipping policies.
