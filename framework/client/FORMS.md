# Frame editing

[H07](../../roadmap/11-interactivity.md#h07-edit-in-place-and-preserve-rejected-input)
has a [Blood state machine](forms.blood) and [decision tests](forms_tests.blood).
It builds on [page visits](VISITS.md). The default `NativeForms` layer
offers no mounted editor. Links and forms keep their ordinary behavior.
The [WebKitGTK adapter](../../tools/webkit/extension/editor.blood) binds
existing local Posts in the dedicated host. It adds no Wasm entry point.
The browser constructs `FormData` with the actual submitter before the
controls become busy. The adapter sends those fields once through
`URLSearchParams` with an explicit form type. The request ticket keeps
only mount and route metadata. Overrides and unsupported forms use the
ordinary browser path.

Run from `framework/` with Blood 0.0.24.

```sh
blood test --engine vm client/forms_tests.blood --skip-tag form-trace
blood test --engine native client/forms_tests.blood
```

The native run includes the `form-trace` tests. A Blood channel records
ordered host calls and checks the number and destination of each POST.
These are simulated transports. They do not count database writes.

## Wire one editor

1. Offer a `FormHost` only after the real browser passes the necessary H03
   operations. Assign a unique ID to each connected frame root. Keep one
   `FrameEditor` on it and serialize events. Scope every host call to the
   matching root. Read `EditorRoot` from the live mount. Supply a declared
   GET for read-back and the current form actions. Do not infer routes by
   slicing URLs. Set `existing_record` only for a bound record. Its
   declared read-back URL must stay identical through the entire write.
   On creation an uncertain write may require checking a
   server list before editing again.
2. Pass the Edit link and its declared `data-vamp-target` to `edit_link`.
   Require a mount for that target. Keep ordinary links, including links to
   another story, native. Use the browser's serialized origin alongside the
   original root-relative path. Frame requests exclude query strings and
   fragments. Send `Vamp-Frame` with the literal target on each request.
3. On submission, resolve the clicked submitter's overrides and capture
   successful controls **before** disabling them. Call `submit_edit`.
   Only `Native` permits the browser's default action. A save carries
   `token`, `title` and `body` once each. Publish and withdraw carry only
   `token` and must match the transition offered by this editor. Preserve
   the values and order. Encode once as `application/x-www-form-urlencoded`.
   The server decides validity, access and redirects.
4. Set `aria-busy` and disable submit controls for `busy(id, true)`.
   Restore previous states on `busy(id, false)`. Restrict the transport to
   same-origin requests with manual redirects, no retries and no cache.
   Return `NotSent` only with proof that dispatch never happened. Treat an
   unknown dispatch as `Uncertain`. Never write tokens, drafts or response
   bodies to logs, history or shared state.
5. Complete each ticket through `finish_edit`. Use `None` on transport
   failure. Parse HTML off-document and stage at most one matching inert
   frame per ticket. Verify all descendants and attributes before offering
   `Inert`. Supply the host's current asset revision, response URL, media
   type, status and first invalid field name when applicable. Release any
   unused staging after completion, including stale replies.
6. Replace only the scoped contents in `install`, preserving unrelated
   rows, inputs and focus. Return false before changing anything on failure.
   Call `detach_editor` before removing the root. Cancel outstanding reads
   and discard detached completions even when cancellation is unavailable.

## Check the outcomes

| Response | Effect |
| --- | --- |
| GET 200 with matching frame | Install once. Leave page history alone. |
| GET failure or mismatched frame | Navigate with a full GET to the requested local path. |
| POST 422 | Install the returned form with escaped input, announce the summary and focus the first invalid title or body. On failure retain the draft and explain how to correct it. |
| POST 303 | Keep submit controls busy through a fresh GET of the checked Location. A frame mismatch navigates to that GET. |
| Manual Fetch redirect | WebKit exposes `opaqueredirect` with status zero and no Location. For an existing record only, follow the same mount's declared read-back with GET. Never infer a successful write from that response alone. |
| Other status zero | Mark the outcome uncertain and wait for a manual read-back. |
| 401, 403 or 404 | Clear the protected frame and block further writes on this mount. |
| Ambiguous POST, invalid redirect or lost reply | Announce that the result is unknown. Offer an explicit `read_back` GET. Never replay the POST. |

Run the [WebKit comparison and recovery checks](../../tools/webkit/README.md#exercise-frame-editing-and-recovery)
to count persisted writes, compare ordinary and in-place forms and exercise
withdrawal, a lost reply and a replacement mount.
