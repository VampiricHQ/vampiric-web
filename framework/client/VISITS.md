# Page visits

[H06](../../roadmap/11-interactivity.md#h06-make-same-origin-page-visits-feel-instant)
has a [Blood state machine](visit.blood) and [deterministic tests](visit_tests.blood).
The default `NativeVisits` layer supplies no enhanced shell. Every click
keeps its ordinary browser behavior. The v1 Wasm package still exports
only title validation and its ABI version alongside the Blood runtime.
The [dedicated WebKitGTK host](../../tools/webkit/README.md#test-reader-visits)
provides `BrowserVisits` on Journal's loopback reader URLs. It stages the
same policy from this directory when compiling its native extension.

## Run the decisions

From `framework/` with Blood 0.0.30, run both commands.

```sh
blood test --engine vm client/visit_tests.blood --skip-tag visit-trace
blood test --engine native client/visit_tests.blood
```

The VM covers eligibility, default navigation, response validation and
reversed completions at the same URL. The native run includes all tests.
The `visit-trace` cases use a Blood channel to compare ordered host calls.

## Connect a host

Use one `Visits` per tab. A host may return a `VisitShell` only after its
real browser passes the required H03 operations and the page opts in.
Include the asset revision in the shell revision. Treat the shell's main
key as application-owned. Keep visits internal to the package until a
browser implementation and a versioned binding pass integration tests.

1. Supply the browser's serialized document and link origins independently.
   Preserve the original root-relative path, query and any fragment. Mark
   non-primary and modified clicks, downloads, explicit opt-outs and the
   effective target. Keep links with credentials or nonstandard navigation
   semantics native. Call `visit_link_click` and prevent the click's default
   action only for `Fetch(id)`. Encoded or ambiguous paths stay native.
2. Schedule a fresh same-origin GET for each admitted visit. Do not include
   cross-origin redirects or use cached snapshots. `cancel` may stop the
   transport if supported. Always release superseded responses. A late
   callback has no effect even when transport cancellation is unavailable.
3. Parse into a detached document. Stage exactly one matching main for the
   request ID. Supply `Inert(key)` only after verifying the subtree is safe
   to install, including descendants and attributes. A missing proof must
   fall back to full navigation. Never execute scripts or event handlers
   from a response. Pass metadata to `finish_visit` and use `None` for failure.
4. `install` must consume the matching staged main and update history as
   one operation. Push one local URL for `Advance`. Keep the current entry
   for `Restore`. Return false before making a partial change. Discard any
   unconsumed staged content when the callback returns. After success set
   the title, focus the new main without scrolling, then apply the scroll
   position. Use text content for the title.
5. Call `hide_page` before a document can be retained on departure. On
   a history traversal or persisted return call `restore_visit` with the
   current URL and saved coordinates. Hide the old main while revalidating.
   If revalidation fails, reload the current entry. Never keep editor HTML,
   submitted fields or credentials in a history snapshot.

See [the reader callbacks](../../tools/webkit/extension/reader.blood),
[the DOM checks](../../tools/webkit/extension/reader_dom.blood) and
[the request adapter](../../tools/webkit/extension/reader_fetch.blood).
The active request and scroll coordinates live on isolated wrappers and
history entries. The host stores no documents and never prefetches a story.
