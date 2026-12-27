# Benchmarks

The [HTTP report](benchmarks/http/report/index.html) compares seven servers.
The [local search experiment](benchmarks/search/README.md) records tool timings
and response sizes. The agent evaluation below is a separate experiment.

## Web frameworks

### HTTP/1.1 loopback · December 27, 2026

Rust/Axum handled the most requests per second at **nine of the ten test
points** (191,411–430,671 req/s). Go led the tenth, HTML at 50 connections,
by 0.6% over Axum (234,467 versus 233,079 req/s). Axum also had the lowest
median p95 and p99 latency at all ten points, and Go had the lowest median
p50 at eight points. Next.js was the slowest server at every point, between
55× and 111× below that point's leader, running as the single production
process its server provides by default. Vampiric recorded 88,119–110,859
req/s and ranked fourth or fifth at each point in this run.

Each throughput column gives requests per second and the leader is bold.
The last two columns give **Vampiric** latency in milliseconds. Each value
is the median of three fresh-process rounds, with one second of warmup per
endpoint and four seconds per timed sample.

| Path | Clients | Vampiric | Node / Express | Phoenix | Rails | Rust / Axum | Next.js | Go | p95 ms | p99 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| /json | 10 | 104,884 | 129,680 | 85,202 | 16,034 | **202,586** | 3,683 | 150,019 | 0.15 | 0.27 |
| /json | 25 | 107,107 | 183,692 | 117,037 | 19,564 | **229,789** | 3,335 | 206,347 | 0.41 | 0.72 |
| /json | 50 | 110,859 | 222,885 | 124,249 | 22,027 | **253,747** | 3,699 | 243,252 | 0.75 | 1.09 |
| /json | 100 | 107,471 | 208,573 | 140,099 | 22,911 | **369,600** | 3,691 | 231,285 | 1.44 | 2.03 |
| /json | 200 | 105,073 | 258,341 | 133,796 | 26,850 | **430,671** | 3,862 | 224,600 | 2.95 | 3.87 |
| /html | 10 | 88,835 | 118,493 | 76,958 | 16,011 | **191,411** | 3,465 | 156,000 | 0.18 | 0.60 |
| /html | 25 | 91,008 | 171,808 | 85,323 | 19,097 | **224,965** | 3,683 | 173,663 | 0.51 | 1.30 |
| /html | 50 | 88,119 | 214,475 | 95,766 | 19,514 | 233,079 | 4,003 | **234,467** | 1.15 | 2.54 |
| /html | 100 | 88,329 | 234,636 | 112,161 | 20,905 | **257,233** | 3,725 | 200,392 | 2.06 | 3.27 |
| /html | 200 | 97,981 | 253,262 | 117,326 | 20,716 | **296,435** | 4,012 | 244,859 | 3.23 | 4.59 |

All **111,910,318** timed requests returned 200 with zero reported errors,
including 11,889,967 handled by Vampiric. The runner checked the content type,
exact 27-byte JSON and 128-byte HTML responses and missing-route behavior
before timing each server. The raw byte totals agree with the request counts.

