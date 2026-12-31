# Wasm islands on static and server pages

The [island starter](../framework/web/ISLANDS.md) adds independent Blood interactions to useful HTML. Two instances can share a compiled module while keeping their state separate. The starter requires a pinned external DOM host. Ordinary HTML builds keep their existing toolchain.

The [static starter](../framework/web/STATIC.md#browser-code-in-static-pages) loads one title rule. The [dedicated WebKitGTK host](11-interactivity.md#h03-prove-access-to-real-html-elements-from-blood) already handles real DOM events. The [comparison](BLOOD-WEB.md) explains what remains to prove. I01 tests host feasibility. I02 can proceed independently against a deterministic Blood test adapter. I03 requires both.

Use Blood 0.0.24 for all project code and tests. Run framework tests from `framework/`. Keep generator, packaging and development command changes in [Vamp CLI](https://github.com/VampiricHQ/cli). New paths and capabilities in these briefs are proposals.

## I01 Prove a Blood island in an ordinary browser

- [x] [Stock Chromium on Linux](../framework/probes/wasm/README.md#i01--independent-title-hints-in-stock-chromium) handled two independent forms, three form replacements and ordinary submission through three startup failures using the pinned external Blood Web slots host. Firefox and stock WebKit are untested. I03 covers full root removal.

**Requires** H11

**Files** `framework/probes/wasm/`, `framework/test/browser/wasm_host_tests.blood`, new `framework/test/browser/island_host_tests.blood`, `framework/client/BEHAVIORS.md` and `tools/webkit/README.md`.

1. Establish three baselines separately. Exercise the static starter's exported title rule, the direct module-script probe and the dedicated host. Record which can load a module, observe input, update a specific element and disconnect it.
2. Try a stock browser with a versioned Blood module and an existing, unmodified external host. Compare the host's required exports, memory ownership, event protocol and markup with our v1 client. Record the exact dependency, licensing, browser policy requirements and transferred bytes. Blood Web's `bw_call` and Vampiric's title exports are different interfaces.
3. Render two labelled forms from Blood. From WebDriver type in each, remove and remount one using the page's own controls, then submit. Observe changes through visible HTML and count real requests. Repeat with the host blocked, the module missing and a mismatched version.

**Verify** Run `blood test --engine native test/browser/island_host_tests.blood` in stock Chromium. Require two independent pre-submit hints, no typing requests, one handler per mount and one native submission when enhancement is unavailable. Record Firefox and WebKit results separately. Verify the original browser probes still report their actual outcomes.

**Stop** No new JavaScript glue, generated scripts, injected test logic, custom browser extensions or compiler repin. If the host cannot perform the operations, publish the smallest missing capability and leave I01 and dependent browser claims open. A module download or WebKitGTK success alone cannot pass this gate.

## I02 Describe typed island roots and their assets

- [x] The [component tests](../framework/web/island_tests.blood) and client boundary checks passed. The matching CLI checks literal registrations and reports the module, view, source and focused test. This gate covers the deterministic adapter.

**Requires** H10 W02

**Files** `framework/web/{view,assets}.blood`, `framework/client/behavior.blood`, `framework/test/{client_boundary,behavior_wasm,wasm_assets}_tests.blood`, new `framework/web/island_tests.blood`, app-relative `app/interactions/` and `config/interactions.blood`.

1. Extend the existing interaction registry with a stable component name, instance key, versioned input type, initial state, event handler and typed view. Render a filter and a second widget using ordinary accessible HTML. Derive both the initial view and client state from the same public inputs.
2. Bind local targets and encode only explicit, bounded public fields. Test hostile text, malformed input, missing targets, duplicate keys and obsolete versions. Keep sessions, entire model records and server capabilities out of the module and serialized state.
3. Plan a versioned manifest mapping registrations to checked, fingerprinted modules. Deduplicate shared bytes, retain the existing v1 path and leave the generic asset allowlist strict. Expose the source registration, view, module and nearest test through existing CLI inspection.

**Verify** Run `blood test web/island_tests.blood` and `blood test --engine native test/client_boundary_tests.blood`. Compare initial HTML and events using a pure Blood test adapter. Exercise two instances with the same local target names and a second component type. Prove an invalid registration reports its editable source and a plain page emits no host reference.

**Stop** Limit the first contract to independent, non-nested roots. Keep the render and manifest tests runnable without a browser. Real browser activation belongs to I03.

## I03 Hydrate independent islands in both builds

- [x] The [generated starter](../framework/test/browser/island_mount_tests.blood) passed on stock Chromium in static and server releases. Two filters shared a transfer and retained separate values. The keyboard journey survived missing assets, invalid state and repeated replacement.

**Requires** I01 I02

**Files** `framework/client/`, `framework/server/assets.blood`, `framework/web/static_site.blood`, new `framework/test/browser/island_mount_tests.blood`, the CLI's static and server builders and interaction generator.

1. Build one example with two copies of an archive filter and a second component in another module. Package it as static files and as a server page. Derive the host and module links from the page's registered roots. Keep HTML-only builds independent of the Wasm toolchain.
2. Adopt existing nodes in place. Preserve focus, selection and text entered during startup. Keep mutable state and event delivery scoped to an instance. Share downloads by content digest. Reject stale inputs or a mismatched DOM locally and retain the working HTML.
3. Dispose listeners, timers and pending work on removal or replacement. Ignore late callbacks. Isolate a missing module, trap or bad root from other components. Report a bounded diagnostic with the component name and source location in development.

**Verify** Run `blood test --engine native test/browser/island_mount_tests.blood` against both release outputs from a clean app. Check node identity, independent values, one transfer per module, listener counts after repeated replacement and a working sibling after failure. Block the host and then Wasm and complete the same keyboard journey.

**Stop** A global ready event cannot establish hydration. Keep the v1 loader and server forms working. Enable only the tested browser and host combinations.

## I04 Load enhancements only when needed

- [x] [Both releases](../framework/web/ISLANDS.md#observed-in-chromium) passed all five schedules, cold and warm network checks and native form submission without scripts. Interaction scheduling accepts clicks only. Input typed before attachment remains visible and reaches Blood on the next input event.

**Requires** I03 V02

**Files** `framework/web/{view,assets}.blood`, `framework/client/`, new `framework/test/browser/island_loading_tests.blood`, `framework/browser/measurement.blood` and the V02 build report.

1. Compare an article, an archive with native disclosure controls and an archive with a filter island. Derive runtime requirements from the rendered page. Prefer native controls when they meet the keyboard and focus requirements. Emit no host or module for the first two pages.
2. Support immediate, visible, idle, first-interaction and explicit activation with feature checks and documented fallback. Do not preload deferred modules. Cancel pending activations on removal. Handle the first click, typed input or submit exactly once even when startup is delayed.
3. Show why a page loads each asset, what can be deferred and what arrived on the wire. Add an opt-in budget check to the build. Repeat with a shared component and a second page under a mount prefix.

**Verify** Run `blood test --engine native test/browser/island_loading_tests.blood`. Assert zero script and Wasm requests for the article and native controls, no premature module request for an offscreen filter, one activation on first use and zero double submissions. Compare cold and warm bytes and first usable interaction against plain HTML in both delivery modes.

**Stop** Keep unsupported schedules explicit. Never hold native navigation or a form submit indefinitely. A smaller eager bundle is inconclusive if deferred work delays the first interaction.

## I05 Connect typed reads and writes to existing actions

- [x] [State tests](../framework/client/island_action_tests.blood) and a [two-profile Chromium test](../framework/test/browser/island_action_tests.blood) passed with a freshly generated owned Note. This proves an adapter and one edit flow. The scaffold does not install an island automatically.

**Requires** I03 W03 W05

**Files** `framework/client/{forms,forms_tests}.blood`, `framework/server/{api,mutations}.blood`, new `framework/client/island_action_tests.blood` and `framework/test/browser/island_action_tests.blood`, generated `app/actions/` and `app/interactions/`.

1. Derive an island read and a revision-checked save from an existing JSON controller. Keep the ordinary HTML action and server validation. Use one public projection and map validation errors, conflicts and lost access to typed outcomes.
2. Add a Blood test adapter for input events, request IDs, replies, cancellation and time. Seed an authorized initial read where appropriate. Coalesce identical reads, discard late results and clear prior state on identity changes. Never replay an uncertain write automatically.
3. Exercise one accessible inline edit. Preserve a rejected value and focus the error. Re-read after a conflict and let the user decide how to proceed. Keep the server responsible for permissions and form protection.

**Verify** Run `blood test client/island_action_tests.blood` and `blood test --engine native test/browser/island_action_tests.blood`. Reverse two replies, revoke access mid-read, race two saves and drop a write response. Compare actual writes and rendered state with fresh authorized reads and repeat the form path without Wasm.

**Stop** Reuse the existing JSON contract. Leave persistent queues, subscription merging and offline conflicts to R01–R03.

## I06 Keep islands correct across visits and live updates

- [x] The [two-layout reader](../framework/probes/connected/README.md#visits-validation-and-read-only-refresh) handled Back, Forward, a reversed reply, a cancelled fetch, invalid input, withdrawal and revocation. The fixture checks subscriptions and handlers. General HTML navigation still belongs to the browser.

**Requires** I03 H08 S12

**Files** `framework/client/{visit,forms,reconcile}.blood`, `framework/live/README.md`, `framework/test/browser/{visit_order,live_posts}_tests.blood` and new `framework/test/browser/island_visit_tests.blood`.

1. Bind the existing Blood visit, frame and reconciliation decisions to the ordinary browser host one capability at a time. Keep native links, forms, modified clicks and manual refresh available. Fall back to a full visit on an unsupported response.
2. Give each region one owner. When a frame or page changes, retire the old roots before mounting replacements. Preserve unaffected input, focus and scroll. Prevent a late read or callback from writing into a new page at the same URL.
3. Have two readers handle a public invalidation, reconnect and withdrawal by fetching the authorized representation again. Keep record contents out of notifications. Stop work on sign-out, access loss and page exit.

**Verify** Run `blood test --engine native test/browser/island_visit_tests.blood`. Exercise Back, Forward, reversed responses, an invalid form, reconnect and removal while an island is loading. Count subscriptions and handlers before and after navigation. Repeat with enhancement disabled and retain the ordinary read-only watch path.

**Stop** Report visits, editing and live updates separately for each browser. Keep transport fallback independent of any claim about reliable event history.

## I07 Keep compatible state through development reloads

- [x] The [Chromium test](../framework/test/browser/island_reload_tests.blood) exercised CSS, a failed build, compatible replacement and a shared contract change. State restoration is opt-in for the versioned archive filter on loopback. Other changes can require a refresh.

**Requires** I03 C03

**Files** `framework/client/`, new `framework/test/browser/island_reload_tests.blood`, `framework/test/release_smoke_tests.blood`, CLI development watcher and build diagnostics.

1. Extend the existing restart-on-success loop. Classify CSS, component, shared contract and server changes by dependency. Keep the last working app available through a compiler error and point to the editable file.
2. Swap styles without losing focus. Restore only an explicitly versioned, bounded in-memory state on a compatible module replacement. On incompatibility explain the reset and protect unsaved input. Clear state on sign-out. Keep development controls on loopback.
3. Exercise a server change that alters a shared type. Activate a compatible pair together or offer a full refresh. Exclude development routes, traces, state and reload assets from both release outputs.

**Verify** Run `blood test --engine native test/browser/island_reload_tests.blood` and `blood test --engine native test/release_smoke_tests.blood`. Edit CSS, change a label, break compilation, repair it and change an input type. Measure edit-to-visible time, retained values, resets and listener counts. Inspect release manifests and requests for development artifacts.

**Stop** Keep this development-only. Do not persist form contents or credentials to disk. Report a full restart separately from a state-preserving swap.
