# Generated Journal exercise

The [Blood fixture](../../browser/interactive_app_tests.blood) creates a new
app outside the checkout. Start in an empty directory with the local
`vamp` binary and set `WEB` to the absolute path to `framework/web`.

```sh
vamp new journal --local "$WEB" --json
cd journal
vamp generate scaffold Post title:str body:str published:bool=false --json
vamp generate stream Post --json
vamp generate behavior TitleFeedback --resource Post --json
```

The fixture previews each generator with `--dry-run` and compares its
JSON plan with the applied result. Keep these application decisions
separate from the generators.

1. [Bind the portable title rule](../../behavior_wasm_tests.blood) by
   adding the capability-free `journal_rules` package to the workspace
   and app dependencies. Use `journal_rules.check_title` for both the
   model validation and the registered hint.
2. Allow only `published = 1` in the generated reader scope. Keep
   `published` outside `PostInput`. Save an edit as a draft by setting
   `published = 0` in the generated update. An invalid submission leaves
   the current publication intact. A successful correction disappears
   from both readers until explicitly published again. Add the two [local editor
   routes](../scaffold/endpoints.blood.in). [Validate the token-only
   requests](transition.blood.in) under the existing host and origin
   guard. [Change visibility](publication.blood.in) in a transaction
   and dispatch a refresh only after a committed change.
3. In the [reader](reader.blood.in), opt the existing rows and back
   link into visits. Render one keyed section and keep the local
   editor outside it. Pass the listener's SSE setting into the view.
   Preserve the generated stream registration and ordinary Refresh link.
4. In the [editor](editor.blood.in), keep the generated form, hidden
   token and behavior. Choose server-validated line and area controls.
   Return the requested frame for correction or a complete page for
   ordinary navigation. Save, publish and withdraw redirect back to the
   same editor.
5. Wrap the generated worker listener with [request recording](recording.blood.in).
   The test uses a GET to `/up` as a checkpoint for method, route,
   status and elapsed time. The log contains route patterns, without
   submitted titles, body text or tokens.

```sh
vamp assets build --wasm --json
vamp check --json
vamp test test/interactive_posts_tests.blood
vamp test system --json
```

The [module check](../../behavior_wasm_tests.blood) verifies the asset
fingerprint, zero imports and seven exports with `wasm-objdump`.
Wasmtime must return `1` for the empty title. The browser exercise
uses a separate database for each mode and the same generated executable.
Only the live trial enables `--realtime sse`. The WebKit probe requires
its native adapter. The Chromium system check exercises ordinary HTML.

## Reordered visits

The [replay](../../browser/interactive_order_tests.blood) creates and
publishes two stories over HTTP. It retrieves the list, both details and
the fingerprinted stylesheet from the generated app and checks that the
pages omit the editor token. The test then stops the server and serves
those same bodies through the [two-worker fixture](../../browser/visit_order_tests.blood).
It holds the first reply until the second story is visible. Releasing
the older reply must preserve the second title, URL and focus. A single
Back returns to the list. Forward must request only the winning story.

## Asset failures

The [WebKit fallback test](../../browser/interactive_fallback_tests.blood)
passed both cases on December 27, 2026. A temporary build returned 403
for the client on both the new and edit pages, leaving feedback unavailable.
The original executable received a stale manifest pointing to an absent
fingerprint while the current Wasm remained on disk. It omitted the binding
and requested only CSS. Each case made one create POST, followed the 303
redirect, and saved one unpublished draft. The Back link returned to the
empty list and the detail URL returned 404.
