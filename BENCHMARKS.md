# Benchmark plan

**Under construction.** Vampiric is still taking shape. There are no measured scores or rankings.

## Web frameworks

Use Night Journal as the shared application for Vampiric Web in Blood, Ruby on Rails, Express, Spring Boot, Laravel, Go with net/http, Rust with Axum, Django, Next.js and Phoenix in Elixir. Record versions, compiler flags and dependencies. Match the response contract, fixtures, database, warmup, concurrency and hardware. Test correctness before timing anything.

- Check that a draft stays off the list and returns the same response as a missing ID. Publish it and withdraw it again. Verify response bodies as well as status codes.
- Report cold start separately from warmed request latency, throughput and memory. Record the median and tail latency with the run count and error rate. An in-memory predicate is not a substitute for measuring an HTTP app.
- Publish the harness, raw observations and hardware configuration before drawing conclusions.

## AI efficiency and accuracy

Inspired by [Agents on Rails](https://rubyonrails.org/ai), use working application tasks. Start with adding the publication rule, renaming a field and preserving a form after a failed save. Keep acceptance tests independent from the implementation.

- **Accuracy.** Show first-attempt pass rate, final pass rate and the number of attempts. Count timeouts and failed runs.
- **Token efficiency.** Report input, output and cached tokens separately. Divide tokens across all attempts by accepted solutions. If none pass, mark that outcome explicitly.
- **Time to build.** Measure elapsed time from the brief to passing checks. Include tool calls, build time and retries. Record the timeout and report unfinished tasks separately.
- **Fair comparisons.** Pin model version, agent, effort, budget, starter repository and tool access. Repeat independent runs. Compare models within a task before aggregating. Show the run count and spread.
- **Documentation experiment.** Repeat the same tasks unaided, with the Vampiric coding skill, with the docs MCP server, and with both. Count retrieval tokens and time. Keep all four conditions visible.

The skill, MCP server and evaluation harness are planned work. The public comparison and leaderboard will stay unranked until the tests are repeatable.
