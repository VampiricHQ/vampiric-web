# HTTP benchmark probe

Minimal Vampiric app used by the [HTTP framework benchmark](../../../benchmarks/http/README.md). It serves `/json` and `/html` from a worker pool:

- 8 worker tasks, 256 in-flight slots, 256 connections (default server limit)
- `GET /json`: 27-byte typed JSON body
- `GET /html`: 128-byte HTML literal
- unknown paths: 404

Build from `framework/`:

```sh
blood build --release http_bench.main -o ../benchmarks/http/apps/vampiric_bench/vampiric_bench
```

Run directly:

```sh
../benchmarks/http/apps/vampiric_bench/vampiric_bench --port 4101 --workers 8 --max-in-flight 256
```

It is an internal probe, not a deployable app. It has no storage, auth, TLS or rate limiting.
