# Hotwire-style interactivity with Blood and WebAssembly

**Planned experience.** Open Night Journal on a slow connection. Read the first page as soon as the HTML arrives. Edit a title in place, keep the draft when validation fails and publish once. A second reader sees the post appear without losing their scroll position. Withdrawal clears both the list and the open detail page.

Blood renders ordinary HTML elements styled by Tailwind and daisyUI. The same URLs, forms, permissions and views work without a Wasm module. Enhance the DOM in place where supported. Keep the database, user identity and final validation on the server.

| Interaction | What owns it | First proof |
| --- | --- | --- |
| Immediate title feedback | One pure Blood rule compiled for native and Wasm | H01–H02 |
| Browser startup and asset delivery | A capability probe and the existing asset pipeline | H03, H05 |
| Drive-style visits | Ordinary anchors, URL history and a cancellable visit | H06 |
| Frame-style editing | A named HTML region and the existing form action | H04, H07 |
| Stream-style updates | Committed invalidations, authorized HTML and stable row IDs | H08 |
| Stimulus-style behavior | A typed Blood module attached to one element | H09–H10 |
| Evidence | Two readers, one editor and a comparison with plain HTML | H11 |

**Start with H01.** H04 can proceed independently after J03. Compiling Wasm proves portability. H03 separately tests browser integration. The pinned [Blood browser adapter](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/ui/web/README.md) uses separate host modules and a canvas renderer. Keep each enhancement off until its required DOM operations pass with Blood alone. Run Blood checks from `framework/` and proposed `vamp` commands from a disposable application.

## H01 Share one validation rule between the server and client

- [x] The shared rule lives in `framework/journal_rules` with pinned examples in `title_tests.blood`; native model tests exercise the same decision.

**Requires** J01

**Files** `framework/workspace.blood`, `framework/journal_rules/{package,title,title_tests}.blood`, `framework/journal/package.blood`, `framework/journal/app/data/post.blood`, `framework/journal/test/post_model_tests.blood`.

1. Pin the existing behavior of `save_draft` with cases for empty text, spaces, a newline, accented text and a title with surrounding spaces. Verify a rejected edit preserves the existing row.
2. Add a small app-owned library member `journal_rules` with `caps: []`. Move just the trimmed-empty decision into a pure function returning a typed outcome. Preserve the submitted text. The model maps the result to its existing `DraftError.BlankTitle` before writing.
3. Share those examples as data. Check the rule has no `needs` or transitive server dependencies. Exercise the original model tests without changing expectations. Once J03 exists, submit an invalid POST with no client feedback and require 422.

**Verify** Run `blood check`, `blood test journal_rules/` and `blood test --engine native journal/test/post_model_tests.blood`. A blank title fails on both paths. Editing the rule in one file must affect both suites.

**Stop** Extract one rule. Keep SQL, sessions, credentials and the publication decision out of the client package.

## H02 Compile the rule to Wasm and compare actual results

- [x] The Wasm probe under `framework/probes/wasm` and `test/wasm_parity_tests.blood` compare native and module results for the shared rule.

**Requires** H01

**Files** `framework/probes/wasm/{package,main,main_tests}.blood`, `framework/test/wasm_parity_tests.blood`, `framework/workspace.blood`, `framework/README.md`.

