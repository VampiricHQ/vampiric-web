# Vampiric Web roadmap

**Goal** — Make Vampiric the first choice for a full-stack Blood app, whether it publishes static files, serves requests or does both. Keep the familiar [Rails workflows](https://guides.rubyonrails.org/) and one predictable place to edit a rule. A maintainer or coding agent should be able to find it, change it and prove the result without reading the entire app.

**Today** — **171 of 172 tasks are verified.** See the [remaining work](#work-remaining) and [local checks](roadmap/PROGRESS.md). The verified work includes checks for [Web 0.0.19](https://github.com/VampiricHQ/web/releases/tag/v0.0.19) and [Vamp CLI 0.0.19](https://github.com/VampiricHQ/cli/releases/tag/v0.0.19). A checked experiment establishes its stated test result only. Released installers have their own [version history](https://github.com/VampiricHQ/cli/releases).

**Start here** — Try the [mixed publication guide](framework/APPLICATIONS.md#keep-the-archive-static-and-add-a-private-preview) or the [opt-in island starter](framework/web/ISLANDS.md). See the [feature comparison](roadmap/BLOOD-WEB.md) and [paired benchmarks](BENCHMARKS.md#blood-web-comparison) for tradeoffs.

**Plan a new app** — [Choose an application](#choose-an-application) · [Full-stack features](roadmap/15-full-stack.md) · [Rendering and navigation](roadmap/16-modern-web.md) · [Extension roadmap](roadmap/17-extensions.md)

**Extension release** · [Vamp CLI 0.0.24](https://github.com/VampiricHQ/cli/releases/tag/v0.0.24) adds Transitions to the [extension catalog](extensions/README.md#extension-catalog). Run `vamp docs extensions` for all 50 starters. In an HTML app, preview `vamp add transitions --dry-run --json` and install with `vamp add transitions`.

**Vamp CLI 0.0.26** · [Vamp CLI 0.0.26](https://github.com/VampiricHQ/cli/releases/tag/v0.0.26) pairs with Web `0.0.26` on Blood `0.0.30`, moves the reviewed Image starter to `vamp_image` `v0.0.8` and fixes generator templates for Blood `0.0.30`. See the [release notes](roadmap/PROGRESS.md#january-2-2027--vamp-cli-0026-and-web-0026).

**Documentation sites** — The [Vampiric Docs extension](extensions/README.md#build-a-documentation-site) uses the page list from a generated static app for a linked guide and reference. See the [desktop and mobile trial](framework/test/browser/docs_tests.blood) and [release notes](roadmap/PROGRESS.md#january-1-2027--vampiric-docs).

**Page transitions** · [vamp_transitions v0.0.1](extensions/README.md#animate-page-navigation) adds native page changes and shared artwork to ordinary links. Follow the [published guide](https://vampiric.dev/ecosystem/transitions/) or run `vamp docs transitions`.

The [1 January handoff](roadmap/PROGRESS.md#january-1-2027--page-transitions) records the published starter, website checks and CLI verification.

## Web and CLI 0.0.19 release

- [x] Default new static and full-stack apps to [per-page enhancement](framework/web/ISLANDS.md). Keep explicit HTML, Preact and first-generation Wasm starters available.
- [x] Render typed toggle and copy buttons with one shared Blood Web script. Discover conventional Blood islands and deliver the Wasm host only on pages that use it.
- [x] Support both the Hemocortex blog and Hemocortex server with the islands starter. Bundle the pinned upstream hosts and license in the CLI.
- [x] Review [ownership and checks](roadmap/ARCHITECTURE.md) across the original 112 tasks. Align API mounts with router precedence, reject restricted static routes and preserve connected reader state after invalid input.
- [x] Pin compiler subprocesses in the framework tests, native suite, WebKit builder and HTTP benchmark to Blood 0.0.24.
- [x] Pass the 466-case native selection, including the five PostgreSQL cases rerun with PostgreSQL 18.7 and the SQLite session tests.
- [x] Verify automatic loading in Chromium, the portable client in Wasmtime and the docs server over stdio. Run packaged servers without developer tools.
- [x] Verify the updated runtime and unchanged dependency lock against a fresh `vamp new --yes` app. Check the [three demo updates](roadmap/PROGRESS.md#web-and-cli-0019-checkpoints).
- [x] Repeat the [252-page Blood Web comparison](bench/blood_web/README.md#web-0019-development-check). Keep the 12-pair check, 48-pair run and observed outliers.
- [x] Build and test the updated Web and CLI guides and company overview locally using each site's deployment pins.
- [x] Verify the standalone static runtime after moving its HTML route check into the fixed-page package. Keep the five-file [regression test](framework/test/static_subset_tests.blood) in the integration suite.
- [x] Rehearse local Cloud deployment, restart and rollback using the updated runtime. Keep the hosted comparison separate.
- [x] Verify the Linux x64 archive, upgrade a local 0.0.18 installation and build the default blog using the packaged CLI.
- [x] Verify the opt-in Web artifact format on the local Cloud platform. Exercise the blog, islands, altered outputs and rollback.
- [x] Publish matching 0.0.19 packages and verify the public installer on a clean home and over 0.0.18. Existing projects keep their chosen frontend.
- [x] Publish the [updated guides](https://vampiric.dev/docs/) and [Blood Web comparison](https://vampiric.dev/blog/web-0-0-19/). Verify the public installer, CLI update and all 66 site pages.
- [ ] [Compare a generated persistent server and a static export](tools/host_check/README.md) on the target Cloud host. Verify storage, public responses and denied requests before claiming hosted parity.

See the [dated checkpoint log](roadmap/PROGRESS.md#web-and-cli-0019-checkpoints) for evidence and scope. The release review covered the original 112 briefs. The hosted comparison is a separate release check. R04 remains open for installed trials.

## Work remaining

All **24 framework features**, **24 extension projects** and **12 example applications** in the expansion have passed their stated local trials. The [installed iOS Simulator run](#earlier-work-still-open) remains open under R04. The [Cloud comparison](tools/host_check/README.md#hosted-check-still-required) is a separate release check that needs a persistent volume for SQLite. See [verified work](#verified-work) for the tested scope.

| If you use… | Build on verified work | Related trials |
| --- | --- | --- |
| [Rails](https://guides.rubyonrails.org/) | Models, schema rollout, scoped reports, reservation retries, jobs, mail, tenant isolation, [account recovery](framework/web/IDENTITIES.md#enroll-an-account-and-manage-devices) and [private updates across processes](framework/journal/app/channels/README.md#private-delivery-across-two-processes) | [Queue priorities and concurrency](roadmap/15-full-stack.md#b13-control-queue-priorities-and-concurrent-work) and [operator controls](roadmap/17-extensions.md#x20-export-service-telemetry-and-inspect-queued-work) |
| [Gatsby](https://www.gatsbyjs.com/docs/content-and-data/) | [Bilingual handbook](examples/handbook/README.md), [headless newsroom](examples/newsroom/README.md), [typed collections](roadmap/16-modern-web.md#v08-build-pages-from-typed-content-collections), incremental rebuilds, SEO, [Markdown, feeds and search](extensions/README.md#local-source-packages) | [Import CMS snapshots](roadmap/17-extensions.md#x04-import-incremental-snapshots-from-a-headless-cms) |
| [Next.js](https://nextjs.org/docs/app/getting-started/layouts-and-pages) | Mixed releases, [on-demand regeneration](roadmap/16-modern-web.md#v10-generate-public-pages-on-demand-and-refresh-them), revision previews, streamed panels, dialogs, [shared reads](framework/web/ISLANDS.md#share-a-read-across-a-layout-and-two-islands), a [client workspace](framework/probes/workspace/README.md) and [offline field guide](examples/field_guide/README.md) | [Offline launch and upgrade](framework/probes/offline_guide/README.md#local-browser-result) |
| [Nuxt](https://nuxt.com/docs/4.x/guide/concepts/rendering) | Shared views, [theme layers](extensions/vamp_theme/README.md), [route rules](roadmap/16-modern-web.md#v09-resolve-delivery-rules-for-each-named-route), [branded sites](examples/portfolio/README.md), a [class marketplace](examples/classes/README.md) and [local deployment checks](framework/APPLICATIONS.md#check-a-deployment-plan-before-packaging) | [Mixed storefront](examples/storefront/README.md) |

**Try a generated app** — The [marketing portfolio](examples/portfolio/README.md) combines the theme package with a public export and a server-side form. The [partner API](examples/dispatch/README.md) uses the [OpenAPI exporter](extensions/vamp_openapi/README.md) and a [delivery queue](extensions/vamp_webhooks/README.md). The [knowledge desk](examples/knowledge_desk/README.md) demonstrates answers with access-controlled citations.

### Earlier work still open

| Task | Implemented | Next check or blocker |
| --- | --- | --- |
| [R04](framework/probes/connected/MOBILE.md) · [Coming soon](https://vampiric.dev/roadmap/#mobile) | [Installed Android 14 reader](tools/story_android/README.md#lifecycle-build) with live updates, Back, pause, window removal, reattachment, withdrawal, recovery and sign-out. [iOS scene and HTTP worker](framework/probes/connected/clients/ABI.md#stage-a-live-ios-scene) tested on Linux. | [Build and launch the Simulator app](tools/story_ios/README.md) on macOS with Xcode. Compare both display builds to Chromium and the API through the same installed trial. |

Completed briefs preserve the original build steps and file paths. For a path like `framework/vamp/commands.blood`, look for [`commands.blood`](https://github.com/VampiricHQ/cli/blob/main/commands.blood) at the CLI repository root. Follow the [current CLI build instructions](https://github.com/VampiricHQ/cli#build-from-source) to work on those commands.

[App conventions and sample transcript](roadmap/CONVENTIONS.md) · [Command and generator catalog](roadmap/CLI.md) · [Agent showcase](roadmap/10-proof.md#t04-give-visitors-a-reproducible-agent-walkthrough) · [Ideas outside the roadmap](IDEAS.md)

[Progress and completion notes](roadmap/PROGRESS.md) link landed work to its checks, record verified scope boundaries and preserve dated checkpoints. Run `blood run tools/roadmap/main.blood -- --next` for the current count and unblocked tasks.

## Choose an application

Open the [example index](examples/README.md) for each project's setup, dependencies and runnable trial. The table below links to the corresponding briefs.

Run `blood run tools/roadmap/main.blood -- --path E06` for the storefront, or replace E06 with another row's ID. The path includes verified prerequisites. Use `--next` to find open work you can start now. Each verified [application brief](roadmap/18-applications.md) links to a fresh project and its checks. A passing example can become a reusable CLI recipe.

| App trial | Delivery | What must work end to end |
| --- | --- | --- |
| [E01 · Marketing, portfolio and campaign sites](roadmap/18-applications.md#e01-launch-two-marketing-sites-from-one-portfolio) | Static pages + server form | Change the brand, share a theme and submit a lead without scripts |
| [E02 · Documentation and blog](roadmap/18-applications.md#e02-publish-a-multilingual-documentation-site-and-blog) | Static | Rename a translated guide and update links, feeds and search together |
| [E03 · Headless newsroom](roadmap/18-applications.md#e03-run-a-newsroom-with-a-headless-cms) | Mixed + regeneration | Preview a correction, publish one revision and withdraw it during a refresh |
| [E04 · Admin and reporting](roadmap/18-applications.md#e04-operate-an-internal-staff-back-office) | Server-rendered + jobs | Edit related rows, audit bulk changes and revoke a report download |
| [E05 · Multi-tenant SaaS](roadmap/18-applications.md#e05-sell-memberships-to-independent-organizations) | Private server app | Invite members, enforce seat limits and expire one organization's trial |
| [E06 · E-commerce](roadmap/18-applications.md#e06-buy-a-product-from-a-mixed-storefront) | Public catalog + private checkout | Requote a cart and fulfill one order after duplicate callbacks |
| [E07 · Local directory, marketplace and booking](roadmap/18-applications.md#e07-book-a-class-through-a-provider-marketplace) | Search + transactional server | Match map and list results and book the last seat across a clock change |
| [E08 · Partner API](roadmap/18-applications.md#e08-integrate-a-partner-through-an-api-only-service) | API only + webhooks | Integrate a client from the contract and recover from a lost acknowledgement |
| [E09 · Collaborative dashboard](roadmap/18-applications.md#e09-collaborate-in-a-single-page-project-workspace) | Streamed HTML + single-page app | Resolve simultaneous edits and reconnect after access changes |
| [E10 · Help desk](roadmap/18-applications.md#e10-resolve-a-help-desk-ticket-by-mail-and-web) | Web + email + workers | Thread replies and keep staff notes and files private |
| [E11 · Offline field guide](roadmap/18-applications.md#e11-carry-an-installable-field-guide-offline) | Installable web app | Reopen offline and survive an interrupted edition update |
| [E12 · AI knowledge base](roadmap/18-applications.md#e12-ground-an-ai-assistant-in-an-authorized-knowledge-base) | Private search + streamed answers | Cite allowed sources and suppress an answer after access changes |

## Give one task to a coding agent

Run `blood run tools/roadmap/main.blood -- --next` from the repository root. It lists eligible work in dependency order. Pass one ID to the helper for a self-contained prompt. Open briefs include instructions for recording completion. Checked briefs ask the agent to reproduce the recorded result.

For example, recheck the shared theme trial with the following command.

```sh
blood run tools/roadmap/main.blood -- X02
```

Each brief supplies prerequisites, target files, ordered changes, checks, expected results and a stopping point. Ask for the changed paths and test output. Accept it only after the tests ran and the requested behavior is visible. A reported limitation stays open. Keep the accepted IDs with the work log or issue tracker.

| To do this | Run this now |
| --- | --- |
| See the whole build order | `blood run tools/roadmap/main.blood -- --list` |
| Get the verified count and all available tasks | `blood run tools/roadmap/main.blood -- --next` |
| Plan the membership app from its prerequisites | `blood run tools/roadmap/main.blood -- --path E05` |
| Inspect extension upgrade and removal work | `blood run tools/roadmap/main.blood -- X01` |
| Inspect the path to a combined static and server release | `blood run tools/roadmap/main.blood -- --path V03` |
| Inspect the path to Wasm islands in both builds | `blood run tools/roadmap/main.blood -- --path I03` |
| Hand off the ordinary browser experiment | `blood run tools/roadmap/main.blood -- I01` |
| See only the prerequisites and task for a working scaffold | `blood run tools/roadmap/main.blood -- --path G06` |
| See the path to live reader pages in Night Journal | `blood run tools/roadmap/main.blood -- --path S07` |
| Bring real-time updates to a generated app | `blood run tools/roadmap/main.blood -- --path S12` |
| Find the next tasks after accepting F01 | `blood run tools/roadmap/main.blood -- --ready F01` |
| Hand off the worker experiment | `blood run tools/roadmap/main.blood -- S01` |
| Check dependencies, [feature ownership](roadmap/ARCHITECTURE.md) and completion totals | `blood run tools/roadmap/main.blood -- --check` |

The helper reads Markdown only. `--ready` takes **all** accepted IDs, separated by spaces. With no IDs it prints F01. It never marks work complete or executes proposed commands. A goal path is ordered by dependencies. Independent branches can progress together. Coordinate edits to shared files such as the workspace manifest, lock and command registry.

When a trial passes, add a checked note under its task heading and a row under **Verified work**. Record the checks and limits in the [progress log](roadmap/PROGRESS.md). Update both opening totals. Run `--check` to catch missing prerequisites, mismatched checkmarks and stale counts.

## Verified work

- [x] [X20 · Export service telemetry and inspect queued work](roadmap/17-extensions.md#x20-export-service-telemetry-and-inspect-queued-work)
- [x] [B13 · Control queue priorities and concurrent work](roadmap/15-full-stack.md#b13-control-queue-priorities-and-concurrent-work)
- [x] [E05 · Sell memberships to independent organizations](roadmap/18-applications.md#e05-sell-memberships-to-independent-organizations)
- [x] [E04 · Operate an internal staff back office](roadmap/18-applications.md#e04-operate-an-internal-staff-back-office)
- [x] [B14 · Edit a formatted document in an ordinary browser](roadmap/15-full-stack.md#b14-edit-a-formatted-document-in-an-ordinary-browser)
- [x] [E06 · Confirm a revised price and recover a paid order](examples/storefront/README.md)
- [x] [X08 · Add a second sign-in method to an organization](roadmap/17-extensions.md#x08-add-a-second-sign-in-method-to-an-organization)
- [x] [X01 · Upgrade and remove extensions without losing app edits](roadmap/17-extensions.md#x01-upgrade-and-remove-extensions-without-losing-app-edits)
- [x] [A04 · Enroll accounts and revoke sessions across workers](roadmap/15-full-stack.md#a04-enroll-accounts-and-revoke-sessions-across-workers)
- [x] [E07 · Book a class across a clock change and transfer its last seat](examples/classes/README.md)
- [x] [E10 · Resolve a private support ticket by mail and web](examples/help_desk/README.md)
- [x] [E03 · Preview, approve and withdraw a newsroom story](examples/newsroom/README.md)
- [x] [E09 · Resolve conflicting board edits in two browser sessions](examples/project_board/README.md)
- [x] [X15 · Resume private media uploads and publish approved images](extensions/vamp_media/README.md)
- [x] [S13 · Deliver private updates across two server processes](roadmap/15-full-stack.md#s13-deliver-private-updates-across-two-server-processes)
- [x] [E01 · Publish two branded sites with one lead endpoint](examples/portfolio/README.md)
- [x] [E08 · Integrate a partner through an API-only service](roadmap/18-applications.md#e08-integrate-a-partner-through-an-api-only-service)
- [x] [X14 · Route signed multipart replies into private conversations](extensions/vamp_mail_ingress/README.md)
- [x] [X19 · Share cache entries and request limits across processes](extensions/vamp_redis/README.md)
- [x] [X18 · Show active collaborators across tabs](extensions/vamp_presence/README.md)
- [x] [X16 · Weekly events, time-zone changes and reconciled reminder jobs](extensions/vamp_recurrence/README.md)
- [x] [P10 · Check deployment adapters against route requirements](roadmap/16-modern-web.md#p10-check-deployment-adapters-against-route-requirements)
- [x] [X02 · Share a theme while keeping brand and application overrides editable](extensions/vamp_theme/README.md)
- [x] [X24 · Bounded GraphQL reads over permission-scoped data](extensions/vamp_graphql/README.md)
- [x] [X09 · Describe a public HTTP API for outside clients](roadmap/17-extensions.md#x09-describe-a-public-http-api-for-outside-clients)
- [x] [X17 · Preview CSV imports, resume approved changes and restrict report downloads](extensions/vamp_reports/README.md)
- [x] [X12 · Quote carts and reserve inventory before sandbox checkout](extensions/vamp_cart/README.md)
- [x] [E02 · Bilingual handbook and blog with static search and incremental exports](examples/handbook/README.md)
- [x] [E11 · Reopen an installed trail and species card offline with matching photographs across edition updates](examples/field_guide/README.md)
- [x] [E12 · Knowledge desk with scoped citations and revocation during a reply](examples/knowledge_desk/README.md)
- [x] [X13 · Inbox notifications and queued email with send-time consent checks](extensions/vamp_notifications/README.md)
- [x] [X11 · Reconcile sandbox subscriptions and reconstruct dated membership grants](extensions/vamp_billing/README.md)
- [x] [D13 · Validate typed changes before saving a record](roadmap/15-full-stack.md#d13-validate-typed-changes-before-saving-a-record)
- [x] [W08 · Evolve versioned JSON APIs and typed write clients](roadmap/15-full-stack.md#w08-evolve-versioned-json-apis-and-typed-write-clients)
- [x] [X07 · Resumable staff actions with transaction-scoped audit history](extensions/vamp_audit/README.md)
- [x] [X10 · Verified webhook receipts, transactional enqueue and bounded delivery](extensions/vamp_webhooks/README.md)
- [x] [W09 · Declare browser access and response policies per route](roadmap/15-full-stack.md#w09-declare-browser-access-and-response-policies-per-route)
- [x] [P09 · Trace work across services and report errors once](roadmap/15-full-stack.md#p09-trace-work-across-services-and-report-errors-once)
- [x] [T07 · Share application test helpers across generated projects](roadmap/15-full-stack.md#t07-share-application-test-helpers-across-generated-projects)
- [x] [X22 · Answers and citations from authorized source revisions](extensions/vamp_retrieval/README.md)
- [x] [X23 · Nearby listings with accessible links and map fallback](extensions/vamp_maps/README.md)
- [x] [X21 · Request-scoped rollouts and consent-based analytics](framework/test/rollout_tests.blood)
- [x] [X04 · Incremental CMS imports and offline snapshots from published Studio posts](extensions/vamp_cms/README.md)
- [x] [X03 · Markdown documents, author data, local links and typed galleries](extensions/vamp_content/README.md)
- [x] [X05 · Localized RSS, Atom, JSON Feed and discovery metadata](extensions/vamp_feeds/README.md)
- [x] [X06 · Static search in Chromium and permission-scoped directory results](extensions/vamp_search/README.md)
- [x] [B12 · Stage private uploads before attaching them](roadmap/15-full-stack.md#b12-stage-private-uploads-before-attaching-them)
- [x] [W07 · Edit a parent and its children in one form](roadmap/15-full-stack.md#w07-edit-a-parent-and-its-children-in-one-form)
- [x] [V12 · Stream a dashboard with nested layouts and independent panels](roadmap/16-modern-web.md#v12-stream-a-dashboard-with-nested-layouts-and-independent-panels)
- [x] [A05 · Keep tenant boundaries through background work and live updates](roadmap/15-full-stack.md#a05-keep-tenant-boundaries-through-background-work-and-live-updates)
- [x] [V11 · Preview and publish a specific editorial revision](roadmap/16-modern-web.md#v11-preview-and-publish-a-specific-editorial-revision)
- [x] [D10 · Report and batch over scoped associations](roadmap/15-full-stack.md#d10-report-and-batch-over-scoped-associations)
- [x] [V10 · Generate public pages on demand and refresh them](roadmap/16-modern-web.md#v10-generate-public-pages-on-demand-and-refresh-them)
- [x] [D12 · Rehearse a PostgreSQL schema change across releases](roadmap/15-full-stack.md#d12-rehearse-a-postgresql-schema-change-across-releases)
- [x] [D11 · Reserve the last seat once](roadmap/15-full-stack.md#d11-reserve-the-last-seat-once)
- [x] [V08 · Build pages from typed content collections](roadmap/16-modern-web.md#v08-build-pages-from-typed-content-collections)
- [x] [V09 · Resolve delivery rules for each named route](roadmap/16-modern-web.md#v09-resolve-delivery-rules-for-each-named-route)
- [x] [F01 · Blood workspace and native entry points](roadmap/01-foundation.md#f01-bootstrap-a-pinned-blood-workspace)
- [x] J01 · Private drafts and shared SQLite reader query
- [x] S01 · Native worker pool concurrency probe
- [x] C01 · CLI discovery and versioned JSON
- [x] L01 · Predictable names and collision checks
- [x] J02 · Server-rendered journal readers with Tailwind and daisyUI
- [x] G01 · Typed generator fields and registry
- [x] C02 · Scoped check, lint, test, doctor and atomic builds
- [x] J03 · Loopback editor, strict forms and explicit publication
- [x] G02 · Read-only generation previews with keyed changes
- [x] J04 · Native journal boot, migrations and restart on loopback
- [x] J05 · Independent Page reader, editor and archive policy
- [x] C03 · CLI server and development restart on changes
- [x] S02 · Bounded listener, truthful readiness and graceful drain
- [x] [H01 · Shared title validation for native and portable Blood targets](roadmap/11-interactivity.md#h01-share-one-validation-rule-between-the-server-and-client)
- [x] C04 · App-owned schema status, prepare, migrate and seed
- [x] G03 · Exclusive generation, rollback and versioned receipts
- [x] [H04 · Server-rendered frames with full-page and keyboard fallbacks](roadmap/11-interactivity.md#h04-give-a-full-page-and-a-frame-one-renderer)
- [x] S03 · HTTP workers with a bounded SQLite owner and retryable overload
- [x] C05 · Focused resource and route context, stats and about
- [x] [H02 · Portable title validation verified in Wasmtime against native results](roadmap/11-interactivity.md#h02-compile-the-rule-to-wasm-and-compare-actual-results)
- [x] [H03 · Real DOM access with the dedicated Blood host for WebKitGTK on Linux](roadmap/11-interactivity.md#h03-prove-access-to-real-html-elements-from-blood)
- [x] [H05 · Optional Wasm packaging and Journal editor startup in the dedicated WebKitGTK host](roadmap/11-interactivity.md#h05-package-optional-wasm-through-vamp)
- [x] [H06 · Journal reader visits and revalidated history in the dedicated WebKitGTK host](roadmap/11-interactivity.md#h06-make-same-origin-page-visits-feel-instant)
- [x] [H07 · In-place Post editing, validation and manual recovery in WebKitGTK](roadmap/11-interactivity.md#h07-edit-in-place-and-preserve-rejected-input)
- [x] [H08 · Live reader updates, reconnect and permissions in WebKitGTK](roadmap/11-interactivity.md#h08-reconcile-live-html-updates-without-leaking-drafts)
- [x] [H09 · Typed title behavior with per-form Wasm hints and listener cleanup in WebKitGTK](roadmap/11-interactivity.md#h09-attach-typed-blood-behaviors-to-existing-markup)
- [x] [H10 · Generate, explain, check and package registered Blood behaviors with vamp](roadmap/11-interactivity.md#h10-generate-a-behavior-and-expose-its-wiring-to-agents)
- [x] [H11 · Generate Journal, compare three browser modes and measure a second editor change](roadmap/11-interactivity.md#h11-demonstrate-the-complete-interaction-in-a-generated-app)
- [x] G04 · Independent apps from vamp new with local packages and a default skill
- [x] S04 · Verified multicore HTTP execution, admission and overload
- [x] S05 · Public invalidations after the outer transaction commits
- [x] S06 · Bounded live post stream with two real subscribers
- [x] G05 · Nine standalone generators with checked registration and field reuse
- [x] L03 · Bounded, redacted failures with focused reruns
- [x] S07 · Live native readers, reconnect recovery and ordinary browser refresh links
- [x] G06 · Single-plan resources and typed scaffolds with private defaults
- [x] G07 · Receipt-based removal with migration and dependency checks
- [x] G08 · Compiler-derived form fields and compact symbol expansion
- [x] G09 · Compiler-guided field rename and independent app acceptance
- [x] C06 · Typed app tasks, strict runner, inspection console and dbconsole
- [x] S08 · Validated worker and SSE controls on vamp server
- [x] D01 · Shared validation, bounded queries, savepoints and after-commit changes
- [x] D02 · Authorized parent links, joins and fixed query budgets
- [x] C07 · Offline recipe search and a fresh-agent repair trial
- [x] P01 · Request tracing and readiness across storage loss and recovery
- [x] W01 · Typed HTML layouts and accessible scaffold forms
- [x] L02 · Compact source locations, field context and framework command lookup
- [x] W04 · Named resource routes, middleware and initializer inspection
- [x] W05 · An owned scaffold shares owner checks and optimistic locking across HTML and JSON.
- [x] D03 · Journal and model contracts on SQLite and local PostgreSQL
- [x] L04 · Changed and route test selection with explicit full-suite fallbacks
- [x] T01 · Independent HTTP acceptance and frozen app CI with bounded workers
- [x] W02 · Fingerprinting and scriptless HTML navigation with browser history
- [x] T02 · Clock-driven scheduled publication and an independent maintainer trial
- [x] S09 · Cross-process public refresh through PostgreSQL revisions
- [x] S10 · Experimental loopback WebSocket refresh with bounded sessions and drain.
- [x] S11 · Generated private channels support two authorized subscriptions and bounded native reconnect.
- [x] D04 · SQLite migration verification and data-free schema snapshots
- [x] T03 · Independent agent exercises and offline, paired scoring
- [x] P02 · Frozen Linux x64 packages with a movable executable and verified assets
- [x] D05 · Named primary, replica and independent archive connections
- [x] L05 · Defaulted column plans and an independently tested maintainer handoff
- [x] W03 · Controller routes with JSON output, typed clients and a slim API-only preset
- [x] T06 · Optional app skill and read-only Blood MCP documentation
- [x] L06 · Constant-size app guidance and a 100-resource inspection exercise
- [x] W06 · English and French presentation stays local to each request. The CLI checks typed substitutions.
- [x] D06 · Composite resource, association and scaffold generation carries the complete ordered key.
- [x] D07 · Opt-in protected fields, explicit access and verified resumable backfills.
- [x] P03 · Local plugins expose a typed command and a reversible namespaced report generator.
- [x] D08 · Plan and apply a new forward migration to reverse an index change.
- [x] D09 · Generated fixture registries load into an isolated store and roll back invalid dependencies.
- [x] B10 · Public fragments follow committed visibility and a per-app cache generation.
- [x] B11 · Conditional GET and HEAD recheck publication, language and response variants.
- [x] S12 · Generated Post streams notify two Blood subscribers and reconcile a missed withdrawal.
- [x] A01 · Experimental session and form protection in a test-only loopback fixture.
- [x] A02 · Generated session routes, provider-backed sign-in and per-operation authorization with a disabled live adapter.
- [x] A03 · Profiles and credentials are verified from local CLI checks through packaged boot.
- [x] T04 · Offline agent exercise with pinned replay, reviewed evidence and two live readers.
- [x] T05 · Generated Post journeys verify editor recovery, subscriber reconnect and browser timings separately from HTTP throughput.
- [x] B01 · Transactional typed jobs with an idempotent shared queue migration.
- [x] B02 · A bounded worker leases, retries and parks jobs with explicit replay.
- [x] B03 · External ticks enqueue the latest due UTC slot and coalesce missed intervals.
- [x] B04 · Resumable work commits a batch and its versioned checkpoint together.
- [x] B05 · Generated mailers render both bodies and record eligible immediate and queued deliveries.
- [x] B06 · Private disk and memory attachments with owner checks and retryable purge jobs.
- [x] B07 · Pre-parsed local mail fixtures deduplicate deliveries and route through the job queue.
- [x] B08 · Versioned, private thumbnails run in a bounded Linux worker.
- [x] B09 · Versioned rich text supports authorized attachments and explicit conversion to plain text.
- [x] P04 · A verified local Linux x64 archive can create and package an app after relocation.
- [x] P05 · Receipt-based template 1 to 2 upgrade with repeatable preview and isolated release checks.
- [x] P06 · Isolated images drain in-flight work, reject a failed candidate and restore a verified backup.
- [x] P07 · Mounted engines expose their handlers to agents and reject route collisions.
- [x] P08 · App-owned list headings with typed placeholders, recorded origins and safe replay.
- [x] [V01 · Shared public routes, typed article keys and matching exported and served HTML](roadmap/13-delivery-modes.md#v01-render-one-public-route-at-build-time-or-on-request)
- [x] [V02 · Mounted sites, discovery, page budgets and private build reports](framework/test/static_publish_tests.blood)
- [x] [V03 · Combined static and live publication with private previews](framework/test/mixed_release_tests.blood)
- [x] [V04 · Verified page reuse for an explicitly declared publication](framework/test/static_rebuild_tests.blood)
- [x] [V05 · Bounded, ordered HTML over a real loopback listener](framework/server/STREAMING.md)
- [x] [V06 · Verified gzip assets and negotiated buffered public HTML](framework/server/ENCODING.md)
- [x] [V07 · Public-only starting point and both directions of delivery change](bench/agents/PUBLICATION.md)
- [x] [I01 · Independent Blood title hints in stock Chromium with an external slots host](framework/probes/wasm/README.md#i01--independent-title-hints-in-stock-chromium)
- [x] [I02 · Typed island inputs, local events and checked module manifests](framework/web/island_tests.blood)
- [x] [I03 · Independent hydration in generated static and server releases on Chromium](framework/test/browser/island_mount_tests.blood)
- [x] [I04 · Five activation schedules and per-page byte budgets in the island starter](framework/web/ISLANDS.md#choose-a-schedule)
- [x] [I05 · Revision-checked inline editing against a generated Note controller](framework/web/ISLANDS.md#edit-a-record)
- [x] [I06 · Chromium visits, fresh reads and teardown in a two-page reader](framework/probes/connected/README.md#visits-validation-and-read-only-refresh)
- [x] [I07 · Loopback development reload for a compatible archive filter in Chromium](framework/test/browser/island_reload_tests.blood)
- [x] [I08 · Share a request-local read and revalidate budgeted public previews in Chromium](framework/web/ISLANDS.md#share-a-read-across-a-layout-and-two-islands)
- [x] [I09 · Compare a client-rendered task board with an island and preserve ordinary links](framework/probes/workspace/README.md)
- [x] [I10 · Install a public guide and reopen it offline with a fresh cached shell on Chromium](framework/probes/offline_guide/README.md)
- [x] [R01 · Authorized story windows and bounded replay on loopback](framework/probes/connected/README.md)
- [x] [R02 · Two ordinary Chromium readers reconcile authorized windows in memory](framework/test/browser/connected_tests.blood)
- [x] [R03 · Two native SQLite replicas, a worker export and the in-memory browser fallback](framework/probes/replica/README.md)

## What to ship first

| Milestone | Work | Evidence required before moving on |
| --- | --- | --- |
| 1 · Working development loop | F01, then J01, C01, L01 and S01 in parallel | Both executables build, one real query works, names are stable and a held worker leaves the reactor responsive |
| 2 · First useful app | J02–J05, C02–C05, L03 | Save and restart. A private direct link and a missing ID agree. Break the rule and see the exact test to run. Page has a different policy |
| 3 · Live readers and bounded workers | S02–S08, independently of the generator | Publish and withdraw with two Blood subscribers. Race requests, cap overload, drain, reconnect and compare one worker with several on a multicore host. Verify automatic browser updates separately |
| 4 · Generate and safely change an app | G01–G09, L02, L04, C07, T01 | Create an app outside the checkout. Preview and apply a scaffold, migrate, rename a field, fix the compiler error and pass independent tests |
| 5 · Prove the agent workflow | L05–L06, T02–T04 and their prerequisites | Reproduce the draft fix, compare matched runs and give the noon change to a different maintainer without the chat |
| 6 · Broader Rails workflows | C06, D, W, A, B, S09–S12, P, T05–T06 | Each supported feature has a generator or documented entry, focused tests, failure behavior, an independent example and an explicit support boundary |
| 7a · Static and server delivery | [V01–V07](roadmap/13-delivery-modes.md) | Add a private preview to a static publication without moving public URLs. Compare clean and incremental output, early HTML and transferred bytes |
| 7b · Wasm islands in parallel | [I01–I07](roadmap/14-islands.md) | Ship no client code on plain pages. Hydrate independent components in both builds and preserve ordinary forms through a failed load |
| 8 · Connected app experiments | [R01–R04](roadmap/12-connected-apps.md) | Recover authorized subscriptions after a disconnect, compare SQLite replicas with fresh reads and run one reader on the web, iOS and Android from a shared Blood repository |
| 9 · First two application trials | [E01 and E08](#choose-an-application), X01 | Rebuild two brands, complete a partner integration with no HTML and preserve hand edits through extension upgrades |
| 10 · Publishing and business apps | E02–E07, E10 and their [extensions](roadmap/17-extensions.md) | Reproduce public output from clean inputs. Exercise permission changes, conflicting writes and repeated delivery in fresh apps |
| 11 · Rich clients and new targets | E09, E11, E12 and P10 | Demonstrate recovery on real supported hosts, compare ordinary HTML and verify which data may travel to each client |

The table prioritizes outcomes. Use the task's **Requires** line for exact dependencies. For example, scheduling at noon need not wait for a queue. The query checks the clock. Jobs can notify subscribers later.

## Feature map

| Implementation cards | Workflow | What Blood and Vampiric bring |
| --- | --- | --- |
| [F01 · J01–J05](roadmap/01-foundation.md) | App boot, MVC, migrations, Active Model, request tests | Native entry points, explicit providers, shared reader query, escaped HTML and a real restart |
| [C01–C07](roadmap/02-cli.md) | Rails command line, tasks, console, development reload | One command registry, typed arguments, compact diagnostics and app inspection |
| [G01–G09](roadmap/03-generation.md) | New, generate, scaffold, destroy, conventions and macros | Previewable file plans, checked registrations, inspectable derives and a stale-field compile test |
| [S01–S12](roadmap/04-server.md) | Web server, live HTML, Action Cable workflows | Bounded native workers, scoped lifetimes, after-commit SSE, multi-process refresh and authorized channels |
| [D01–D09](roadmap/05-data.md) | Active Record queries, associations, callbacks, migrations, fixtures, multiple DBs, composite keys and encryption | Typed SQL, explicit transactions, SQLite then PostgreSQL, forward migrations and provider tests |
| [W01–W06 · A01–A03](roadmap/06-web.md) | Action View, controllers, routing, middleware, assets, API-only, I18n, authentication and credentials | Typed views, native client derivation, local effects and explicit policy checks |
| [H01–H11](roadmap/11-interactivity.md) | Hotwire Drive, Frames, Streams and Stimulus workflows | Ordinary HTML first; typed Blood enhancements only where the browser target proves the needed DOM operations |
| [B01–B11](roadmap/07-services.md) | Active Job, Mailer, Mailbox, Storage, Text, fragments and HTTP caching | Test providers, durable work, private file access and visibility-aware invalidation |
| [P01–P08](roadmap/08-delivery.md) | Instrumentation, deployment packaging, plugins, engines, upgrades and templates | A native release bundle, source-linked diagnostics and rehearsed recovery |
| [L01–L06](roadmap/09-agents.md) | Convention over configuration for people and tools | Predictable files, small context responses, change-aware checks and protected hand edits |
| [T01–T06](roadmap/10-proof.md) | Test suites, CI, system tests and benchmarks | Independent acceptance, repeatable agent comparisons, local replay, maintainability handoff and optional docs tools |
| [V01–V07](roadmap/13-delivery-modes.md) | Static generation, server rendering and mixed releases | Shared public routes, subpath hosting, page budgets, selective rebuilds, streaming and compression |
| [I01–I07](roadmap/14-islands.md) | Interactive components on otherwise ordinary pages | Typed Wasm islands, selective loading, server actions, live visits and state-preserving development reloads |
| [R01–R04](roadmap/12-connected-apps.md) | Connected applications | Authorized collections, reconciliation, offline replicas and installed mobile readers |
| [D10–D13 · W07–W09 · A04–A05 · B12–B14 · S13 · P09 · T07](roadmap/15-full-stack.md) | Full-stack app workflows | Shared model changes, scoped reporting, transactional writes, identity, service controls and integration helpers |
| [V08–V12 · I08–I10 · P10](roadmap/16-modern-web.md) | Content, navigation and deployment | Collections, route rules, regeneration, previews, nested layouts, shared reads, client and offline modes, host checks |
| [X01–X24](roadmap/17-extensions.md) | Optional packages and integrations | Upgrade paths, reusable adapters, independent provider checks and follow-up candidates |
| [E01–E12](roadmap/18-applications.md) | Application trials | One complete user journey per app, repeated from a fresh project before offering a recipe |

The [one-repository mobile experiment](roadmap/12-connected-apps.md#r04-deliver-the-same-reader-on-ios-and-android) requires installed iOS and Android tests. The [host notes](IDEAS.md) track the existing adapters, the need for a macOS host for iOS and separate ideas for desktop windows and cross-target server bundles.

## Product decisions to test

**Use Blood throughout.** The framework, CLI, generators, applications, developer tools, browser logic, benchmarks and test harnesses must be written in Blood. HTML, CSS, SQL and data files are application assets. Keep complete HTML responses and native streaming clients working if the pinned browser target cannot provide live updates using Blood alone.

- **Prefer one ordinary place to edit.** A model owns the reader query. Typed routes, clients and tool metadata come from the same declarations. The agent can discard any derived index and still understand the app.
- **Keep the fast path local.** A short app guide, `vamp context`, a precise diagnostic and a focused test work without a model subscription. Test the guide and CLI on a small model. Measure accepted changes, input, output, cached tokens and retries [separately](BENCHMARKS.md).
- **Show the evidence.** Let a visitor replay the draft leak from brief to browser result. Publish the files read, smallest corrective diff and test outcomes from a reviewed run. Keep comparisons empty until matched runs exist.
- **Separate concurrent I/O from parallel CPU work.** The first worker experiment can fail. Preserve a measured inline baseline. Label hardware and runtime limits, and show overload and data isolation before making a speed claim.
- **Keep Rails familiarity at the workflow level.** Use typed effects instead of implicit global dependencies, checked derives for repetitive code, a typed runner for app tasks and forward compensating migrations. Ruby syntax, Rails internals and gem compatibility are outside this target.
- **Keep the experiment local.** Pin [Blood 0.0.30](https://github.com/anomalyco/blood/tree/v0.0.30) initially. Treat the [upstream safety limits](https://github.com/anomalyco/blood/blob/v0.0.30/.github/SECURITY.md), driver support and independent review as release gates. Use fictional data. A working container is only a local rehearsal.
