# Progress and completion notes

The [verified checklist](../ROADMAP.md#verified-work) covers the first **94 of 98 tasks**. The four [connected app experiments](12-connected-apps.md) remain open. Dated entries below record the work and intermediate checkpoints that led here. Run `blood run tools/roadmap/main.blood -- --next` and `--check` at the repository root to check status. Replace `--next` with an ID to print that brief. Run each card's evidence checks from its package directory.

## December 27, 2026 · Native targets moved out of the roadmap

N01–N04 were removed from the active roadmap at the maintainer's direction
and documented as an exploratory idea in [IDEAS.md](../IDEAS.md). The earlier
exploratory code (target probes, cross-arch Linux bundles, the desktop Blood
UI reader and experimental mobile surfaces) stays in the tree, but native
clients and per-target server bundles are not roadmap commitments. iOS
testing still requires a macOS host and remains to be completed. The dated
entries below are historical notes from when N01–N04 were active.

## December 27, 2026 · Concurrent agent queries

The [second editor trial](../bench/agents/tasks/interactive-journal/AGENT_TRIAL.md#december-27-follow-up-on-concurrent-reads)
exposed overlapping `vamp context` commands cancelling each other's compiler
work. The CLI now reserves one Blood slot per active query and removes its
private inspector on return. Three readers succeeded on a read-only app,
reported a controller type error without stale results and recovered after
the fix. The recorded trial still includes its original retry.

## December 27, 2026 · Generated interactive Journal

H11 brings the verified checklist to **97 of 98**. The [generation
recipe](../framework/test/fixtures/interactive/README.md) keeps the
publication policy, shared title rule and local editor decisions explicit.
The [browser run](../bench/http/interactive-journal.md) compares three
author and reader journeys, including automatic SSE updates in the
dedicated Linux host. It records zero requests during typing. Ordinary
HTML also passed the Chromium system check.

Two readers recovered a withdrawal committed while their listener was
offline. A blocked module and a missing asset in an old manifest each
left one private draft after one submit. The [ordering test](../framework/test/browser/interactive_order_tests.blood)
captured a generated list, two details and CSS, held the first reply
until the second had committed, then verified content and history.
The [agent exercise](../bench/agents/tasks/interactive-journal/AGENT_TRIAL.md)
recorded 23 actions and five focused passes for Page feedback. Token
counts were unavailable. N04 still needs real mobile packaging and
device checks on each platform.

## December 27, 2026 · A single display rule

N04 now tests the [same display edit](../framework/vamp/MOBILE.md#one-display-rule-across-readers)
as the desktop reader. A fresh response exposed the muted row before the
edit. One change to `shared/public.blood` made both generated mobile views
discard the content, and the public HTML and JSON checks passed. The
context reply and source file totaled 1,885 bytes. The Linux host run
does not cover installation or launch on either phone platform.

## December 27, 2026 · Cancelling mobile reads

N04 mobile template 4 gives the worker a per-load cancellation token.
Two [socket tests](../framework/vamp/templates/mobile/clients/mobile_http/client_tests.blood.in)
failed with the old blocking read and passed with the new transport. Turning
off cancellation for just the headers or just the body failed the matching
test. The generated reader also passed publication, withdrawal and delayed
delivery against a local server. Packaging and OS lifecycle checks on iOS
and Android are still open.

## December 27, 2026 · Live reader updates

H08 passed a [two-session WebKit test](../framework/test/browser/live_posts_tests.blood)
with a real SQLite database, editor writes and a server restart. The list
retained an unchanged row. The editor kept its text, focus and selection
across a withdrawal. Restarting without editor access originally left five
controls on the previously hidden story. The regression test now verifies
their removal, recovery of an offline publication and an open stream
count of two, one and zero as the readers leave.

## December 27, 2026 · In-place editing

H07 raises the verified count to **94 of 98**. Both [real WebKit runs](../framework/test/browser/frame_form_tests.blood)
made four POSTs and exactly three SQLite updates on fresh databases.
Plain and enhanced forms retained the same escaped draft after a 422.
The enhanced view kept the original header and story URL. Two Enter
presses made one save. A [second test](../framework/test/browser/frame_recovery_tests.blood)
dropped the connection after a write, confirmed manual GET recovery
and checked a delayed rejection and a denial. Removing the denial
cleanup left five protected controls visible and failed the test.

## December 27, 2026 · Local title feedback

H09 raises the verified count to **93 of 98**. A [real WebKit session](../framework/test/browser/behavior_tests.blood)
loaded a single Wasm module for an English input and a French textarea.
Typing issued no requests. Three replacements kept the second editor
mounted and left no callbacks on the first editor's removed fields.
Removing the listener cleanup made this test fail. The [packaged client
test](../framework/test/browser/packaged_client_tests.blood) also passed
with a working, missing and incompatible module.

## December 27, 2026 · Generated editor behaviors

H10 passed the [disposable app checks](../framework/test/generated_behavior_tests.blood).
The Post explanation included the view, field, hint, focused test and
host capabilities. Removing just the field's local argument exposed a
missing manual edit in the preview. Generation now checks the same
binding as `vamp check`. The [Wasm trial](../framework/test/behavior_wasm_tests.blood)
observed zero for a neutral empty title and one after binding Journal's
shared rule. The module had seven exports and no imports. A broken
registered behavior failed the build and preserved the last manifest.
Only TitleFeedback has a callable v1 host entry.

## December 27, 2026 · Journal reader visits

H06 raises the verified count to **92 of 98**. The [WebKitGTK runs](../tools/webkit/README.md#test-reader-visits)
kept the header mounted across visits and restored the exact scroll offset.
Forward rechecked a withdrawn story and displayed the server's 404.
Two HTTP workers served overlapping reads. Only the newer story entered
history. Missing or disabled opt-in used full navigation. Changed CSS,
duplicate main elements, an unexpected button and an unknown route
each caused a fresh document load. Interception requires the dedicated host.

## December 27, 2026 · Packaged editor

H05 raises the verified count to **91 of 98**. The [dedicated Linux
host](../tools/webkit/README.md#test-the-packaged-client) ran Journal's
published client on WebKitGTK 2.54.3. The reader loaded one stylesheet.
The editor loaded one module when declared. Typing caused no requests.
Each run saved exactly once to a fresh database and followed the redirect
with the original text, including when the file was absent or the module
reported ABI version 2. English and French hints came from the view.
Ordinary web browsers continue to use the server-rendered form.

## December 27, 2026 · Dedicated browser host

H03 raises the verified count to **90 of 98**. The [Blood host for
WebKitGTK](../tools/webkit/README.md#observed-browser-operations) passed
the browser checks including real history traversal, one form submission
per page, a live event, a fresh read and cancellation with zero subscribers
left. The combined browser run passed four cases and skipped Chromium's
unsupported direct module startup. Ordinary Chromium forms still worked.
H06's [visit decisions](../framework/client/VISITS.md) passed in isolation.
Browser interception stays off until a packaged client passes real visits.

## December 27, 2026 · Browser and mobile follow-up

- **H03** · The host test now counts the module requests and ordinary
  submissions in each pass. Deliberately blocking a different URL failed
  the test. Chromium still rejected startup. `vamp doctor --browser --json`
  reports the local compiler probe separately from that browser result.
- **H05** · All 22 focused Blood asset and release tests passed after adding
  [optional Wasm delivery](../framework/server/README.md#optional-client-assets).
  The two new cases initially failed. Missing or modified client files now
  leave the stylesheet and subsequent image entries usable.
- **H05** · [Optional packaging](../framework/vamp/README.md#package-the-blood-client)
  passed 30 focused CLI tests and a separate end-to-end build. Journal
  and a fresh full-stack app produced identical 11,862-byte modules on
  this Linux host. Wasmtime returned version 1. All seven app boot tests
  passed. An ordinary build retired the module and clean removed it.
  [Journal's three navigation cases](../framework/journal/test/navigation_tests.blood)
  passed with the module available by fingerprint and absent from reader
  and validation-error HTML. Browser startup remains open.
- **N04** · Both generated views handle Back during refresh. Check, lint and
  27 native tests passed including the generated reader. The headless tests
  exercise simulated inputs. Real device walkthroughs remain open.
- **N04** · All 32 cases in the [loopback reader](../framework/vamp/MOBILE.md#local-public-reader)
  selection passed, including a generated app with 11 internal tests.
  The host probe read a published post and discarded a delayed reply
  after withdrawal. Network cancellation on a device is still unverified.

These selections overlap. The roadmap stays at **89 of 98** until the
remaining browser and platform acceptance criteria pass.

## December 27, 2026 · Framework verification before the follow-up

On Linux with Blood 0.0.24, `blood test --list` in `framework/` reported
**633 tests**. Across six native selections, **632 passed, one skipped
and none failed**. The selected paths covered all 210 framework test files
once. This includes the [isolated database fixture correction](https://github.com/maplepreneur/vampiric-web/pull/273).
The only skip was H03. Chromium rejected direct Wasm startup after fetching
the module. The ordinary form worked with the module request allowed and
blocked. The roadmap stays at **89 of 98**.

| Selection | Passed | Skipped |
| --- | ---: | ---: |
| Framework packages, server probes and seven integration files | 588 | 0 |
| [Browser, CLI and relocated distribution](../tools/native_suite/README.md#recheck-a-browser-failure-in-a-generated-app) | 8 | 1 |
| [Native x64 and QEMU ARM64 release](../framework/test/target_release_tests.blood) | 1 | 0 |
| Three [isolated groups](../tools/native_suite/README.md) of remaining applications and integrations | 12 + 13 + 10 | 0 |

The groups used fresh CLI and Journal builds and private temporary apps.
The tests included live PostgreSQL, a container upgrade and rollback, both
generated system profiles, a desktop reader and host-side mobile views.
Physical ARM64, iOS and Android devices were outside this run. Framework
check and lint passed. All 49 standalone package tests also passed, counted
separately. The two small examples ran locally. The visibility example
returned 404, 200 and 404 through publication and withdrawal.

## December 27, 2026 · Generated app system checks

T05 raises the verified count to **89 of 98**. The [system
suite](../framework/test/browser/README.md#generated-app-system-checks)
ran `vamp test system` and `vamp ci --system` against a generated Post app.
The default routes passed. The first custom plural run exposed a hardcoded
editor URL. [The fix](https://github.com/maplepreneur/vampiric-web/pull/266)
checks the generator receipt against the route registration before using
the plural for navigation, SSE and measurement. Both profiles passed with
`--plural articles`. A separate keyboard test caught an early URL read
after a successful 303. Waiting for the document to change passed three
consecutive keyboard runs without repeating any submission.

The combined CLI and browser run passed 49 checks and skipped H03.
Chromium rejected the direct Wasm module. The form worked with the request
allowed and blocked. H05–H11 still depend on H03. N04 still needs mobile
packaging and device checks.

The [browser samples](../BENCHMARKS.md#browser-page-observations) cover
one cold and warm visit per app. The separate [HTTP
verification](https://github.com/maplepreneur/vampiric.dev/blob/main/benchmarks/http/README.md#verify-saved-results) checked
210 timed samples and 154,145,744 successful responses with zero errors.
The 49 CLI and browser checks above overlap the final framework run.

## December 27, 2026 · Private channels

S11 raises the verified count to **88 of 98**. The [socket
exercise](../framework/journal/test/multiplex_tests.blood) closed all five
sessions, including the revoked owner and the shutdown path. The
[channel generator](../framework/vamp/README.md#generate-a-private-channel-for-a-local-native-fixture)
requires authentication, starts with access denied and opens no listener.
The native client discards old replies and fetches current state after
reconnecting. Public sockets and browser bindings remain disabled.

The first combined run found that stream instructions exceeded the
2 KiB agent guide budget. The [guide fix](https://github.com/maplepreneur/vampiric-web/pull/268)
kept the skill references. The rerun passed all 76 checks including
the [fresh two-channel app](../framework/test/channel_smoke_tests.blood).

## December 27, 2026 · Shared readers

N03 raises the verified count to **87 of 98**. The [shared display
rule](https://github.com/maplepreneur/vampiric-web/pull/265) was checked
with 45 native tests. In the live exercise, a change to one app file,
`shared/public.blood`, made a selected title invalid in all readers.
The app still returned an empty second page and a 404 for withdrawn content.
The 6,089,512-byte Linux development executable reached its three visible
states in 431, 478 and 483 ms on a busy host. These are individual launches.

The [mobile surfaces](../framework/vamp/MOBILE.md) passed host-side tests.
Their combined run with CLI and generation checks passed 57 of 57.
Packaging, installation and launch on iOS and Android remain open.
The [browser probe](../framework/probes/wasm/README.md#chromium-host-probe)
again recorded a blocked Wasm startup. Keep the HTML refresh link and
native subscribers until a Blood-only browser binding passes H03.

## December 27, 2026 · Generated applications

W05, A03 and P07 raise the verified count to **86 of 98**.
The [integration checks](https://github.com/maplepreneur/vampiric-web/pull/240)
passed in a combined run of 28 native tests. A Note exercised owner-scoped
HTML and JSON writes in one app. A separate host moved its Reports engine,
kept its host resource and rejected a mount over the health route. The
relocated release rejected a development profile and ran with a credential
supplied only at startup. The native editor remains opt-in.

## December 27, 2026 · Application upgrades and private files

B06–B09 and P05 raise the verified count to **83 of 98**.
The [storage exercise](../framework/test/storage_smoke_tests.blood) generated
a Post, private storage, a local mailbox and a rich text field in one app.
Its migrations ran once each. The real worker removed the private file and
retired its metadata. The combined run passed all 12 checks. Public delivery
and pasted HTML remain disabled. The [image exercise](../framework/server/variants_tests.blood)
also ran the bounded Linux processor in a fresh private directory.

The [upgrade exercise](../framework/test/update_smoke_tests.blood) passed
alongside 25 checks for the CLI and template compatibility. A staged release
failure preserved the application's CSS, lockfile, receipt and local edits.
The supported upgrade moves from template 1 to 2 on the same Blood pin.

## December 27, 2026 · HTTP performance

[PR 252](https://github.com/maplepreneur/vampiric-web/pull/252) separates
eligible Journal reads from the SQLite writer. All 112 Journal checks,
including PostgreSQL and restart, passed in the release exercise workspace.
The [write contention experiment](../bench/http/README.md#sqlite-read-isolation-on-2026-12-27)
records all six blocked edits per build and both one- and two-worker controls.

N02 raises the verified count to **78 of 98**. The [two-architecture
test](../framework/test/target_release_tests.blood) ran against an x64 host
and an emulated arm64 runtime with the same release sources. Physical
arm64, mobile packages and remote deployment remain unverified.

[PR 234](https://github.com/maplepreneur/vampiric-web/pull/234) added a bounded
parallel listener group. [PR 235](https://github.com/maplepreneur/vampiric-web/pull/235)
preserved the worker mode and connected the group's inline dispatch to the
HTTP harness. S02–S04 still cover worker isolation, overload and drain.
Use the [server guide](../framework/server/README.md#parallel-listeners-for-short-requests)
for admission limits and the [recorded run](../BENCHMARKS.md) for throughput,
latency and the one p99 result where Express led. This experiment covers
stateless handlers. It leaves generated database applications on the worker path.

The [same-binary comparison](../BENCHMARKS.md#what-improved-inside-vampiric)
isolates offload, one listener and six listeners. [PR 241](https://github.com/maplepreneur/vampiric-web/pull/241)
separately moves the buffered request to the database owner, avoiding a
second full body copy. Its regression test checks the sender releases the
allocation on both success and a closed queue.

S10 brings the verified count to **77 of 98**. The
[two-client socket exercise](../framework/journal/test/channel_tests.blood)
passed alongside the protocol and SSE tests. The public server still uses
SSE. The opt-in loopback channel does not enable automatic browser updates.
The CLI also [resumes source pagination](https://github.com/maplepreneur/vampiric-web/pull/244)
at the first undisplayed hit after shortening an answer to its byte budget.

## December 26, 2026 · merged baseline

At [the merge of PR 196](https://github.com/maplepreneur/vampiric-web/pull/196), **65 of 98** tasks had verified entries. The count includes the eleven interactivity tasks in the denominator. A merged implementation can still have an open acceptance test.

| Area | What landed | Where to check or resume |
| --- | --- | --- |
| Concurrent HTTP | The native worker pool keeps a second lane available, limits admission and drains on shutdown. | [Run the held-worker and multicore probes](../framework/probes/server/README.md). |
| Live updates | S12 brings publish, withdrawal and missed-event recovery to a generated app with two Blood clients. | [Generated stream test](../framework/test/generated_stream_tests.blood). Automatic updates in ordinary browser tabs still depend on H03. |
| Agent workflow | Compact guidance, focused test selection, offline docs and a paired exercise are available. Scoring now counts retries in both groups. | [Replay instructions](../bench/agents/README.md) and [Blood search measurements](https://github.com/maplepreneur/vampiric.dev/blob/main/benchmarks/search/README.md). The replay is synthetic. No JetBrains session was used. |
| Background jobs | [B01](https://github.com/maplepreneur/vampiric-web/pull/194) verifies two typed jobs sharing a queue migration. | [Fresh app checks](../framework/test/jobs_smoke_tests.blood). B02 owns claims, retries and worker shutdown. |
| Authentication | [A02 policy types](https://github.com/maplepreneur/vampiric-web/pull/191) are available. | [Policy tests](../framework/web/policy_tests.blood). Verify generation and all entry points before counting A02. |
| Fixtures | [Graph loading](https://github.com/maplepreneur/vampiric-web/pull/195) and typed scaffold registration landed. | Finish [D09](05-data.md#d09-load-isolated-test-fixtures) with a generated app and check isolation. |
| CLI distribution | [Compatibility diagnostics](https://github.com/maplepreneur/vampiric-web/pull/192) and the [local archive](https://github.com/maplepreneur/vampiric-web/pull/193) landed. | Exercise the extracted executable from another directory before closing P04. |

### Review follow-up

The stack through PR 196 includes fixes for generator ownership, schema readiness, worker shutdown, reader pagination, compatibility diagnostics and generated test fixtures. Relevant regressions include [generator apply](../framework/vamp/generate/apply_tests.blood), [target prerequisites](../framework/vamp/targets_tests.blood), [parallel admission](../framework/probes/server/parallel_tests.blood) and [generated-app checks](../framework/test/cli_smoke_tests.blood). Run the full workspace suite after integration, including the optional providers available on the host.

### Known coverage limits

- [H03](../framework/probes/wasm/README.md#chromium-host-probe) recorded a browser loader rejection. Ordinary forms and standalone Wasm ran. A downloaded module does not establish event handling. Tasks depending on DOM access stay open.
- [Native targets](../IDEAS.md) moved out of the roadmap and are recorded as an idea with their remaining host and execution gaps (including iOS testing still to be completed). A successful Linux build does not establish another OS, CPU, desktop window or mobile platform.
- [P06](08-delivery.md#p06-rehearse-restart-and-rollback-locally) needs the entire local sequence, including a failed candidate, refusal of an incompatible schema and a fresh restore. Keep the test offline and disposable.

## December 26, 2026 · distribution and local checks

- **P04 verified.** The [archive walkthrough](../tools/package_cli/README.md) exercises a moved installation, an app release, damaged bytes and a mismatched library. The original cold test timed out. [PR 204](https://github.com/maplepreneur/vampiric-web/pull/204) increased the bounded native compilation allowance. The full installation test then passed.
- Both [example packages](../examples) ran locally and passed all four tests. The visibility example returned 404, 200 and 404 as the same post changed state. Roadmap, template packing, scoring, report and documentation protocol packages passed 25 more native checks in a clean snapshot. The protocol probe matched the installed documentation, refused execution and handled disconnects.
- [PR 200](https://github.com/maplepreneur/vampiric-web/pull/200) closed a gap between preview and apply. A late file creation survives publication, and a registration larger than the snapshot limit is rejected before writing.

## December 27, 2026 · 70 of 98 verified

The count at [the merge of PR 219](https://github.com/maplepreneur/vampiric-web/pull/219) includes five additional completed tasks since PR 196. P04 has its own distribution entry above.

| Task | Acceptance evidence |
| --- | --- |
| A02 | A [fresh authentication app](../framework/test/authentication_smoke_tests.blood) exercised two identities, metadata by record and route, and refusal of the development editor. The live identity adapter remains disabled. |
| P08 | [Two generated apps](../framework/test/template_smoke_tests.blood) differed only in the overridden view and its receipt. A changed template blocks replay or removal until reconciled. |
| P06 | The [local container rehearsal](../framework/docs/local-release.md) passed under Docker with networking disabled. A held request drained, a failed candidate rolled back and an incompatible database was refused. A verified backup worked at a fresh path. |
| D09 | The [fixture exercise](../framework/test/cli_smoke_tests.blood) repeated a parent and child load, rejected an alias, rolled back a failing child and rejected a cycle. No persistent application database was used. |

### Work in progress

- B02 through B04 have a [worker, schedule and checkpoint installer](../framework/web/JOBS.md). Keep the combined fresh-app exercise with B05. The recording provider is the only mail transport in scope.
- B10's [cache tests](../framework/journal/test/cache_tests.blood) cover revision changes, withdrawal, temporal expiry and stale fills on disk. The PostgreSQL revision exercise passed on 18.7. Verify the CLI clear operation before completing B10.
- A03 now rejects a chunked request before handing it to a handler at the default as well as reduced byte limit. A [parsed head regression](../framework/server/profiles_tests.blood) reproduces the original gap. Check the generated app and its relocated release together.
- H03, unverified native targets and public deployment retain their earlier limits. Count only passing opt-in tests, and distinguish each host or emulator in the evidence.
