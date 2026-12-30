# Show the work and measure the result

Use [Night Journal](../DESIGN.md) and the [benchmark rules](../BENCHMARKS.md). Results remain unranked until the harness, fixtures, pinned tools and observations can be reviewed together. Write all harnesses and executable fixtures in Blood. Run framework checks from `framework/`. Give each standalone benchmark package a pinned `package.blood`, a lockfile and local tests. Run its commands inside that package.

## T01 Make the generated app pass independent acceptance tests

- [x] Verified [HTTP mutations and restart](../framework/test/acceptance_tests.blood), [one and two test workers in a second app](../framework/test/ci_smoke_tests.blood) and [CI failure handling](https://github.com/VampiricHQ/cli/blob/main/ci_tests.blood). Both worker counts returned the same deliberately injected failure.

**Requires** G09 L03

**Files** `framework/test/acceptance_tests.blood`, `framework/test/cases/`, `framework/vamp/{commands,ci,ci_tests}.blood`, `framework/README.md`.

1. Create the reference app outside the checkout using the built CLI in a temporary PATH. Capture the generator plan, apply, migrate, run the generated tests, then apply the explicit publication rule as a separate fixture change. Verify a second app with a different rule. Never make an agent edit the external assertions.
2. Run independent real HTTP cases for invalid input, correct save, restart, hidden draft, publication and withdrawal. Assert links, status, titles, body absence and escaped output. Compare reader results with the hand-written journal. Prove the harness catches deliberately broken detail lookup and missing body preservation.
3. Register `vamp ci` to check toolchain and lock, run checks, lint, all applicable suites and build in a clean test environment. Register `vamp test --parallel N` with deterministic partitions, separate databases and temp roots, bounded worker count and stable failure ordering. Never run a database-dependent test against development.
4. Distinguish skipped optional providers from required failures. Explicitly requested unavailable suites fail. Include a small machine report with versions, selected suites, counts, failure locations and replay commands. Check zero passed tests cannot produce green CI.

**Verify** Run `blood test --engine native test/acceptance_tests.blood` and `blood test vamp/ci_tests.blood`. In the generated app run `vamp ci --json`. Repeat with one and two test workers and one injected failure. The same failure must appear in both runs without leaking ports or rows.

**Stop** Preserve independent fixture assertions when a template changes. Do not weaken a test to match generated output.

## T02 Show that another maintainer can extend the rule

- [x] Verified [three external timing cases and the reference mutation](../framework/test/schedule_tests.blood). A [fresh agent](../framework/test/cases/schedule/README.md) applied the date-only brief in 7 minutes 44 seconds. Its app passed all eight tests. The reference fixture covers the separate HTML refresh link.

**Requires** T01 S07

**Files** `framework/test/cases/schedule/`, `framework/test/schedule_tests.blood`, generated `db/migrate/`, `app/models/post.blood`, `app/views/posts.blood`, `test/posts_tests.blood`. Keep the original starter fixture unchanged.

1. Give a fresh maintainer the green journal from T01 and the instruction “Let an author publish a post at noon UTC. A withdrawal takes effect immediately.” Withhold prior chat and reference solution. Keep reference expectations in the external harness.
2. Build a known-good fixture by adding a forward migration for nullable publication time. Preserve prior behavior when absent. Bind one clock reading to the reader scope per request. Use one predicate for both URLs, including a boundary test exactly at noon. Edit the local form and allowlist explicitly.
3. Test 11:59:59, 12:00:00, 12:00:01, a later withdrawal and a draft with a past timestamp. Verify title, body, link and status. Advance the provided clock, never sleep. A missed wakeup must not make a direct read stale.
4. Check the S07 Blood client reconciles by its next refresh. Test the HTML refresh link separately. If B03 is present, test an optional due-time invalidation after rechecking visibility. If B10 is present, expire cached lists by the next transition. Neither component decides publication. Repeat the cases with those optional components disabled.
5. Ask the maintainer to identify the one query that decides visibility. Record edited files, duplicated conditions, time and failures separately from the original agent run.

**Verify** Run `blood test --engine native test/schedule_tests.blood`. Compare the original and migrated databases, including existing published records. A mutation from inclusive to exclusive noon must fail the boundary case on both URLs.

**Stop** This fixture tests maintainability. Keep it separate from the plain scaffold and from timing benchmarks.

## T03 Measure how much context a working change costs

- [x] The [local harness](../bench/agents/README.md) passes ten checks including [attempt accounting](../bench/agents/replay_tests.blood). Each synthetic group has two runs and four attempts. All four [independent evaluators](../framework/test/agent_cases_tests.blood) rejected broken starters and accepted repairs on the pinned revision. Synthetic replay gives no model rankings or measured token savings.

**Requires** T01 L04 C07

**Files** `bench/agents/tasks/`, `bench/agents/{package,main,score,score_tests}.blood`, `bench/agents/README.md`, [BENCHMARKS.md](../BENCHMARKS.md).

1. Freeze independent starters for the direct-link bug, a field rename, a rejected form losing its body and adding a resource. Each task has the same public brief for all runs, an exact starter revision, an isolated work directory, hidden external assertions, a known-good change and a deliberate failure. Add T02's handoff as a separate follow-up once available.
2. Create a standalone Blood package with a local runner interface taking task, starter, tool policy, model identifier, timeout and budget. Default to offline replay of synthetic transcripts. Real runs require a configured, authorized runner. Support a smaller model as a named row without coupling the tool to any provider. Record the exact reported model version.
3. Compare the same generated app with ordinary search and full tests against the app with local guide, context and focused checks. Separately compare scaffold generation with hand assembly. Hold model, tool access outside the tested feature, reasoning settings, prompt, hardware and time budget fixed. Alternate order, isolate caches and repeat independent runs.
4. Record input, output and cached tokens with provider accounting conventions, file reads, tool calls, bytes returned by discovery, attempts, elapsed time, first-pass and final independent acceptance. Keep timeout, invalid run and failure visible. Never infer tokens from byte length. If token usage is unavailable mark it unknown.
5. Sum tokens across attempts per accepted solution. With zero accepted results report no accepted solution. Reject a result that edits evaluator files, leaks a draft, misses the rename or passes only generated tests. Preserve a compact sanitized trace with test outcomes and links to the task. Add optional skill and read-only documentation MCP conditions when T06 lands.

**Verify** In `bench/agents/` run `blood check && blood test && blood run`. Test zero successes, missing usage, retry then success, cached input accounting, timeout, modified evaluator and mixed model versions. Run one deterministic replay through both workflows. Clearly label synthetic results and exclude them from published comparisons.

**Stop** Do not start paid runs or upload code as part of building the harness. No speedup or ranking claims before reproducible measurements. Protect accuracy and maintainability when reducing token use.

## T04 Give visitors a reproducible agent walkthrough

- [x] [Exporter](../bench/report/README.md) passed five tests, a clean four-task replay and two offline Chromium checks at 390 pixels. S12 adds a separate subscriber walkthrough. Matched model counts remain unavailable.

**Requires** T03 L06

**Files** `bench/report/{package,main,export,export_tests}.blood`, `bench/report/fixtures/`, `bench/report/README.md`. Local output goes under `bench/report/tmp/`.

1. Build a standalone Blood exporter for reviewed T03 fixtures. Allow only task text, sanitized commands, repo-relative source locations, approved diff excerpts, assertion results, measurements, revision and reproduction steps. Exclude private reasoning, hidden tests, private source, credentials and raw transcripts. Treat all values as untrusted text when rendering.
2. Emit a static HTML and CSS walkthrough titled “Watch an agent fix a draft leak”. Start with two URLs and the failing direct link. Step through locate → failing test → focused edit → passing suite → reader result. Pair a highlighted change with its test. Show the applied rule, paths read and files edited. Let a visitor copy the brief and replay locally without an account.
3. Show the ordinary workflow next to the focused workflow only for matched runs. Display tokens by category, elapsed time, attempts and acceptance with sample size, setup and failures. Link the reviewed fixture and method. When real data is missing, offer a clearly labeled exercise with proposed commands. Never present simulated terminal output as measured evidence.
4. Keep the report self-contained with native disclosure controls and readable narrow layouts. Include T02's later scheduling change when reviewed results exist. Once S12 passes, add a second walkthrough showing a generated resource and two Blood subscribers. Include automatic browser refresh only when S07 proved it.
5. Test a successful, failed and missing run, unavailable token counts and two unmatched revisions. Include a sentinel secret and unsafe markup in exporter tests. Reject private fields and render ordinary text safely. Add a review checklist to the package README.

**Verify** In `bench/report/` run `blood check && blood test && blood run`. Open the resulting `tmp/index.html` offline. Check local links, keyboard-only use and narrow layout. Reproduce the public task in a clean checkout. Compare visible numbers to the sanitized export field by field.

**Stop** Keep the exporter independent of the existing site and demo. No scripts, site build, deployment, automatic trace publication or rankings from one replay.

## T05 Verify browser behavior and benchmark the server separately

- [x] The [system fixture](../framework/test/browser/README.md#generated-app-system-checks) ran both CLI profiles with Chromium for default and explicit Post plurals. The [browser observations](../BENCHMARKS.md#browser-page-observations) follow validation, restart and withdrawal. The [Blood HTTP workload](../bench/http/README.md) covers SQLite contention and idle subscribers. Browser updates still require the HTML refresh link.

**Requires** T01 S12

**Files** `framework/vamp/{commands,system_tests}.blood`, `framework/test/browser/{driver,browser_tests}.blood`, `bench/http/{package,main,main_tests}.blood`, [BENCHMARKS.md](../BENCHMARKS.md).

1. Register `vamp test system` as a separate suite against an isolated loopback server. From Blood use HTTP to drive an installed local WebDriver with native navigation, form and element commands. Start on port zero, wait for readiness, attach redacted logs on failure and clean up. A missing driver is an actionable error for the explicitly requested suite.
2. In the S12 generated fixture exercise rejected input and preserved body, create and restart, publish and withdraw through the HTML refresh link. Test interruption and reconnect with two Blood subscribers. Require two-tab automatic updates only with a successful S07 browser probe. Include a slow reader and verify a normal request completes. Trigger these cases in an explicit CI profile.
3. Build a standalone Blood HTTP benchmark package. Default to a bounded loopback smoke run. Reuse S04's worker counts and raw sample format. Add fixed-size HTML, a SQLite-backed detail, a contended write and a mixed workload with idle SSE connections. Record machine limits, application revision, compiler settings, payloads, warmup, concurrency, error counts, latency distribution, CPU and resident memory.
4. Separately measure cold and warm page bytes and time until the post text appears. Mark unavailable measurements explicitly. Run acceptance before timing. Compare to external published results only when behavior, data, database, hardware and response constraints match. Cite the original methodology and separate incomparable results.

**Verify** Run `blood test --engine native test/browser/browser_tests.blood` from `framework/`, `vamp test system` in the disposable app and `blood check && blood test && blood run` in `bench/http/`. Fail a body assertion deliberately and confirm that case contributes no timing claim. Compare one and multiple workers on the same host.

**Stop** Keep server throughput, browser speed and agent token efficiency in separate reports. Do not infer one from another.

## T06 Offer optional local skill and documentation tools

- [x] The [protocol probe](../integrations/docs-mcp/README.md) matched the complete CLI topic, refused execution and handled EOF. The server shares the CLI registry. All four [benchmark conditions](../bench/agents/README.md#measure-optional-instructions-and-documentation) ran with synthetic counts only.

**Requires** C07 L02 T03

**Files** `integrations/skill/SKILL.md`, `integrations/docs-mcp/{package,main,main_tests}.blood`, `bench/agents/tasks/`, `framework/vamp/docs/`.

1. Write a short optional coding skill that routes a bug to context, a failing check, a small edit and verification. Refer to the app guide for conventions. Avoid copying a second command catalog.
2. Use a supported Blood MCP implementation to expose a read-only local documentation server over stdio. Allow only version lookup, topic search, topic detail and static generator schemas from C07. Accept typed bounded arguments, limit result bytes and return source/version. Never execute app code, read arbitrary paths, invoke shell commands or mutate a project.
3. Keep CLI-only behavior intact. Add the four conditions from the benchmark plan to T03. Measure skill prompt cost, retrieval calls and tokens separately. Test exact matches, unknown topics, wrong versions, long inputs and a disconnected client.

**Verify** Run `blood test` in `bench/agents/` and, when supported, `blood check && blood test` in `integrations/docs-mcp/`. A topic returned over MCP and `vamp docs TOPIC` must match in content and version. Test that a tool asking to execute a generator is unavailable. Compare all four available configurations even when an integration increases cost.

**Stop** If no compatible Blood implementation exists, defer the MCP server and mark its conditions unavailable. Keep the local CLI and skill working. No automatic installation, hosted service or model dependency.
