# Dispatch

A fictional carrier marks a shipment collected. A partner creates and reads its own shipments, pulls events and acknowledges each delivery attempt. Partners can retry pickup after a lost acknowledgement. The receiver records the stable event ID and the business change in one SQLite transaction.

## Generate a local trial

Use the development Vamp CLI built against this checkout, Blood 0.0.24 and a populated package cache. Start in the Web checkout with a fresh working directory.

```sh
web="$PWD"
work=$(mktemp -d)
(cd "$work" && vamp new dispatch --api --local "$web/framework/web")
(cd tools/dispatch && blood run main.blood -- "$web" "$work/dispatch")
cd "$work/dispatch"
blood pkg lock --offline
vamp check
vamp test test/shipments_tests.blood
mkdir -p tmp/bin
blood build dispatch.reference.main --frozen -o tmp/bin/reference
tmp/bin/reference > tmp/shipments.json
vamp build --release
```

The [installer](../../tools/dispatch/main.blood) targets a new API project only. It registers the [routes](config/routes/shipments.blood), migrations 001 and 002 and the local 0.0.1 sources for [OpenAPI](../../extensions/vamp_openapi) and [Webhooks](../../extensions/vamp_webhooks). OpenAPI needs no capabilities. Webhooks gets Clock, Fs, Net, Process, Random, Scheduler and Stdio. Keep the four published operations in [reference.blood](reference.blood) and the carrier-only scan in the application. The contract generator stays outside the service payload.

## Test the two sides

From `framework/`, set `VAMP_CLI` to the absolute development executable and run `blood test --engine native --frozen test/partner_service_tests.blood`. The [test client](../../framework/test/partner_service_tests.blood) follows the exported methods, paths, response codes and validation schema. It provisions separate random test credentials for the two partners and the carrier, stores only digests and runs the moved service without development tools. A new database grants nobody access.

The trial uses private loopback requests and disposable databases. The test expires a missing acknowledgement's lease explicitly. A second carrier scan must leave one queued event, a second pickup must deliver the same event and only the current attempt can acknowledge it. The partner receives one change. Production identity provisioning, live carrier traffic and push delivery are outside this example.
