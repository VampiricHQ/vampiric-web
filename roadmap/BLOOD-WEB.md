# Choosing Vampiric for a static site or a server

## Web 0.0.19

Blood Web and the Blood team inspired the [automatic enhancement](../framework/web/ISLANDS.md) in the 0.0.19 starter. Vampiric uses their pinned tap and DOM hosts directly. One page can use a toggle, a Blood component or both. The CLI discovers components by the app's file conventions and keeps the focused test beside the existing test suite. The default Hemocortex blog uses only tap on its archive. The [0.0.19 static export comparison](../bench/blood_web/README.md#web-0019-development-check) records both runs, including timing outliers. The server results below use 0.0.18.

## Web 0.0.18

Vamp CLI 0.0.18 can package [one static and server release](../framework/APPLICATIONS.md#keep-the-archive-static-and-add-a-private-preview) and generate [optional islands](../framework/web/ISLANDS.md) for both build modes. Generated island apps use Blood Web's unmodified, pinned DOM host. Plain pages have no such dependency. The [paired experiments](../BENCHMARKS.md#blood-web-comparison) found lower median full-export times for Vampiric. With prepared SQLite reads on both sides, Blood Web served 10,054 requests/s to Vampiric's 9,719. Using the Blood Web adapter's default SQL policy reversed the ranking. Both readers picked up a withdrawal without restarting. See [what remains](../ROADMAP.md#work-remaining) and the [checks behind each completed task](../ROADMAP.md#verified-work).

### What to choose with 0.0.18

| Need | Where to start | Verified boundary |
| --- | --- | --- |
| Publish articles, then add a private preview | [Vampiric mixed release](../framework/APPLICATIONS.md#keep-the-archive-static-and-add-a-private-preview) | One owner per URL. Rebuild and replace public files after withdrawal. Use a server route when access must change immediately. |
| Add a filter to an otherwise static archive | [Vampiric island starter](../framework/web/ISLANDS.md) | Ordinary articles cost zero script and Wasm bytes. On the archive, three controls shared the pinned host and two modules. Blocked modules left the native controls usable. |
| Build an interaction-heavy client | [Blood Web components][mount] and [queries][query] | Blood Web has the broader browser toolkit. Vampiric's [visits](../framework/test/browser/island_visit_tests.blood) cover two known layouts and its [reload adapter](../framework/browser/DEVELOPMENT.md) restores one compatible filter. |
| Maintain an authenticated, data-backed application | [Vampiric conventions](CONVENTIONS.md) | The generated resource, server authorization, migrations, jobs and release checks share one workflow. The [two-editor trial](../framework/test/browser/island_action_tests.blood) exercises one owned resource. |
| Reconcile public data after a disconnect | [Vampiric story reader](../framework/probes/connected/README.md) or [Blood Web Room][room] | Vampiric reconciles bounded reads in memory. Its [offline edits](../framework/probes/replica/README.md) are an isolated SQLite experiment. Blood Web offers a client room with pending operations and a [SQL replay log][sync]. |

### Next performance work

1. Profile rendering, file validation and replacement separately in the [252-page fixture](../bench/blood_web/README.md). Keep the full-render comparison. Add a separate incremental series with a clean-output comparison after every edit and withdrawal.
2. Separate connection setup from routing, SQLite and response time in the [reader fixture](../bench/blood_web/server/README.md). Repeat on a quiet host with both fresh and reused connections. Require the same visibility checks before comparing throughput.
3. Measure the same interactive archive in both frameworks, including a cold load, a warm visit, time to first input and fallback without Wasm. The current [browser measurements](../framework/web/ISLANDS.md#observed-in-chromium) cover Vampiric only.

## Starting point at release 0.0.17

**The opportunity is the second release of an app.** A writer launches a static Night Journal. Later they want a private editor, live previews and a faster archive. They should be able to keep their URLs, typed pages, publication rule and tests. Someone starting with a server should be able to export the public section just as easily. Make that journey the reason to choose Vampiric.

Blood Web has the stronger browser toolkit today. Vampiric has more of the workflow around an application, from generating a resource to migrating data, enforcing visibility, running jobs and packaging a release. Invest first where the two meet. A public article should cost no client code. An interactive archive should pay for its own controls. A private editor should work as an ordinary form even when enhancement fails.

| Project | Where to start today | Why |
| --- | --- | --- |
| A publication edited in Studio or built from a feed | Vampiric | The starter already selects published content and related media, previews locally and checks the output before replacing it. |
| A static site with several interactive widgets or a client-heavy app | Blood Web | It already connects typed components to an ordinary browser and selects the runtime per page. |
| A server with forms, SQL migrations, JSON clients and background work | Vampiric | Generators, tests and maintenance commands share the same application conventions. |
| A static archive and a private server in one release | Keep the outputs separate while prototyping V01–V03 | Both frameworks can render pages either way. Neither reviewed starter demonstrates a verified mixed release with one owner per URL. |

### Source review before implementation

On 31 December 2026 we compared [Blood Web v4 at `6c5bf35`][bw], [Vampiric Web at `d0750ac`][web] and [Vamp CLI at `fb03b07`][cli]. Blood Web calls itself experimental and pins Blood 0.0.28. Vampiric is in alpha and pins 0.0.24. This table records the starting versions. An absent workflow means we found no corresponding first-party path in the reviewed packages and examples. Apps can supply their own.

| Workflow | Blood Web | Vampiric 0.0.17 | Decision |
| --- | --- | --- | --- |
| Publish a static site | [Site][site] plans per-page runtime needs, route bundles and base paths. [Build tests][build-tests] cover CSS URLs and canonicals. It can emit sitemap, robots, headers and a [page size report][report]. | [Named public GETs](../framework/web/STATIC.md#route-contract) reject conflicting files. Studio and JSON feeds drive publication. The [SEO adapter][seo] can create metadata and sitemap contents. Directory exporters own the files and links. | V01–V02 make subpath deployment, optional artifacts and per-route costs part of one checked plan. |
| Change one article | [Build output][emit] tracks files and prunes stale outputs. Pruning alone says nothing about which pages rendered. | The [CLI caches compiled exporters and modules][cache] and protects edited output. It still renders every page. | V04 counts actual renders and proves the result matches a clean build after edits and withdrawals. |
| Add a server | The [landing site and full-stack example][workspace] demonstrate different packages. The [Todo server][todo] has SQLite, SSE, sync and ordinary POSTs. | [Static, full-stack and API starters](../framework/APPLICATIONS.md) share conventions. Fixed pages can run on the server. Switching the build currently involves removing the exporter. | V03 makes one release responsible for both static and request-time routes. V07 tests adoption from both directions. |
| Send useful HTML early | [Ordered streaming][stream] can flush a shell while later sections wait. It commits headers up front and leaves streams uncompressed. [HTTP helpers][http] support buffered gzip and compressed assets. | [Typed pages](../framework/web/view.blood), [conditional responses](../framework/web/conditional.blood) and [SSE](../framework/server/sse.blood) exist. [Server tests](../framework/server/server_tests.blood) exercise pull responses. A page renderer still needs to manage sections and cancellation. | V05 streams one slow route. V06 negotiates compressed assets and buffered public HTML independently. |
| Add a widget | [One Blood view][mount] renders initial HTML and supplies typed inputs. The [browser host][boot] finds roots, shares module loads and starts each on its own schedule. Its [tests][boot-tests] cover adoption and early input. | The [static loader][starter] exposes a page-wide title rule. The [server package][package] reserves one module. [Root-local behaviors](../framework/client/BEHAVIORS.md) have a tested lifecycle in a dedicated Linux WebKitGTK host. | I01–I04 prove ordinary browser support, typed components, independent hydration and lazy loading across both outputs. |
| Build a responsive editor | [Queries][query], [typed mutations][rpc], [headless controls][ui] and [TestApp][test-app] cover state transitions and browser effects. [Development reload][reload] can preserve compatible state. | [Generated JSON clients](06-web.md#w03-declare-json-output-on-controller-routes-and-derive-a-typed-client), forms, frames and [interaction tests](11-interactivity.md) exist. [Development restart][dev] keeps a good build on compile failure. | I05–I07 bring typed actions, visits, live updates and state-preserving edits to the same browser path. |
| Keep clients current | [Room][room] tracks retries and pending operations. [SQL sync][sync] can commit application data and replay history together. | After-commit invalidation, scoped channels and [ordinary read-only refresh](../framework/live/README.md) exist. Collection replay and offline writes are proposed. | Keep [R01–R03](12-connected-apps.md) responsible for replay, authorization, deduplication and conflict recovery. Islands can work without a replica. |
| Maintain a data-backed app | [Auth][auth] includes sessions, tokens and guards. The [package list][workspace] and example leave app layout, generation, migration workflows, durable jobs and upgrade receipts to the builder. | [Scaffolds](03-generation.md), [SQL workflows](05-data.md), [jobs, storage and mail](07-services.md), [packaging](08-delivery.md) and [focused agent checks](09-agents.md) work together. [Auth](06-web.md#a02-generate-authentication-and-authorize-every-access-path) has explicit local limits. | Protect this advantage. Every new feature needs a predictable edit location, a focused check and a way to diagnose a broken generated app. |

### Original build order

| Priority | Deliverable | Evidence to show a new user |
| --- | --- | --- |
| First | Start [V01](13-delivery-modes.md#v01-render-one-public-route-at-build-time-or-on-request) and [I01](14-islands.md#i01-prove-a-blood-island-in-an-ordinary-browser) in parallel. | Serve and export the same story. Separately, type into two independent controls in a stock browser and block their module. Publish what actually worked. |
| First usable release | V02–V03 and I02–I04, with independent release decisions for delivery and browser support. | Host under `/journal/`, add a private preview without moving the archive, and load Wasm only on a page that asks for it. |
| Prove the advantage | V07 as soon as mixed output works. Repeat after V04–V06 and I05–I07. | Reproduce a content change, a slow page and a private edit from a clean app. Show the costs and the regressions alongside the wins. |

All seven [delivery briefs](13-delivery-modes.md) and seven [island briefs](14-islands.md) now link to their verification results. The [connected app experiments](12-connected-apps.md) remain independent. Static and server releases work without the browser adapter.

## What to borrow and where to stop

- **Borrow the per-page decision.** Blood Web has three [runtime tiers][tiers]. Prefer native links, forms, disclosure and popover controls for simple interactions. Count all host bytes, including any JavaScript a dependency supplies. Keep a plain page free of both scripts and Wasm.
- **Prove the browser boundary first.** Blood Web applications can be written in Blood because the framework supplies JavaScript for DOM access. Vampiric's [direct module probe](../framework/probes/wasm/README.md#chromium-host-probe) and the CLI's static loader are different experiments. Neither proves a general island host. Test compatibility with an unchanged external adapter before committing to a runtime. Keep project code, generated logic and tests in Blood.
- **Treat static output as a public snapshot.** Request-time withdrawal can take effect on the next read. Files already distributed remain public until a replacement deployment and cache expiry or purge. Use server routes for anything requiring immediate revocation.
- **Defer a general SPA engine, a second binary RPC protocol, motion and graphics adapters, and a provider-specific [edge runtime][worker].** Revisit when a public example needs them and the simpler approach has a measured limit. Blood Web also [documents limits][limits] around Markdown and general asset bundling. Neither is a reason to build another bundler here.

## What would count as winning

Run the [matched comparison](../BENCHMARKS.md#blood-web-comparison) before making claims. Publish results separately for static output, server responses, browser interaction and the effort to change a working app. A win needs the same observable behavior, an independently reproduced improvement on the named measure and disclosed tradeoffs. A faster build that leaves a withdrawn story online fails the exercise.

[bw]: https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa
[web]: https://github.com/VampiricHQ/web/tree/d0750ac014166b5cd6a5129a4dcc908009b4de0f
[cli]: https://github.com/VampiricHQ/cli/tree/fb03b072b95d4732bbdfafbe82cec823f18efece
[site]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/build/build.blood#L54-L145
[build-tests]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/build/build_tests.blood#L419-L540
[report]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/build/report.blood#L32-L75
[seo]: https://github.com/VampiricHQ/web/blob/d0750ac014166b5cd6a5129a4dcc908009b4de0f/framework/web/SEO.md
[emit]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/build/emit.blood#L308-L343
[cache]: https://github.com/VampiricHQ/cli/blob/fb03b072b95d4732bbdfafbe82cec823f18efece/STATIC.md#L31-L58
[workspace]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/workspace.blood
[todo]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/examples/fullstack-todo/server/main.blood#L113-L200
[stream]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/http/stream.blood#L1-L28
[http]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/http/lib.blood
[mount]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/app.blood#L127-L178
[boot]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/js/blood-boot.js
[boot-tests]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/js/test-v4.mjs#L2087-L2160
[starter]: https://github.com/VampiricHQ/cli/blob/fb03b072b95d4732bbdfafbe82cec823f18efece/generate/browser_starter.blood#L7-L64
[package]: https://github.com/VampiricHQ/cli/blob/fb03b072b95d4732bbdfafbe82cec823f18efece/README.md#L1256-L1278
[query]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/query.blood
[rpc]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/rpc.blood
[ui]: https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/ui
[test-app]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/test_app.blood
[reload]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/js/blood-dev.js
[dev]: https://github.com/VampiricHQ/cli/blob/fb03b072b95d4732bbdfafbe82cec823f18efece/README.md#L731
[room]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/sync/room.blood
[sync]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/sync/sql/lib.blood#L1-L15
[auth]: https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/auth
[tiers]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/build/build_tests.blood#L4-L148
[worker]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/pkg/web/worker_v2.blood
[limits]: https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/docs/migrating-a-landing-page.md#L136-L141