1. Add an isolated `journal_wasm` probe depending on `journal_rules`. Inspect the [target table](https://github.com/anomalyco/blood/blob/v0.0.30/docs/targets.md) and [Wasm export rules](https://github.com/anomalyco/blood/blob/v0.0.30/docs/guide/ffi.md#webassembly). Check wasm32 Clang and `wasm-ld`, including a configured `BLOOD_WASM_LD` override.
2. Start with a versioned scalar export taking a fixture number and returning a validation code. Include an invalid-fixture result. Use an exact export allowlist and a reachable root as in the [Blood benchmark](https://github.com/anomalyco/blood/blob/v0.0.30/bench/wasm/blood/bench.blood#L252-L266). Inspect final imports and exports.
3. From `framework/` create `tmp/` and run `blood build journal_wasm.root --target wasm32-unknown-unknown --emit cdylib -o tmp/journal.wasm`. Invoke a supported local Wasm runtime from the Blood test harness and compare each H01 result with native execution. Fail on a version mismatch, trap or missing symbol.
4. Add a bounded UTF-8 input export using the documented buffer interface. Test multibyte, malformed and oversized text. Specify buffer ownership and cleanup. Map failures to explicit codes. Measure module bytes and initialization cost. Keep parallel work on the native server.

**Verify** Run `blood test probes/wasm/` and `blood test --engine native test/wasm_parity_tests.blood`. Check identical native and module results and bounded memory over repeated calls. Record tool versions and which inputs ran.

**Stop** If the linker or runtime is absent, report that step as blocked. Compiler checks alone cannot establish parity. Keep the ordinary HTML build working.

## H03 Prove access to real HTML elements from Blood

- [x] Verified on Linux x86-64 with WebKitGTK 2.54.3, WebKitWebDriver 2.54.5 and the dedicated [Blood host and extension](../tools/webkit/README.md#observed-browser-operations). The real H02 module responded before submit. Separate checks covered removal, remount, navigation, focus, scroll, page exit, forms, SSE, same-origin reads, HTML parsing and cancellation. This result is specific to the opt-in host.

The [Chromium host probe](../framework/probes/wasm/README.md#chromium-host-probe) repeated with Chromium and ChromeDriver 159.0.8154.112. The server counted one module request, then zero in the blocked pass, with one ordinary submission per pass. Blocking an unrelated URL failed the check. Chromium rejected the module script. Ordinary web pages keep the HTML fallback.

**Requires** H02 J02

**Files** `tools/webkit/{host,extension}/`, `framework/probes/wasm/README.md`, `framework/test/browser/{webkit,wasm_host}_tests.blood`. Use the journal's typed views as a markup reference.

1. Serve a loopback fixture with a labeled input, a daisyUI button, an output element and the H02 module served as `application/wasm`. Start with an ordinary form that works even when the module never loads. Drive a real browser from Blood via WebDriver.
2. Prove the browser can instantiate the module, bind input events and write a message into that specific output element. No injected scripts, generated second-language glue or canvas imitation. The [current adapter](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/ui/web/README.md) alone is insufficient.
3. Record separate results for startup, event binding and removal, DOM reads and writes, same-origin fetch and cancellation, HTML parsing, forms, focus, history, scroll, page lifecycle and SSE. Save browser version, command and observed result. Reuse S07's stream probe when available.
4. Give S07 and W02 the same evidence. If startup fails, record the missing host operation and mark untested operations unknown. Keep native client tests independent.

**Verify** Follow the [WebKitGTK setup](../tools/webkit/README.md) and run `VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/webkit_tests.blood`. A keystroke must change the validation message before any form request. Block the module and verify the form remains usable. Repeat attachment and removal and check handlers never multiply. Run `VAMP_TEST_WASM_BROWSER=1 blood test --engine native test/browser/wasm_host_tests.blood` separately for Chromium.

**Stop** Record negative results honestly. Keep affected browser work open until it passes. A download, a standalone Wasm runtime or a test driver writing the message cannot establish DOM support.

## H04 Give a full page and a frame one renderer

- [x] Server-rendered frames ship in `framework/web/frame.blood` with `frame_tests.blood` and keyboard/theme coverage in the journal tests, independent of any browser module.

**Requires** J03

**Files** `framework/web/{frame,frame_tests}.blood`, `framework/journal/app/{views,controllers}/posts.blood`, `framework/journal/test/posts_tests.blood`. Start at `draft_form`, `render_posts` and `render_post`.

1. Follow the [Frames interaction model](https://turbo.hotwired.dev/handbook/frames). Wrap the local form in `<section id="post_editor" data-vamp-frame>`. Give the list a persistent `id="posts"` wrapper even when empty and each visible row a stable key such as `post_42`. Use typed helpers to derive IDs for links, forms and responses.
2. Have existing handlers render a document or the matching region using the same typed view. A normal GET returns the complete page. Treat a `Vamp-Frame` header as a presentation hint limited to declared targets. Set `Vary: Vamp-Frame` when output differs. Keep editor content out of caches.
3. Preserve the same authorization, validation and status. A reader URL cannot select an editor by header. Match form actions, labels, field errors and CSS classes in both renderings. Use complete class names in Blood views for [Tailwind discovery](https://tailwindcss.com/docs/detecting-classes-in-source-files).
4. Test visible, draft and unknown records. A hidden post must leave no row, key, per-record placeholder or private text in either representation.
5. Give the editor useful interaction before Wasm is available. Render a native `details` disclosure for editing with a styled `summary`. On a rejected save render it open with the existing invalid field focused. Keep a regular Edit link for direct visits. Verify keyboard use and both daisyUI themes with client assets blocked.

**Verify** Run `blood test web/frame_tests.blood` and `blood test --engine native journal/test/posts_tests.blood`. Compare the form extracted from a full page with the targeted response. Assert 422 preserves escaped input and a direct visit returns a complete styled page.

**Stop** Ship server-rendered regions independently of H03. Keep one set of routes and views.

## H05 Package optional Wasm through vamp

- [x] Verified [packaging and startup](../tools/webkit/README.md#test-the-packaged-client) with the dedicated WebKitGTK host on Linux x86-64. [Browser toolchain diagnostics](https://github.com/VampiricHQ/cli/blob/main/README.md#check-the-browser-toolchain) report linker and probe status separately from the two dated browser results. `vamp doctor --browser --json` keeps `local_browser` at `"unknown"` and enhancements disabled for ordinary local browsers until their loader is supported.

On December 27 the [portable client](../framework/client/README.md) shared Journal's title rules with no imports. Wasmtime executed both versioned exports. Blood 0.0.30 can resolve sibling namespaces in a larger workspace, so the [boundary test](../framework/test/client_boundary_tests.blood) builds with just the two permitted members. It then verifies that server, storage, CLI, filesystem and environment references fail.

[`vamp assets build --wasm`](https://github.com/VampiricHQ/cli/blob/main/README.md#package-the-blood-client) stages the two packages privately, validates the module and publishes it with CSS. The [CLI exercise](../framework/test/wasm_assets_tests.blood) verifies a missing linker, repeatability, a changed rule, an invalid function signature, an interrupted build and cleanup. In the [real browser exercise](../framework/test/browser/packaged_client_tests.blood), the reader requested only CSS. The post editor loaded its declared client. A missing file removed the binding and an incompatible ABI disabled it. All three cases preserved the same submitted text and followed the native redirect.

**Requires** H03 W02 C02

**Files** `framework/vamp/{commands,assets,toolchain,wasm_tests}.blood`, `framework/web/assets.blood`, `framework/test/wasm_assets_tests.blood`, `framework/workspace.blood`, `framework/client/{package,main}.blood`.

1. Add `vamp doctor --browser --json` to the registry. Report target, linker and module status separately from H03's observed browser capabilities. Untested browsers stay unknown. Never launch a browser or download tools on discovery.
2. Add a separate `vamp_client` workspace member for portable browser logic. Allow only explicit host operations and shared pure rules. Fail a build fixture that pulls in the server, storage or CLI. Keep credentials and privileged providers out of the module.
3. Add `vamp assets build --wasm` to W02. Compile a declared client entry, check versioned exports and permitted imports, fingerprint the module and publish its manifest atomically alongside the existing stylesheet. Preserve the last working build on failure.
4. Load one matching module only on pages with enabled behavior. Keep first paint and ordinary form submission independent of startup. A missing or incompatible asset disables enhancement. Host all assets locally.
5. Run a plain HTML build without the linker. Then explicitly request Wasm and expect a nonzero diagnostic naming the missing capability. Exercise a successful package on a supported host.

**Verify** Run `blood test vamp/wasm_tests.blood vamp/wasm_abi_tests.blood` and `VAMP_TEST_WASM=1 blood test --engine native test/wasm_assets_tests.blood`. Compare two identical builds, a changed client and an interrupted build. Pages without enhancements download zero Wasm bytes.

**Stop** Distinguish buildable artifacts from enabled browser features. Require only the capabilities each feature actually uses.

## H06 Make same-origin page visits feel instant

**Verified on Linux in the dedicated WebKitGTK host** · The [native adapter](../tools/webkit/README.md#test-reader-visits) runs the [shared visit decisions](../framework/client/VISITS.md). Browser tests cover a real Journal withdrawal, one-step history, keyboard scrolling, focus and overlapping reads. Standard browsers keep ordinary links.

Journal's [reader tests](../framework/journal/test/visit_tests.blood) verify a single focusable main region and opt in only the Post rows and detail Back link. The reader cache revision changed with this markup. Refresh, pagination, editor controls and Page links retain ordinary navigation.

**Requires** H05

**Files** `framework/client/{visit,visit_tests}.blood`, `framework/journal/app/pages/layout.blood`, `framework/test/browser/visit_tests.blood`.

1. Extend W02's navigation decisions with a pure state machine for [Drive-style visits](https://turbo.hotwired.dev/handbook/drive). Give each visit a sequence number and an outcome of native navigation, fetch, commit or discard. Use typed effects for fetch, history, focus and scroll so tests can provide deterministic versions.
2. Opt in ordinary same-origin GET links only. Preserve downloads, other targets, modified clicks, fragment links, external destinations and an explicit opt-out. Until H03 proves the necessary bindings, leave every click to the browser.
3. Cancel a superseded read where supported and ignore every late completion. Validate the final URL, HTML content type, layout revision and one matching main region before replacing it. On failure perform a normal GET. Never install executable content from a fragment.
4. Update document title, focus, history and scroll only on commit. Restore back and forward without adding a history entry. Revalidate on restoration so an old snapshot cannot reveal a withdrawn story. Never cache editor pages or credentials.

**Verify** Run `blood test --engine native client/visit_tests.blood` with reversed response order and `VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/visit_tests.blood test/browser/visit_order_tests.blood` with real links. Visit list → story → back → forward. Check the URL, title, keyboard focus, scroll, one history entry per visit and full navigation when assets change.

**Stop** Keep speculative fetching off. Require the real browser checks before enabling interception.

## H07 Edit in place and preserve rejected input

**Verified on Linux in the dedicated WebKitGTK host** · The [frame editor](../framework/client/FORMS.md) shares the H06 visit policy. Sixteen native tests and [two browser journeys](../tools/webkit/README.md#exercise-frame-editing-and-recovery) check the local editor against ordinary form submissions and exercise recovery after a lost response, a removed editor and a denial. New records still use ordinary submission.

**Requires** H04 H06

**Files** `framework/client/{forms,forms_tests}.blood`, `framework/journal/app/pages/posts.blood`, `framework/test/browser/frame_form_tests.blood`.

1. Turn the local editor's Edit link into an opt-in frame navigation. Use the clicked link's declared target. Accept exactly one matching region in the returned document. Leave surrounding rows, draft inputs and unrelated focus intact. Support a full-page escape for following a new story.
2. Submit the existing form action with its clicked submitter, allowed fields and anti-forgery token. Preserve the distinction between save, publish and withdraw. Disable repeat submits while pending, set `aria-busy`, and restore controls on every outcome. Let unsupported encodings use native submission.
3. For 422 install the returned form, retain the escaped body, announce errors and focus the first invalid field. On 303 follow the GET and update the declared region or navigate to the final page. On access denial discard protected UI. A frame mismatch after a write may cause a fresh GET, never a repeated POST.
4. If the connection drops after submission, show that the outcome is uncertain and offer a read-back action. Check that pending completions from a removed form cannot affect its replacement.

**Verify** Run `blood test --engine native client/forms_tests.blood` and `VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/frame_form_tests.blood test/browser/frame_recovery_tests.blood`. Reproduce blank title → correction → double submit → publish. Count actual writes. Repeat with enhancement disabled and compare persisted data, validation and reader responses.

**Stop** The server decides valid input, access and redirects. No automatic retry after an ambiguous write.

## H08 Reconcile live HTML updates without leaking drafts

**Verified on Linux in the dedicated WebKitGTK host** · The [reader planner](../framework/client/RECONCILE.md) bounds each mounted region to one active read and one queued refresh. Eleven tests cover replay over 256 pairs of ordered lists, stale completions, a burst of 500 signals and immediate clearing on loss of access. The [two-reader trial](../tools/webkit/README.md#test-live-reader-updates) verifies changes against fresh GETs, retained DOM identity, recovery after a missed event, editor removal and server subscription counts.

**Requires** H07 S07 D01

**Files** `framework/client/{reconcile,reconcile_tests}.blood`, `framework/web/events.blood`, `framework/journal/app/pages/posts.blood`, `framework/test/browser/live_posts_tests.blood`.

1. Reuse S05–S07's constant after-commit invalidation, one SSE subscription per tab and bounded reconnect logic. Coalesce bursts. Fetch the current authorized HTML for each affected reader region. The event carries no row IDs, markup or permission decisions.
2. Derive typed [stream operations](https://turbo.hotwired.dev/handbook/streams) from the old and new ordered keys. Start with append, prepend, replace, remove and full refresh. Require unique keys. Use a fresh whole-region response on ambiguity. Apply the same reconciliation to successful form responses and later refreshes without duplicating a row.
3. Follow [keyed page refresh](https://turbo.hotwired.dev/handbook/page_refreshes) behavior. Keep unchanged elements, selection, scroll and dirty fields outside the reader region. Remove withdrawn content immediately on the fresh 404. A changed permission always overrides preserved UI. Reject stale responses by visit and region revision.
4. Bound the number of queued refreshes. Close subscriptions on removal and drain. Revalidate after reconnect, tab restoration and missed final events. Make local application of the same refresh twice harmless.

**Verify** Run `blood test --engine native client/reconcile_tests.blood journal/test/reader_stream_tests.blood` and `VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/live_posts_tests.blood`. Use separate list and detail tabs plus an editor. Publish, edit, withdraw, drop the last event and reconnect. Compare both pages to fresh GETs. Check no private bytes on the stream, no duplicate row, no stale title and no leaked subscriber.

**Stop** A fixed signal plus an authorized read is the public transport. Never broadcast editor fragments or let incoming text select arbitrary DOM targets.

## H09 Attach typed Blood behaviors to existing markup

**Verified on Linux in the dedicated WebKitGTK host** · Journal's [typed binding](../framework/journal/app/interactions/title_feedback.blood) pairs a local field with a localized output. The [shared lifecycle](../framework/client/BEHAVIORS.md) checks keys, kinds, actions and ownership. [Two forms in WebKit](../tools/webkit/README.md#exercise-two-local-title-behaviors) kept independent timers, read the Wasm rule and released every replaced listener.

**Requires** H05 H04

**Files** `framework/client/{behavior,behavior_tests}.blood`, `framework/journal/app/interactions/title_feedback.blood`, `framework/journal/app/pages/posts.blood`, `framework/test/browser/behavior_tests.blood`.

1. Model a small [Stimulus-style lifecycle](https://stimulus.hotwired.dev/reference/lifecycle-callbacks). Declare each behavior's name, local targets, typed values, permitted events and actions once in Blood. Derive binding metadata or use explicit checked tables. Reject missing targets, duplicate keys and incompatible action signatures with the editable view location.
2. Attach `data-vamp-behavior="title_feedback"` to the existing form. Bind its title input and a nearby live output through typed view helpers. Use the H01 rule in Wasm for a timely hint. Keep the real input, label and daisyUI classes in the view. Never block the server submission on a hint.
3. Connect once per mounted root. Track listeners and pending work in an owned scope. Disconnect on removal, cancel or ignore stale work and release resources exactly once. After a region change bind only new roots. Test two forms with identical local target names.
4. Supply fake DOM and clock effects for fast native tests. Use the real H03 host for browser checks. Keep interactions local to their registered root with no global lookup by function name.

**Verify** Run `blood test client/behavior_tests.blood` and `VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/behavior_tests.blood`. Type accented text, spaces and valid input. Verify no network request per keystroke. Replace the form repeatedly and require one callback per input and zero callbacks after removal.

**Stop** Keep transient UI state in the browser and durable state on the server. Do not mount a second renderer over the page.

## H10 Generate a behavior and expose its wiring to agents

**Verified with Blood 0.0.30 and Wasmtime on Linux** · The [generator](https://github.com/VampiricHQ/cli/blob/main/README.md#find-and-check-an-editor-behavior) and `vamp check` share the view binding rules. [Generated app tests](../framework/test/generated_behavior_tests.blood) check repeatability, manual edits and scoped context. The [asset integration test](../framework/test/behavior_wasm_tests.blood) compares the neutral hint with the explicit H01 rule, registers a second behavior and rejects broken registrations without replacing published assets. The v1 host can invoke only `title_feedback`.

**Requires** H09 G09 L02 C07

**Files** `framework/vamp/{commands,context}.blood`, `framework/vamp/generate/{behavior,behavior_tests}.blood`, `framework/vamp/templates/components/`, `framework/vamp/docs/`.

1. Register `vamp generate behavior TitleFeedback --resource Post`. Use the shared inflector and planner. Propose app-relative `app/behaviors/title_feedback.blood`, `test/title_feedback_tests.blood` and one keyed registration. Show the exact view binding separately if a hand-edited form has no insertion point.
2. Generate a minimal typed lifecycle and isolated test. Keep domain decisions out of the template. In a disposable example bind the H01 rule explicitly. Include the behavior in the client entry only when registered. Keep unknown or colliding names out of the build.
3. Extend `vamp context Post --explain` and `vamp check` with the frame ID, behavior, owning view, rule, focused test and required browser capabilities. Reuse the declaration to emit help and diagnostics. Add `vamp docs interactivity` with an HTML fallback and recovery steps.
4. Preview twice, apply twice and try to reverse a locally modified behavior. Require deterministic plans, a no-op repeat and preservation of hand edits. Rename a target in a disposable view and require a focused check failure before serving.

**Verify** Run `blood test vamp/generate/behavior_tests.blood`. In a fresh app run `vamp generate behavior TitleFeedback --resource Post --dry-run --json`, apply without preview, then run `vamp check`, `vamp test test/title_feedback_tests.blood` and `vamp context Post --explain`. Confirm one registration and no unrelated app source in the response.

From `framework/`, run `VAMP_TEST_WASM=1 blood test --engine native vamp/behavior_bindings_tests.blood vamp/wasm_behavior_tests.blood test/generated_behavior_tests.blood test/behavior_wasm_tests.blood` with the [asset tools](https://github.com/VampiricHQ/cli/blob/main/README.md#package-the-blood-client) installed.

**Stop** Reuse existing asset, stream and scaffold commands. No second CLI, separate client project or manually synchronized behavior index.

## H11 Demonstrate the complete interaction in a generated app

**Verified with Blood 0.0.30 on Linux** · The [generated app](../framework/test/fixtures/interactive/README.md) passed the [three-mode WebKitGTK comparison](../bench/http/interactive-journal.md) and the Chromium system check. All modes made the same four POSTs and three database updates. Separate checks covered a blocked module, stale manifest, missed withdrawal and [reversed responses](../framework/test/browser/interactive_order_tests.blood). The [second editor experiment](../bench/agents/tasks/interactive-journal/AGENT_TRIAL.md) used compact context to add Page title feedback, ran the focused tests and measured 23 actions. One overlapping query needed a retry.

**Requires** H08 H10 S12 T05

**Files** `framework/test/browser/interactive_journal_tests.blood`, `bench/http/`, `bench/agents/tasks/interactive-journal/`, `framework/journal/README.md`, [benchmark plan](../BENCHMARKS.md).

1. Generate a clean journal outside the checkout. Add Post, its explicit visibility rule, `stream Post` and `behavior TitleFeedback --resource Post`. Compile client assets locally. Record the CLI plan, human edits, module imports and focused checks so another agent can repeat the change.
2. Run a matched sequence with plain HTML, enhanced navigation and full live interaction. Cover list → edit → blank title → correction → publish → back → withdraw. Verify keyboard use, assistive labels, the same daisyUI styling, two synchronized readers and identical database outcomes.
3. Block the module, serve a stale manifest, interrupt the stream and reverse two fetch completions. Validate normal navigation, exactly one intended write, correct recovery and no hidden text. Treat a missing browser capability as an incomplete enhanced run.
4. Report cold and warm page bytes, extra Wasm bytes, startup time, time to visible content, input feedback latency, requests per action and time for both readers to converge. Record server CPU separately. Have an agent add a second behavior from the compact context and report changed files, tool calls and tokens when available.

**Verify** Use the [host setup](../tools/webkit/README.md), Wasmtime, WABT, Chromium and ChromeDriver. From `framework/`, run `VAMP_TEST_WEBKIT=1 VAMP_TEST_WASM=1 VAMP_TEST_SYSTEM=1 xvfb-run -a dbus-run-session -- blood test --engine native --show-output test/browser/interactive_journal_tests.blood test/browser/interactive_metrics_tests.blood test/browser/visit_order_tests.blood`. The last flag enables `vamp test system` on the generated fixture. Verify four passes with zero skips. Compare the final DOM with fresh server responses. Publish only reproducible local results with browser, toolchain and asset versions.

**Stop** Keep optional enhancements opt-in until measured benefits justify their download and maintenance cost. A native-only run cannot close the browser acceptance task.
