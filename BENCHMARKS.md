# Benchmarks

## Web frameworks

### HTTP/1.1 loopback · December 27, 2026

Vampiric led all ten throughput tests in the [verified six-reactor rerun](https://github.com/maplepreneur/vampiric.dev/blob/main/BENCHMARKS.md). At 200 concurrent clients it handled 673,119 JSON and 549,049 HTML requests per second. These short loopback responses exclude database access, TLS and network latency.

[Interactive charts](https://vampiric-web.voxel-north-technologies-inc.workers.dev/benchmarks/) · [Reproduce the run](https://github.com/maplepreneur/vampiric.dev/tree/main/benchmarks/http) · [Search experiment](https://github.com/maplepreneur/vampiric.dev/tree/main/benchmarks/search)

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
