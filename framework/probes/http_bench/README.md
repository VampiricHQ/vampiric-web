# HTTP benchmark probe

Minimal Vampiric app used by the [HTTP framework benchmark](../../../benchmarks/http/README.md).
Both modes use the same route IDs and response functions.

- Default of six [parallel listeners](../../server/README.md#parallel-listeners-for-short-requests) with 256 connections each
- `GET /json`: 27-byte typed JSON body
- `GET /html`: 128-byte HTML literal
- unknown paths: 404

Build from `framework/`:

```sh
blood build --release http_bench.main -o ../benchmarks/http/apps/vampiric_bench/vampiric_bench
```

Run either command from the framework workspace. Stop one with SIGTERM or
Ctrl-C before starting the next.

```sh
../benchmarks/http/apps/vampiric_bench/vampiric_bench --port 4101 --reactors 6
../benchmarks/http/apps/vampiric_bench/vampiric_bench --port 4101 --workers 8 --max-in-flight 256
```

The first keeps routing and rendering on the listener tasks. Set
`--reactors 1` to isolate the cost of a single listener. The second restores
the original single listener, eight offload workers and 256 total slots.
The two modes are mutually exclusive. Run
`blood test --engine native test/parallel_http_tests.blood` from `framework/`
to verify the wire contract, port reuse after shutdown and argument errors.

It is an internal probe, not a deployable app. It has no storage, auth, TLS or rate limiting.
