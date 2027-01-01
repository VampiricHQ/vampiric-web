# Content, navigation and deployment

These briefs extend the [publication planner](../framework/web/STATIC.md), [islands](../framework/web/ISLANDS.md) and [app conventions](CONVENTIONS.md). The framework references illustrate workflows. Preserve one editable route registry in `config/routes.blood` and keep reader policy in the application's data code.

See [verified work](../ROADMAP.md#verified-work) for completed trials. Use Blood 0.0.30 for project code, browser logic and tests. Run the checks from `framework/`. Use only pinned, unmodified external browser hosts. Keep generators, build commands and installation in [Vamp CLI](https://github.com/VampiricHQ/cli). A deployed app must work without the CLI.

For browser trials use matching Chromium and ChromeDriver binaries. For V12 and I08–I10 set `VAMP_BLOOD_WEB` to the absolute path of the [pinned Blood Web checkout](../framework/web/ISLANDS.md#build-the-island-examples). A skipped browser case leaves that target unverified.

## V08 Build pages from typed content collections

- [x] [Typed collections and rebuild checks](../framework/test/collection_tests.blood) passed for local page and author snapshots.

**Requires** V04

**Files** New `framework/web/collections.blood`, `framework/web/static_rebuild.blood`, `framework/probes/publication/` and new `framework/test/collection_tests.blood`.

1. Model [page and data collections](https://content.nuxt.com/docs/collections/types) with typed fields, stable source keys and revisions. Join guide pages to author records from two local fixtures. Only pages expand into named routes.
2. Record references from each public output to its inputs. Report duplicate keys, missing required authors and cyclic inclusions with both source locations.
3. Compare complete snapshots to detect deletions. Invalidate dependent pages and indexes, including the previous URL after a rename.

**Verify** Run `blood test --engine native test/collection_tests.blood`. Editing one author refreshes both linked guides and leaves a third untouched. Removing a guide yields the same files as a clean export. A broken reference preserves the last good edition.

**Stop** Keep [source connectors](https://www.gatsbyjs.com/docs/content-and-data/) and format parsers in separate extensions. An incomplete fetch cannot establish deletion.

## V09 Resolve delivery rules for each named route

- [x] [Local route plan and HTTP checks](../framework/test/route_plan_tests.blood) passed with English and French mounts.

**Requires** V03 W06

**Files** `framework/web/{routing,delivery,locale}.blood`, `framework/server/routing.blood` and new `framework/test/route_plan_tests.blood`.

1. Add [hybrid rendering rules](https://nuxt.com/docs/4.x/guide/concepts/rendering#hybrid-rendering) to existing registrations. Choose static or server delivery, response headers, redirects and internal rewrites to named destinations.
2. Resolve each setting from the route, then its nearest group, then app defaults. Match literal segments before parameters. Reject ties, cycles and aliases that shadow protected paths.
3. Materialize a private plan with method, localized URL, owner, effective settings and source locations. Use it for both dispatch and export.

**Verify** Run `blood test --engine native test/route_plan_tests.blood`. Compare GET and HEAD through English and French mounts. Verify the literal route wins, redirects preserve the mount, rewrites enforce destination access and ambiguous rules fail before staging.

**Stop** A delivery rule cannot grant access or make personalized output public.

## V10 Generate public pages on demand and refresh them

- [x] [Local server regeneration tests](../framework/test/regeneration_tests.blood) passed for coalescing, expiry, invalidation and withdrawal.

**Requires** V09 V04 B11

**Files** `framework/web/{delivery,static_rebuild}.blood`, new `framework/server/regeneration.blood` and new `framework/test/regeneration_tests.blood`.

1. Give selected public catalog routes a server owner for [first-request generation](https://www.gatsbyjs.com/docs/reference/rendering-options/deferred-static-generation/). Coalesce concurrent renders by release, locale, route and parameters.
2. Support timed expiry and [on-demand invalidation by path or tag](https://nextjs.org/docs/app/guides/incremental-static-regeneration) after commit. Separate product details from category listings.
3. Recheck visibility before reusing a page. Replace it atomically only if its source revision remains public and current. Bound pending work and retry after a failed render.

**Verify** Run `blood test --engine native test/regeneration_tests.blood`. Two simultaneous cold reads trigger one render. Advance the clock, invalidate a category and race withdrawal against refresh. Unrelated pages stay warm. Withdrawn URLs return 404 even with an old validator.

**Stop** Reject this mode on static hosts. Never serve stale output when visibility is uncertain.

## V11 Preview and publish a specific editorial revision

- [x] [Revision and no-script browser trials](../framework/test/editorial_revision_tests.blood) passed with the SQLite Field Notes fixture.

**Requires** V03 W05

**Files** `framework/probes/publication/app/data/preview.blood`, `framework/probes/publication/config/routes.blood` and new `framework/test/editorial_revision_tests.blood`.

1. Extend Field Notes with two unpublished revisions of one published story. Scope the existing preview grant to an editor, story, revision and expiry. Show a [preview banner and exit form](https://nextjs.org/docs/app/guides/draft-mode).
2. Render the selected revision with private, non-storable responses. Recheck access on every read. Keep the public URL on the approved revision.
3. Require the expected revision on publish and withdrawal. Use the existing after-commit signal to notify readers or request an export.

**Verify** Run `blood test --engine native test/editorial_revision_tests.blood`. Two editors see distinct previews. Reject stale approval and expired grants. Check exit, publish, withdrawal and rebuild. Scan public files and logs for draft text.

**Stop** Use server routes for immediate withdrawal. Distributed snapshots remain public until replacement and cache expiry.

## V12 Stream a dashboard with nested layouts and independent panels

- [x] [Dashboard and Chromium tests](../framework/test/browser/panel_tests.blood) passed over a direct local connection.

**Requires** V05 I06

**Files** `framework/web/{view,frame}.blood`, `framework/server/stream_page.blood`, `framework/client/island_visit.blood` and new `framework/test/browser/panel_tests.blood`.

1. Nest a team dashboard inside the site layout. Authorize the page and [parallel panels](https://nextjs.org/docs/app/api-reference/file-conventions/parallel-routes) before streaming. Give each panel a loading state, error view and retry action.
2. Start independent reads together. Stream the shell and ready content in document order. Bound delayed work, isolate failures and cancel on disconnect.
3. Open a task link as a keyboard-accessible dialog on enhanced visits. Serve a full detail page at the same URL on direct entry.

**Verify** Run `blood test --engine native test/browser/panel_tests.blood`. Hold one panel until another is visible. Fail and retry it without resetting sibling input. Check denied content, Back, focus restoration and direct reload without Wasm.

**Stop** Keep buffered HTML available. Record browser and proxy buffering separately.

## I08 Share typed reads across rendering and navigation

- [x] [Request-local reads](../framework/web/ISLANDS.md#share-a-read-across-a-layout-and-two-islands) and [Chromium navigation](../framework/test/browser/navigation_data_tests.blood) verified with two islands and budgeted previews.

**Requires** I04 I05 I06

**Files** `framework/web/island.blood`, `framework/client/{island_action,island_visit}.blood` and new `framework/test/browser/navigation_data_tests.blood`.

1. Give a layout and two islands one [request-scoped loader](https://nuxt.com/docs/4.x/getting-started/data-fetching) keyed by typed arguments, viewer and locale. Serialize only allowed fields and the revision for initial activation.
2. On enhanced navigation, [prefetch selected links](https://nuxt.com/docs/4.x/getting-started/routing#navigation) within a byte budget. Allow only explicitly public, read-only destinations. Revalidate on use.
3. Cancel obsolete reads, ignore late results and clear state on identity changes. Preserve native links when the host lacks support.

**Verify** Run `blood test --engine native test/browser/navigation_data_tests.blood`. Count one initial query and zero duplicate hydration requests. Reverse two visits, withdraw a prefetched item and switch accounts. Verify no stale render, private prefetch or budget overrun.

**Stop** Keep request data out of global state. Never replay a write during navigation.

## I09 Run a client-rendered workspace behind ordinary links

- [x] [Workspace comparison](../framework/probes/workspace/README.md) and [Chromium trial](../framework/test/browser/workspace_tests.blood) verified navigation, ordinary links, account changes and revoked access.

**Requires** I08

**Files** `framework/client/island_visit.blood`, new `framework/probes/workspace/` and new `framework/test/browser/workspace_tests.blood`.

1. Compare an island-based task board with an opt-in [single-page workspace](https://nextjs.org/docs/app/guides/single-page-applications). Derive supported deep links from named routes. Keep unrelated pages free of workspace code.
2. Render board and detail views in one Blood client shell. Share selection and filters in memory, encode shareable choices in the URL and retire listeners on exit.
3. Recheck every read and mutation on the server. Clear shared state on access loss. Supply an ordinary HTML path when startup fails.

**Verify** Run `blood test --engine native test/browser/workspace_tests.blood`. Verify direct entry, reload, Back, one document across enhanced visits, denied edits and account switching. Compare transferred bytes and interaction latency with the island baseline.

**Stop** Keep the experiment scoped to the board. Unknown URLs still return 404.

## I10 Install a public field guide and reopen it offline

- [x] [Chromium 159 on Linux](../framework/probes/offline_guide/README.md) reopened the installed guide with the server stopped. The shared host supports local storage. Offline startup requires a fresh HTTP-cached shell. The [browser test](../framework/test/browser/offline_guide_tests.blood) also covers truncated JSON responses and online recovery after eviction.

**Requires** I04 R03

**Files** `framework/web/publishing.blood`, new `framework/probes/offline_guide/` and new `framework/test/browser/offline_guide_tests.blood`.

1. Probe [web app installation](https://nextjs.org/docs/app/guides/progressive-web-apps), service worker registration, scoped fetch handling and persistent cache access in a stock browser through an unchanged host.
2. Derive a manifest, icons and versioned cache list from the mounted public guide. Exclude previews, authenticated responses and writes. Activate only complete editions.
3. Install, close the browser, disconnect and reopen with the same profile. Show the saved edition date and an explicit offline miss. Reconnect to update.

**Verify** Run `blood test --engine native test/browser/offline_guide_tests.blood`. Require a real offline restart, readable cached pages, zero private entries, recovery from eviction and preservation of the previous edition after an interrupted update.

**Stop** Record unsupported host calls per browser. Installation alone leaves offline support open. Keep online reading usable.

## P10 Check deployment adapters against route requirements

- [x] All [adapter and route tests](../framework/test/deployment_adapter_tests.blood) passed locally, including Docker, a file host, the native server and a separate cold process probe. See [the deployment contract](../framework/APPLICATIONS.md#check-a-deployment-plan-before-packaging). No hosted claim.

**Requires** V09 P06

**Files** `framework/web/delivery.blood`, `framework/test/container_smoke_tests.blood`, new `framework/test/deployment_adapter_tests.blood` and the CLI release builder.

1. Define a versioned [adapter contract](https://nextjs.org/docs/app/guides/deploying-to-platforms) for artifacts, routing, headers, streaming, durable storage and background work. Derive required capabilities from the route plan and declared providers.
2. Have the CLI compare requirements with static host, native server and container profiles before packaging. Report each incompatible route and missing capability.
3. Run the same public fixture across all three targets. Probe [serverless and edge targets](https://nuxt.com/docs/4.x/getting-started/deployment) separately for Blood runtime support, cold starts and execution limits.

**Verify** Run `VAMP_TEST_CONTAINER=1 blood test --engine native test/deployment_adapter_tests.blood`. Compare public bytes, redirects and misses without the CLI installed. Reject server routes on static hosts. Restart both dynamic targets and verify persistent data.

**Stop** Report local checks separately. Require actual target execution before claiming hosted support.
