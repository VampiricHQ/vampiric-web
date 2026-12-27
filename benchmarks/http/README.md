# HTTP framework benchmark: Vampiric, Phoenix, Express and Rails

The [December 27 results](../../BENCHMARKS.md#http11-loopback--december-27-2026)
cover 120 timed samples and 96,619,133 successful requests. Vampiric led
throughput across both endpoints at 10, 25, 50, 100 and 200 clients.
The [CSV](results/summary.csv) includes every framework's p50, p95 and p99.

An exploratory loopback benchmark of **Vampiric Web**, **Elixir Phoenix**, **Node.js Express** and **Ruby on Rails** handling two minimal requests:

| Endpoint | Response | Bytes |
| --- | --- | ---: |
| `GET /json` | `application/json` · `{"message":"Hello, World!"}` | 27 |
| `GET /html` | `text/html; charset=utf-8` · a small “Hello, World!” document rendered from a template | 128 |

The four implementations return byte-identical bodies. Every server is timed with [`oha`](https://github.com/hatoo/oha) using HTTP/1.1 keep-alive, a concurrency sweep and repeated fresh-process rounds. Read the generated report at [report/index.html](report/index.html) (preview image: [report/overview.png](report/overview.png)).

> **Scope.** This measures the framework + HTTP stack with no database, no auth, no assets and no TLS. It is a baseline, not the Night Journal comparison described in [BENCHMARKS.md](../../BENCHMARKS.md). Runs on this checkout shared a host with other builds and tests; see the caveats recorded in the report and in [results/latest.json](results/latest.json).

## Layout

| Path | Purpose |
| --- | --- |
| [harness/](harness/) | Blood package: starts each server, verifies the response contract, runs `oha`, records raw output, aggregates medians and writes the report. |
| [apps/vampiric_bench/](apps/vampiric_bench/) | Ignored build-output directory for the Vampiric probe. Source: [framework/probes/http_bench/](../../framework/probes/http_bench/main.blood). |
| [apps/express_bench/](apps/express_bench/) | Express 5.3.0 app. Node cluster: 1 primary + 8 workers. |
| [apps/phoenix_bench/](apps/phoenix_bench/) | Phoenix 1.8.19 app on Bandit 1.16.0, built as a production release. |
| [apps/rails_bench/](apps/rails_bench/) | Rails 8.1.4.1 app, production Puma cluster: 8 workers × 4 threads. |
| [results/latest.json](results/latest.json) | Host/configuration metadata and every measured run (with raw output path). |
| [results/summary.csv](results/summary.csv) | Aggregated medians for every framework, endpoint and concurrency. |
| [results/raw/](results/raw/) | Full `oha` JSON output for every measured run, grouped by round. |
| [report/index.html](report/index.html) | Self-contained static visual report (no scripts or network requests). |

## Build the four apps

Run these from the repository root with Blood 0.0.24, Node.js 26, Elixir/OTP 29, Ruby 4.0 and `oha` 1.17 on `PATH`.

```sh
# Vampiric (from the framework workspace; adds no dependencies)
cd framework
blood build --release http_bench.main -o ../benchmarks/http/apps/vampiric_bench/vampiric_bench
cd ..

# Express
cd benchmarks/http/apps/express_bench
npm ci --omit=dev
cd ../../../..

# Phoenix
cd benchmarks/http/apps/phoenix_bench
MIX_ENV=prod mix deps.get
MIX_ENV=prod mix release --overwrite
cd ../../../..

# Rails
cd benchmarks/http/apps/rails_bench
bundle install
cd ../../../..

# Load generator (if missing)
cargo install oha --locked
```

## Run

```sh
cd benchmarks/http/harness
blood check
blood lint
blood test
blood run
```

The full run takes about ten minutes: 3 rounds × 4 frameworks × 2 endpoints × 5 concurrency levels × 4 s, plus warmup and server startup. It overwrites `results/latest.json`, `results/summary.csv`, `results/raw/round-{1,2,3}/` and `report/index.html`. The preview PNG is rendered separately (see below).

Useful variants:

```sh
# Quick end-to-end smoke run (1 round, 1 s per cell). Writes to tmp/smoke/comparison.
blood run -- --smoke

# Rebuild the report and CSV from results/latest.json without running servers.
blood run -- --report-only
```

### Verify saved results

Run these commands in `benchmarks/http/harness` with Blood 0.0.24. They read
the committed data without starting servers, load generators or language
runtimes for the other stacks. Each prints one line on success.

```sh
blood run -- --verify
blood run -- --dispatch --verify
```

The verifier requires the full three-round plan. It reconstructs the order
of frameworks, endpoints and client counts, then checks each recorded path
and timing against its raw oha file. Every response must be a 200. Counts,
body byte totals, rates, latency and regenerated CSV medians must agree.
A smoke run, missing cell or inconsistent measurement results in a nonzero
exit status. The command leaves the report and observations untouched.
It checks internal consistency. Reproducing the host conditions and checking
the contents of response bodies still require running the servers.

### Isolate the cost of dispatch

Build the Vampiric release binary once. From `benchmarks/http/harness/`,
run `blood run -- --dispatch`. This needs only Vampiric, `taskset` and `oha`.
The runner rotates the order of three modes on port 4101 over three rounds.

| Mode | Command arguments | What changes |
| --- | --- | --- |
| `offload` | `--workers 8 --max-in-flight 256` | One listener hands each request to the worker pool. |
| `single` | `--reactors 1` | The listener runs the same handlers directly. |
| `vampiric` | `--reactors 6` | Six independent listeners run those handlers. |

All modes use the same CPU sets, warmups, clients, durations and response
checks as the main comparison. The output goes to `results/dispatch/` so the
four-server data and report remain intact. `--dispatch --report-only`
rebuilds only the dispatch CSV. Adding `--smoke` uses a separate directory
under `tmp/smoke/`. The four-server check writes to `comparison/`, including
its own `index.html`. The three-mode check writes to `dispatch/`. Add
`--report-only` to rebuild from those temporary files. Neither smoke check
changes the published data, logs or report.

To render the preview image from the generated report, with Chromium on `PATH`:

```sh
cd ..
chromium --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
  --user-data-dir=/tmp/chrome-httpbench --window-size=1440,3600 \
  --screenshot=report/overview.png \
  "file://$PWD/report/index.html"
```

### Shared-host isolation

The harness pins the server and load generator with `taskset`: servers on logical CPUs `0-3,12-15` (the four fast physical cores plus SMT) and `oha` on `4-11,16-23` (the remaining eight physical cores plus SMT). Each server gets the same 8 logical CPUs.

When other builds or agents share the machine, launch the full run in a sibling user scope with a higher CPU weight so it is not preempted unevenly. The harness records its cgroup `cpu.weight` in `results/latest.json` and the report. On the recorded run the invocation was:

```sh
systemd-run --user --scope \
  --slice=app-t3code-agents-<id>.slice \
  -p CPUWeight=5000 -- \
  bash -lc 'cd <checkout>/benchmarks/http/harness && blood run'
```

(The exact slice name is host-specific; discover it from `/proc/self/cgroup`. Default weight is 100.) Recorded load averages are still shown in the report because other work continues elsewhere on the host.

## Method

- **Contract gate.** Before timing, the harness sends real HTTP/1.1 requests over loopback and asserts status 200, exact body bytes and matching content type for both endpoints, plus 404 for `/missing`. A mismatch aborts the run before any cells are recorded.
- **Server lifecycle.** Every framework/round cell gets a fresh server process. Readiness is polled with the same HTTP check; boot time is measured separately from request handling.
- **Warmup.** Each server warms both endpoints for 1 s at 50 connections before measuring.
- **Sweep.** For each endpoint the harness measures 10, 25, 50, 100 and 200 concurrent keep-alive connections for 4 s each.
- **`oha` options.** `--no-tui --output-format json -w -z 4s -c <c> --worker-threads 16 -t 10s --connect-timeout 2s`. `-w` lets in-flight requests finish so deadline aborts are not counted as server failures. Every raw JSON file is kept under `results/raw/`.
- **Aggregation.** Each cell in the report is the median of the three rounds for throughput and p50/p95/p99 latency. Failure counts are summed. Order is rotated by round and endpoint order alternates, so host drift does not consistently favour one framework.
- **Isolation.** The same response contract, host, client, CPU budgets, warmup, run length and process-per-round procedure apply to all four servers.

### What each implementation does

| | Vampiric | Express | Phoenix | Rails |
| --- | --- | --- | --- | --- |
| Runtime | Blood 0.0.24 native release | Node.js 26.13.1 | Elixir 1.20.5 / OTP 29 JIT | Ruby 4.0.10 |
| Framework / server | `vamp_server` + `vamp_web` 0.0.1 | Express 5.3.0 | Phoenix 1.8.19, Bandit 1.16.0 | Rails 8.1.4.1, Puma 8.2.1 |
| Parallelism | 6 listener tasks, 256 connections per listener | cluster: 8 workers | release node with `+S 8:8` | cluster: 8 workers × 4 threads |
| JSON handler | typed struct + `http.Response.json` | `res.json({ message })` | `Phoenix.Controller.json` (Jason) | `render json:` (ActiveSupport) |
| HTML handler | `html"..."` literal | constant string via `res.type("html").send` | HEEx template via `BenchHTML` | ERB template |
| Production/logging | release binary, no per-request logs | `NODE_ENV=production`, ETag and `X-Powered-By` disabled | no per-request logs, loopback HTTP, force SSL disabled | `RAILS_ENV=production`, logger to null, force SSL disabled |
| Pipeline/middleware | router + inline handlers | Express default stack | router accepts pipeline; endpoint request id, telemetry, parsers, method override, head | Rails default production stack |

The [Vampiric probe](../../framework/probes/http_bench/README.md) runs short
handlers directly on six Blood reactors sharing one loopback port. Linux
distributes new sockets, so a keep-alive connection stays on one reactor.
The sweep peaks at 200 clients, below even one listener's connection limit.
The original `--workers 8 --max-in-flight 256` configuration remains available
as a control. Generated database apps still offload blocking actions.

Deliberate reductions: no sessions, CSRF, cookies, static file serving, asset pipeline or error-page rendering on the timed paths. Rails and Phoenix still serialize JSON and render a template per request; Express and Vampiric send compile-time constant HTML.

## Caveats

- **Shared host, exploratory tier.** Other builds/tests were running during the recorded run. CPU pinning and cgroup weight reduce but do not eliminate interference. Treat small gaps as noise and rerun on a quiet machine before publishing rankings.
- **No state or I/O.** No database, cache, network RTT or larger payloads. These numbers do not predict full-application throughput.
- **Saturation is not free.** Higher concurrency raises throughput for some stacks and only raises latency for others. Read requests/s together with p95/p99 latency and failure counts.
- **Framework defaults differ.** Each stack uses its normal production middleware and templating path with only the obvious benchmark reductions listed above. It is not a pure language shootout.
- **`oha` at low concurrency.** Small concurrency cells are sensitive to client scheduling and host noise; the 10-connection cell is the lightest load reported, not a single-connection micro-latency test.

## Reproduce from scratch

`framework/workspace.blood` includes `probes/http_bench`; the probe has no third-party package dependencies and reuses the pinned `http`, `vamp_web` and `vamp_server` packages. The external apps pin their versions in `package-lock.json`, `mix.lock` and `Gemfile.lock`. The harness itself is pure Blood plus `taskset` and `oha`.
