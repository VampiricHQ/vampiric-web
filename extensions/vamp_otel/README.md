# Export a bounded service event stream

[Install `vamp_otel` v0.0.1](https://vampiric.dev/ecosystem/otel/) with `vamp add otel` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This package uses Blood 0.0.30 to create OTLP JSON for traces, logs and gauges.
It has no network capability, configured destination or background sender.
The app selects a collector explicitly. See the
[isolated consumer](../../framework/test/fixtures/telemetry/consumer_tests.blood.in)
for an in-process recording collector and a simulated outage.

## Add the local package

Copy `package.blood` and `export.blood` into a workspace member such as
`vendor/vamp_otel`. Add the member to `workspace.blood` and
`Dep { name: "vamp_otel", caps: [] }` to the app's dependencies. Refresh
the app lock with `blood pkg lock`. The package requires no setup actions,
additional grants or database migrations.

## Export from a dedicated consumer

1. Give `vamp_web.ServiceEvents.Recording` bounded span and failure channels.
   Keep handlers on the producer side. If a channel fills, the producer drops
   a sample and increments `vamp_web.ServiceEvents.dropped()`.
2. On one separate consumer, create `vamp_otel.Exporter.new(process)` with a
   nonzero process prefix unique to this event stream. Use a single exporter
   per prefix. Supply Unix nanoseconds for observations and elapsed nanoseconds
   from the monotonic clock. A process-local sequence identifies individual
   spans. The trace ID contains the prefix and the request ID in hexadecimal.
   Use opaque internal numbers. Both values remain recoverable. Correlation
   is local to this producer and excludes inbound distributed trace context.
3. Provide `vamp_otel.Collector` and drain both channels. `post(path, json)`
   receives `/v1/traces`, `/v1/logs` or `/v1/metrics`. Return true only on
   acceptance. For a remote collector, the host is responsible for transport,
   authentication, deadlines and checking for partial success. Never run this
   callback in a request handler or queue worker.
4. Supply a snapshot of a single queue through `queue`. The five gauges
   report pending depth, running leases, blocked count, oldest known wait
   in seconds and paused state. Separate collectors can distinguish queues
   without turning arbitrary queue names into labels. Supply nonnegative
   values. Blocked work is a subset of pending work and includes every
   pending job when paused. An empty queue has zero wait. Running leases
   are counted separately.

At most two attributes are allowed per record. Operation names, outcomes
and severity are closed enums. Failure text, source locations, query data,
job input and user-supplied labels have no field. Queue snapshots carry no
attributes. Invalid observations, missing request IDs and collector refusal
increment `Exporter.dropped` once per rejected document. The next sample is
independent. The package stores no retry queue. Track exporter drops
separately from events lost on the producer's channels.

## Verify locally

Run these checks in this directory.

```sh
blood check --frozen
blood lint --frozen
blood test --frozen --engine vm
blood test --frozen --engine native
```

The [package tests](export_tests.blood) compare complete JSON documents
and exercise invalid samples, sequence exhaustion, refusal and recovery.
From `framework/`, run `blood test --engine native test/operations_tests.blood`
for the Web trial. No live collector or published package is required.