From [the harness](benchmarks/http/harness), run `blood run -- --verify` and
`blood run -- --dispatch --verify` to check both saved comparisons without
starting servers. The [read-only checks](benchmarks/http/README.md#verify-saved-results)
cover 300 samples and 169,436,929 successful responses in total.

The [parallel server](framework/server/README.md#parallel-listeners-for-short-requests)
uses six Blood tasks to accept and handle connections on one port. Short
requests avoid a round trip through a worker queue. This run used the
[probe merged in fe28d62](https://github.com/maplepreneur/vampiric-web/commit/fe28d62)
and the existing competitor apps plus new Rust/Axum, Next.js and Go
(`net/http`) apps. The same Vampiric binary recorded 227,792–584,168 req/s
in an earlier four-server run on the same day; absolute numbers do not
compare across runs on this shared host, so compare stacks within this
run only and rerun on a quiet machine before publishing rankings.

Each server got the same eight logical CPUs on an AMD Ryzen AI 9 HX 370.
The client used the other sixteen. This was a busy shared Linux host
(1-minute load averaged 29.0 during measured runs and peaked at 49.5).
Scheduling and the distribution of keep-alive connections can affect individual
cells. Express and Go serve constant bodies, Axum serializes typed JSON,
Next.js runs a route handler per request, Vampiric serves constant HTML
and typed JSON, and Phoenix and Rails render templates. The run excludes
storage, authentication, TLS and real network latency. It cannot establish
an overall language ranking or predict database throughput.

[Reproduce the run](benchmarks/http/README.md) · [All medians](benchmarks/http/results/summary.csv) · [Raw samples](benchmarks/http/results/raw/) · [Host and configuration](benchmarks/http/results/latest.json)

### What improved inside Vampiric

A [separate three-mode run](benchmarks/http/README.md#isolate-the-cost-of-dispatch)
rotated the **same release executable** through eight offload workers, one
inline listener and six inline listeners. It recorded 57,526,611 successful
requests and zero errors across 90 samples. At 200 keep-alive clients the
three-round medians were as follows.

| Path | Worker offload, req/s | One listener, req/s | Six listeners, req/s | Six vs offload | Six vs one |
| --- | ---: | ---: | ---: | ---: | ---: |
| /json | 64,356 | 120,835 | **464,762** | 7.22× | 3.85× |
| /html | 74,253 | 99,888 | **383,136** | 5.16× | 3.84× |

At this load, moving short handlers onto a single listener helped both
endpoints. Spreading connections across six listeners delivered the larger
gain. JSON p99 dropped from 9.87 to 4.80 ms and HTML p99 from 9.70 to 5.54 ms
between offload and six listeners. Across the whole sweep six listeners led
throughput at all ten points. Keep blocking work off the listener threads.

The host was shared throughout. This second run had different background
work and lower absolute throughput. Compare modes **within this run** only.
[Medians](benchmarks/http/results/dispatch/summary.csv) · [Metadata](benchmarks/http/results/dispatch/latest.json) · [Raw observations](benchmarks/http/results/dispatch/raw/)

### Full application comparison

Use Night Journal as the shared application. Build the app, benchmark harness and scoring tools in Blood. Compare external results for Rails and other frameworks only when their published methodology matches the response contract, fixtures, database, warmup, concurrency and hardware. Record versions, compiler flags and dependencies. Test correctness before timing anything.

- Check that a draft stays off the list and returns the same response as a missing ID. Publish it and withdraw it again. Verify response bodies as well as status codes.
- Measure the client experience in a fixed browser with the same viewport, device profile and network settings. Record bytes transferred and time until the post text appears. Report cold and warm cache visits separately.
- Report cold start separately from warmed request latency, throughput and memory. Record the median and tail latency with the run count and error rate. An in-memory predicate is not a substitute for measuring an HTTP app.
- Publish the harness, raw observations and hardware configuration before drawing conclusions.

### Night Journal on loopback

Run `blood check && blood lint && blood test && blood run` from
[`bench/http`](bench/http/README.md). The standalone Blood runner verifies
publication, withdrawal and restart before timing a fixed form, a SQLite
detail, contended updates and mixed traffic with two idle SSE clients.
A failed response check suppresses timing. The
[shared-host observations](bench/http/worker-samples.txt) record 576
successful requests over one and two workers. The guide reports the
variation across batches and the limits of that comparison. HTTP response
bytes and post text arrival are separate from browser paint and agent costs.

#### Reading a published post while a writer waits

With two HTTP workers and an external SQLite write lock, the median read
fell from **401.868 ms to 1.403 ms**. The reader returned the same 1,061-byte
detail before the blocked edit finished in all three trials. One worker
still serialized the requests (400.875 ms before, 401.333 ms after). Every
blocked edit returned the expected retryable 503 and left the draft unchanged.

The [held-writer experiment](bench/http/README.md#sqlite-read-isolation-on-2026-12-27)
starts each GET 100 ms after launching the POST. It uses the editor-enabled
detail path, which bypasses the fragment cache. Cache operations can still
wait for a write. Each build passed 576 ordinary requests and the SSE checks.
The regular batches varied in both directions on this busy host and the
two-worker process used more memory with the additional readers.
See the [baseline](bench/http/held-writer-before.txt) and
[reader results](bench/http/held-writer-after.txt) for all measurements.

## Browser page observations

The [generated Journal comparison](bench/http/interactive-journal.md)
tracks server CPU, page and module sizes, request counts and time to
visible changes in three WebKitGTK modes. Two live readers picked up
publication in 81.2 ms and withdrawal in 83.1 ms without a manual
refresh in one local run. The plain HTML run with immediate scripted
reloads took 69.2 ms and 63.9 ms respectively. Typing issued zero
requests in every mode.

Run [the generated Post journey](framework/test/browser/README.md#generated-app-system-checks)
with `vamp test system --json` in the application. After form validation,
restart and the publish and withdraw checks pass, the driver opens a fresh
Chromium profile at 1280 by 800 with scale factor 1 on loopback and
navigates to the published detail twice. The first
navigation is cold and the second reuses the same profile.

Read `data.system.pages` for each observation. `visible_ns` is monotonic
time from navigation through WebDriver reading the expected visible title
and body. It includes the local driver round trips. `html_bytes` counts the
decoded UTF-8 body of a separate validated GET. `transfer_bytes` records
Chrome's encoded length for the matching document request alone. A missing
network event yields `null`. CSS and other subresources are excluded.
The [negative test](framework/browser/measurement_tests.blood) deliberately
supplies a wrong post body. A failed assertion publishes no timing report.

On December 27, 2026, Chromium and ChromeDriver 159.0.8154.112 read the
visible title and body of two independently generated apps. The first
used the default Post routes. The second used `--plural articles` for both
the scaffold and the stream. Each row records one session. Both visits
transferred the same number of document bytes within that session.

| Generated route | Cold | Warm | HTML bytes | Transfer bytes |
| --- | ---: | ---: | ---: | ---: |
| [`/posts/1`](bench/http/browser-sample.json) | 482.7 ms | 252.5 ms | 854 | 1,088 |
| [`/articles/1`](bench/http/browser-articles.json) | 380.9 ms | 83.6 ms | 863 | 1,097 |

Other builds ran on the host. These individual observations establish
neither a cache speedup nor a performance difference between route names.
Keep them separate from throughput, browser paint and model token counts.

## AI efficiency and accuracy

In the [second editor trial](bench/agents/tasks/interactive-journal/AGENT_TRIAL.md),
an agent added Page title feedback to a generated Journal in 23 actions.
The three scoped context replies totaled 3,522 bytes. All 16 JSON
responses, including one failed query, totaled 10,643 bytes. The scaffold
and behavior changed 15 files. The agent edited two of them by hand.
Five focused tests passed. The harness supplied no token counts or
paired baseline for this run.

The [evaluation and showcase plan](roadmap/10-proof.md) specifies the fixtures, failure cases, scoring checks and a public walkthrough. Compare ordinary repository search with [focused app context](roadmap/09-agents.md) on the same task and starter. Publish a trace only after review. Keep illustrative transcripts separate from recorded results.

Inspired by [Agents on Rails](https://rubyonrails.org/ai), use working application tasks. Start with adding the publication rule, renaming a field and preserving a form after a failed save. Keep acceptance tests independent from the implementation.

- **Accuracy.** Show first-attempt pass rate, final pass rate and the number of attempts. Count timeouts and failed runs.
- **Token efficiency.** Report input, output and cached tokens separately. Divide tokens across all attempts by accepted solutions. If none pass, mark that outcome explicitly.
- **Time to build.** Measure elapsed time from the brief to passing checks. Include tool calls, build time and retries. Record the timeout and report unfinished tasks separately.
- **Fair comparisons.** Pin model version, agent, effort, budget, starter repository and tool access. Repeat independent runs. Compare models within a task before aggregating. Show the run count and spread.
- **Documentation experiment.** Repeat the same tasks unaided, with the Vampiric coding skill, with the docs MCP server, and with both. Count retrieval tokens and time. Keep all four conditions visible.

The [Blood evaluation harness](bench/agents/README.md) includes four independently checked tasks, offline synthetic replay and a local counts importer. Run `blood run` from `bench/agents/` to exercise scoring. The [optional skill](integrations/skill/SKILL.md) and [read-only MCP tools](integrations/docs-mcp/README.md) have four controlled exercise conditions. Measured comparisons remain open. No synthetic run qualifies for a ranking.

## Maintaining an agent’s change

Give a builder the working app after an agent fixes the draft bug. Withhold the original chat. Ask the builder to schedule a post for noon and explain where the publishing decision lives.

Check both routes just before noon, at noon and after withdrawal with a fixed clock. Record time to passing tests, files touched and any duplicated rules. Keep notes on where the builder got stuck. A small diff alone can’t tell us whether the change was easy to understand.
