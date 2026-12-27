# Progress and completion notes

The [verified checklist](../ROADMAP.md#verified-work) tracks complete tasks. The dated entries here record intermediate work too. To pick up one task, run `blood run tools/roadmap/main.blood -- --next` at the repository root, then replace `--next` with the chosen ID. Run the listed evidence checks from their package directories.

## December 26, 2026 · merged baseline

At [the merge of PR 196](https://github.com/maplepreneur/vampiric-web/pull/196), **65 of 98** tasks had verified entries. The count includes the eleven interactivity tasks in the denominator. A merged implementation can still have an open acceptance test.

| Area | What landed | Where to check or resume |
| --- | --- | --- |
| Concurrent HTTP | The native worker pool keeps a second lane available, limits admission and drains on shutdown. | [Run the held-worker and multicore probes](../framework/probes/server/README.md). |
| Live updates | S12 brings publish, withdrawal and missed-event recovery to a generated app with two Blood clients. | [Generated stream test](../framework/test/generated_stream_tests.blood). Automatic updates in ordinary browser tabs still depend on H03. |
| Agent workflow | Compact guidance, focused test selection, offline docs and a paired exercise are available. Scoring now counts retries in both groups. | [Replay instructions](../bench/agents/README.md) and [Blood search measurements](../benchmarks/search/README.md). The replay is synthetic. No JetBrains session was used. |
| Background jobs | [B01](https://github.com/maplepreneur/vampiric-web/pull/194) verifies two typed jobs sharing a queue migration. | [Fresh app checks](../framework/test/jobs_smoke_tests.blood). B02 owns claims, retries and worker shutdown. |
| Authentication | [A02 policy types](https://github.com/maplepreneur/vampiric-web/pull/191) are available. | [Policy tests](../framework/web/policy_tests.blood). Verify generation and all entry points before counting A02. |
| Fixtures | [Graph loading](https://github.com/maplepreneur/vampiric-web/pull/195) and typed scaffold registration landed. | Finish [D09](05-data.md#d09-load-isolated-test-fixtures) with a generated app and check isolation. |
| CLI distribution | [Compatibility diagnostics](https://github.com/maplepreneur/vampiric-web/pull/192) and the [local archive](https://github.com/maplepreneur/vampiric-web/pull/193) landed. | Exercise the extracted executable from another directory before closing P04. |

### Review follow-up

The stack through PR 196 includes fixes for generator ownership, schema readiness, worker shutdown, reader pagination, compatibility diagnostics and generated test fixtures. Relevant regressions include [generator apply](../framework/vamp/generate/apply_tests.blood), [target prerequisites](../framework/vamp/targets_tests.blood), [parallel admission](../framework/probes/server/parallel_tests.blood) and [generated-app checks](../framework/test/cli_smoke_tests.blood). Run the full workspace suite after integration, including the optional providers available on the host.

### Known coverage limits

- [H03](../framework/probes/wasm/README.md#chromium-host-probe) recorded a browser loader rejection. Ordinary forms and standalone Wasm ran. A downloaded module does not establish event handling. Tasks depending on DOM access stay open.
- [Native targets](12-native.md) need execution evidence for each target. A successful Linux build does not establish another OS, CPU, desktop window or mobile platform.
- [P06](08-delivery.md#p06-rehearse-restart-and-rollback-locally) needs the entire local sequence, including a failed candidate, refusal of an incompatible schema and a fresh restore. Keep the test offline and disposable.

## December 26, 2026 · distribution and local checks

- **P04 verified.** The [archive walkthrough](../tools/package_cli/README.md) exercises a moved installation, an app release, damaged bytes and a mismatched library. The original cold test timed out. [PR 204](https://github.com/maplepreneur/vampiric-web/pull/204) increased the bounded native compilation allowance. The full installation test then passed.
- Both [example packages](../examples) ran locally and passed all four tests. The visibility example returned 404, 200 and 404 as the same post changed state. Roadmap, template packing, scoring, report and documentation protocol packages passed 25 more native checks in a clean snapshot. The protocol probe matched the installed documentation, refused execution and handled disconnects.
- [PR 200](https://github.com/maplepreneur/vampiric-web/pull/200) closed a gap between preview and apply. A late file creation survives publication, and a registration larger than the snapshot limit is rejected before writing.
