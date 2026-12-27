# Benchmark plan

**Under construction.** Vampiric is still taking shape. The [local search experiment](benchmarks/search/README.md) records tool timings and response sizes. Framework and model rankings remain open.

## Web frameworks

An exploratory loopback baseline for simple JSON and HTML requests (no database) compares Vampiric, Phoenix, Express and Rails under keep-alive load with `oha`. The [HTTP benchmark package](benchmarks/http/README.md) holds the four apps, the Blood harness, raw `oha` output and the static visual report. Treat it as a stack baseline on a shared host, not the Night Journal comparison below.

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

## AI efficiency and accuracy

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
