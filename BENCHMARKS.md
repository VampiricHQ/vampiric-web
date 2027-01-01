# Benchmarks

## Web frameworks

### HTTP/1.1 loopback · December 27, 2026

Vampiric led all ten throughput tests in the [verified six-reactor rerun](https://github.com/VampiricHQ/vampiric.dev/blob/main/BENCHMARKS.md). At 200 concurrent clients it handled 673,119 JSON and 549,049 HTML requests per second. These short loopback responses exclude database access, TLS and network latency.

[Interactive charts](https://vampiric.dev/benchmarks/) · [Reproduce the run](https://github.com/VampiricHQ/vampiric.dev/tree/main/benchmarks/http) · [Search experiment](https://github.com/VampiricHQ/vampiric.dev/tree/main/benchmarks/search)

### Full application comparison

Use Night Journal as the shared application. Build the app, benchmark harness and scoring tools in Blood. Compare external results for Rails and other frameworks only when their published methodology matches the response contract, fixtures, database, warmup, concurrency and hardware. Record versions, compiler flags and dependencies. Test correctness before timing anything.

- Check that a draft stays off the list and returns the same response as a missing ID. Publish it and withdraw it again. Verify response bodies as well as status codes.
- Measure the client experience in a fixed browser with the same viewport, device profile and network settings. Record bytes transferred and time until the post text appears. Report cold and warm cache visits separately.
- Report cold start separately from warmed request latency, throughput and memory. Record the median and tail latency with the run count and error rate. An in-memory predicate is not a substitute for measuring an HTTP app.
- Publish the harness, raw observations and hardware configuration before drawing conclusions.

### Blood Web comparison

The [0.0.19 development run](bench/blood_web/README.md#web-0019-development-check)
repeated the 252-page static export with 48 alternating pairs. Both
programs passed the page, asset and visibility checks. Vampiric had a
lower median in all four cases on a busy shared machine. The results
below cover 0.0.18, including the separate SQLite server comparison.

**December 31, 2026.** We measured [Web b7dc248](https://github.com/VampiricHQ/web/commit/b7dc248fe42cfadc5c7f5873be63ee2a8cf82c19) and [CLI 1fc98fa](https://github.com/VampiricHQ/cli/commit/1fc98fa5c354d2ce2b6c6ef67aa46f479725ffef) against [Blood Web 6c5bf35](https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa). The full [252-page export](bench/blood_web/README.md) and the [SQLite reader](bench/blood_web/server/README.md) each ran 48 alternating pairs per comparison. The shared Linux host was also running development builds. Compare the two applications within a row. Their compilers (Blood 0.0.24 and 0.0.28 respectively), image checks and HTML wrappers differ.

| Median per trial | Vampiric 0.0.18 development | Blood Web v4 |
| --- | ---: | ---: |
| First export | 5.24 ms | 6.52 ms |
| Unchanged | 7.61 ms | 8.79 ms |
| One body edit | 7.64 ms | 8.67 ms |
| Withdraw newest | 7.61 ms | 8.61 ms |
| Both prepared, reads per second | 9,719 | 10,054 |
| Both prepared, full response p95 | 151.00 µs | 137.80 µs |
| Blood Web adapter default, reads per second | 9,773 | 8,020 |

The [raw exports](bench/blood_web/optimized.csv) include process startup, staging, promotion and old-tree removal. Both precompiled applications render every page. Vampiric reused the shared layout within each export and created new article files directly in the stage. It had lower medians in all four cases. [Earlier runs](bench/blood_web/confirmation.csv) favored Blood Web.

The reader opens one loopback connection at a time. [With prepared statements on both sides](bench/blood_web/server/prepared.csv), Blood Web led on throughput in 28 of 48 pairs. [With the adapter’s default SQL policy](bench/blood_web/server/optimized.csv), Vampiric led in 40. Every read executed the public query. All 57,600 measured responses passed across both runs. Both readers observed withdrawal on a running server. The HTML bodies were 386 and 450 bytes respectively. This workload cannot establish concurrent capacity or a general framework ranking.

The [incremental fixture](framework/test/static_rebuild_tests.blood) independently checks zero renders on an unchanged build and one for a body edit. [Streaming](framework/server/STREAMING.md), [compression](framework/server/ENCODING.md) and [browser requests](framework/web/ISLANDS.md) have their own checks. None contributed to the paired timings.

**Protocol.** Freeze the fixtures before optimizing either implementation. Use the same public input, expected output and independent Blood evaluator for both. Pin both revisions, their respective supported compilers and the CLI. Record toolchain differences as a possible explanation for any measured difference.

| Exercise | Correctness gate | Record separately |
| --- | --- | --- |
| Static publication | Reuse the [252-page fixture](framework/web/STATIC_BENCHMARK.md) with the same JSON feed, images and CSS. Verify every page and link, no draft, and removal after withdrawal. | First build, no-change rebuild, one body edit and withdrawal. Count rendered pages, changed files, output bytes and elapsed time. Separate compilation and cache reuse. |
| Server reader | Use the same SQLite rows, queries, publication clock and response content. Hold a related section until the client observes the article in the streaming case. | Time to article and completion, median and p95 latency, errors, memory and throughput. Separate buffered, streamed, identity and compressed runs. |
| Browser | Exercise the same plain article and two independent archive filters. Preserve input typed during startup. With scripting blocked, follow the archive links and read the same stories. | Cold and warm requests, host and Wasm bytes, time to visible text and first successful filter action. Record work deferred until interaction. |
| Maintaining the app | Add a private preview while keeping the public URLs and one visibility rule. Use the [V07](roadmap/13-delivery-modes.md#v07-prove-a-static-site-can-grow-into-an-app) assertions on clean checkouts. | Independent completion, hand-edited files, duplicated decisions, time and retries. Report human and agent trials separately. |

Alternate run order on the same hardware, fix the browser and network profile, and publish repetitions, dispersion, failures and raw data. Show unsupported cases separately. A missing implementation earns no timing. Keep earlier Gatsby, HTTP loopback and dedicated WebKitGTK measurements out of this comparison.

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
