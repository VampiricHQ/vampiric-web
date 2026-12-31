# One app for static publishing and server requests

A public article can be a file or a response. [Field Notes](../framework/APPLICATIONS.md#keep-the-archive-static-and-add-a-private-preview) keeps the URL, reader policy and page when delivery changes. V05 and V06 are independent server improvements. None requires a browser runtime.

Follow the [comparison](BLOOD-WEB.md) and [app conventions](CONVENTIONS.md). Extend Web and Server here. Changes to builds, generators, development commands and their JSON output belong in [Vamp CLI](https://github.com/VampiricHQ/cli). Run the framework tests from `framework/` with Blood 0.0.24 and use disposable apps for CLI checks. New test files below are proposed.

## V01 Render one public route at build time or on request

- [x] The [planner](../framework/web/delivery.blood) and [Field Notes](../framework/probes/publication/) passed a [real socket comparison](../framework/test/delivery_tests.blood) before noon, at noon and after withdrawal. [Night Journal](../framework/journal/test/static_tests.blood) reuses its public English views for one reader window. Its normal build still starts a server.

**Requires** W04 W01 T02

**Files** `framework/web/{routing,static_site,static_site_tests}.blood`, `framework/journal/{config/routes,app/data/post,app/pages/posts}.blood`, new `framework/test/delivery_tests.blood` and a fictional publication fixture.

1. Write independent expectations for the archive and detail pages with a draft, a published story and a story due at noon. Serve both pages from named routes. Add an explicit export choice to the same registrations. Leave all other routes request-only.
2. Expand the public records into concrete paths with the existing typed route builder and static file checks. Give each output a unique export ID and retain its source route and typed parameters for dispatch. Report both origins for aliases, repeated keys and conflicting files. Reject writes, authenticated pages and per-viewer output.
3. Pass a single clock reading and a consistent read snapshot through the same reader query and typed pages for each build. Keep `config/static.blood` responsible for orchestration. Keep existing fixed-page and custom directory exporters working.

**Verify** Run `blood test web/static_site_tests.blood` and `blood test --engine native test/delivery_tests.blood`. Compare links, canonical URL, title, escaped body, images and missing records on both paths before noon, at noon and after withdrawal and rebuild. Scan every output for a private sentinel. Change the page once and observe both outputs change.

**Stop** Require explicit public eligibility. A GET method alone cannot establish it. Keep access checks in the model and action, with no parallel list of route patterns.

## V02 Publish under a subpath and explain each page

- [x] A [generated site](../framework/test/static_publish_tests.blood) passed at both mounts, including browser requests and preserving a good edition after three build failures. Reports cover declared local resources.

**Requires** V01 W02

**Files** `framework/web/{static_site,static_media,assets}.blood`, `framework/web/STATIC.md`, new `framework/test/static_publish_tests.blood`, the CLI static builder and the app's optional SEO adapter.

1. Give the exporter one origin and mount path. Resolve page links, canonical URLs, images, CSS references, fonts and optional browser assets through it. Keep output filenames relative to the staging root. Identify broken references before publication.
2. Derive optional sitemap, robots rules and host headers from the plan. Reuse the SEO adapter when installed. Exclude private and unlisted URLs from discovery. Reject conflicting app-owned files. Explain which files the site owner must install at the origin root for a subpath host.
3. Produce a deterministic private report of each route, destination, renderer and referenced files. Count HTML, CSS, media, browser host and Wasm bytes, splitting eager and deferred loads. Deduplicate shared assets by digest. Allow a per-page budget with a diagnostic naming the offending asset and view.

**Verify** Run `blood test --engine native test/static_publish_tests.blood`. Serve the same export at `/` and `/journal/` in separate runs. Crawl both, including CSS and 404 links. Compare report sizes against the files and the browser request log. Test a missing asset, an exceeded budget and a failed build over a good release.

**Stop** Keep source paths and build reports out of public output. Custom exporters with unknown dependencies must report incomplete coverage. Preserve the existing check for manually edited `dist/`.

## V03 Package static pages and server routes together

- [x] [The mixed release test](../framework/test/mixed_release_tests.blood) exercised static and live owners, two preview grants, direct links, relocation and rollback. The development CLI requires the explicit mixed entry point.

**Requires** V02 P02 A02

**Files** `framework/web/{routing,static_site}.blood`, `framework/server/{routing,assets}.blood`, `framework/APPLICATIONS.md`, new `framework/test/mixed_release_tests.blood`, CLI build, preview and release packaging.

1. Extend the release plan to produce a public file tree and a native server bundle from the same revision. Give each method and canonical path one owner. Check aliases, parameter overlaps, redirects, reserved paths and asset collisions before writing anything.
2. Keep published articles static and a signed-in editorial preview dynamic. Make the server or a local routing fixture serve exactly the declared files and forward only declared server routes. Unknown paths return 404. Never use a static fallback for a denied request.
3. Validate the pair together, relocate it and rehearse a rollback. Describe how to move one detail route to request-time rendering while retaining its URL and retiring old files. Preserve pure static, server-only and API builds.

**Verify** Run `blood test --engine native test/mixed_release_tests.blood`. The public tree works with the server stopped. With the server running, two users see only their permitted previews. After moving a route, check direct links, HEAD and misses through the local front end. An incompatible pair fails before promotion.

**Stop** Keep the first proof local. Label snapshot freshness explicitly. Routes requiring immediate revocation must stay on the server. Rolling back must never silently republish withdrawn content.

## V04 Rebuild only affected public pages

- [x] [Orchard](../framework/test/static_rebuild_tests.blood) reproduced every clean byte after edits and withdrawal. It rendered zero pages unchanged and one detail for a body edit. CLI failure injection checked rollback before the receipt change.

**Requires** V02 B10 T02

**Files** `framework/web/{static_site,static_media}.blood`, `framework/web/STATIC_BENCHMARK.md`, new `framework/test/static_rebuild_tests.blood`, the CLI exporter cache and staging tests.

1. Record private dependencies for one publication fixture. Include record revisions, list membership and order, publication time boundaries, layouts, locale, media, assets, render code and toolchain. Recheck the public set from a fresh snapshot on every build.
2. Reuse verified output only when all inputs still match. Render affected pages, rebuild derived indexes and remove stale pages and unreferenced media. Fall back to a clean render when dependencies are unknown, incomplete or inconsistent.
3. Assemble a fresh staging tree, check it and use the existing replacement safeguards. Report which pages rendered, which were reused and why, separately from compilation cache hits.

**Verify** Run `blood test --engine native test/static_rebuild_tests.blood`. Compare every public byte with a forced clean export after no change, one body edit, a slug change, a shared image replacement, a layout edit, noon, withdrawal and cache damage. Require zero page renders for unchanged inputs and no unrelated detail renders for the body edit. Interrupt publication and recover the prior output.

**Stop** Restrict reuse to known inputs. Keep opaque directory exporters on their existing full-render path. Report elapsed time only after output equivalence passes.

## V05 Stream an ordered HTML response

- [x] The [loopback proof](../framework/server/STREAMING.md) verified an early article, bounded buffering, cancellation, drain, pre-header errors and recovery inside the document. Proxy and browser timings remain separate.

**Requires** S02 W01 B11

**Files** `framework/web/view.blood`, `framework/server/{server,server_tests}.blood`, `framework/journal/app/pages/posts.blood` and new `framework/test/stream_page_tests.blood`.

1. Reproduce a delayed related-stories section on one public detail page. Resolve access, status, metadata and response headers before sending bytes. Keep the standard buffered view as the reference. Render the article before the delayed section.
2. Use Blood's `http.Outcome.Pull`, `http.Exchange.pull` and `http.PullStep.Wait` with bounded pending bytes and an explicit wakeup. Keep work off the reactor while waiting. Cancel producers on timeout, disconnect and drain.
3. Send typed, escaped sections in order. Return a normal error before committing headers. After that point close the page with a safe fallback. Skip streaming for HEAD, bodyless responses and cases needing a completed body for a validator.

**Verify** Run `blood test --engine native test/stream_page_tests.blood` against a real loopback listener. Hold the final section until a client sees the article. Complete a second request meanwhile. Compare the final document with buffered HTML. Test a slow reader, a late error, denial and disconnect. Record peak queued bytes, outstanding work and first useful content.

**Stop** Keep buffering the default. A single-shot handler test or an SSE event cannot establish an early HTML flush. Report intermediary buffering separately.

## V06 Negotiate compressed assets and public HTML

- [x] [Gzip release and loopback checks](../framework/server/ENCODING.md) passed for CSS, Wasm, public HTML, conditional reads and withdrawal. Brotli remains unsupported.

**Requires** W02 B11 P02

**Files** `framework/web/{assets,conditional}.blood`, `framework/server/{assets,asset_loading_tests}.blood`, new `framework/test/encoding_tests.blood` and CLI asset packaging.

1. Add verified compressed variants to the fingerprinted asset manifest. Start with gzip. Accept Brotli only with a verified provider and a decoded byte comparison. Keep the original representation and charge all variants against bundle limits.
2. Select a permitted representation using encoding preferences, including zero weights, wildcards and identity. Return the matching length, content type, encoding, validator and `Vary` fields. Recheck existing visibility rules before any conditional response.
3. Evaluate bounded gzip on sufficiently large buffered public HTML. Exclude personalized responses, streamed pages and SSE. Record CPU, bytes and latency alongside the identity path.

**Verify** Run `blood test --engine native test/encoding_tests.blood`. Round-trip CSS, Wasm and HTML. Compare GET, HEAD and conditional requests, cross-encoding validators, rejected encodings, corrupt variants and stale release files. Verify a withdrawn page stays absent with a warm cache.

**Stop** Keep support specific to the encodings actually exercised. Never discover files by appending a suffix to a request path.

## V07 Prove a static site can grow into an app

- [x] [Automated journeys](../framework/test/publication_journey_tests.blood) passed both directions and caught an intentional visibility regression. [Independent guide trials](../bench/agents/PUBLICATION.md) found a missing setup step. A fresh public-only app then gained a preview without changing the public files.

**Requires** V03 T03 T05

**Files** `framework/APPLICATIONS.md`, `framework/test/cases/`, new `framework/test/publication_journey_tests.blood`, `bench/http/`, `bench/agents/` and [the comparison protocol](../BENCHMARKS.md#blood-web-comparison).

1. Give a maintainer a fresh static journal and a request to add a private preview without moving the public URLs. Give a second maintainer the reverse exercise from a server app. Supply the same independent assertions and record where they needed help.
2. Exercise a publish, scheduled release, withdrawal, build failure and recovery. Capture the editable files, duplicated rules, steps, elapsed time and failures. Verify the route inspection points to the reader policy, page, delivery choice and focused test.
3. Document both paths with tested commands and a minimal diff. Run the matched static and server cases independently. Add incremental, streaming, compression and browser observations as each becomes available.

**Verify** Run `blood test --engine native test/publication_journey_tests.blood`. Repeat from clean directories with only the published guide. Require unchanged public URLs, one policy, no private file or cached preview and no edits to generated framework copies. Deliberately break one visibility rule to prove the evaluator catches it.

**Stop** The walkthrough can ship on its own evidence. Leave unmatched comparison cells empty and identify the missing prerequisite. No ranking from a feature checklist or a single run.
