# Live reader updates

[H08](../../roadmap/11-interactivity.md#h08-reconcile-live-html-updates-without-leaking-drafts)
has a [private Blood planner](reconcile.blood) and [unit tests](reconcile_tests.blood).
Run both commands from `framework/` with Blood 0.0.30.

```sh
blood test --engine vm client/reconcile_tests.blood
blood test --engine native client/reconcile_tests.blood
```

The tests replay changes over all 256 pairs of ordered lists with up to three
distinct keys. They also exercise replacements, withdrawals, access changes,
repeated responses, stale requests and a burst of 500 invalidations. The
current Wasm ABI still exposes title validation only. These decisions do not
open a stream, parse HTML or change a browser document.

## Wire a browser host

1. Use one subscription per tab. Reuse the fixed `refresh` event from
   [Events](../web/events.blood) for all mounted public readers. The event
   contains no keys, URLs, markup or permission information. Follow
   [S07](../web/stream_client.blood) for transport timing. Retry after 500 ms,
   doubling up to 8 s. Reset on open and poll every 30 s even if connected.
   Keep the server package outside the portable client.
2. Create one `RegionReads` for each reader, with the installed
   [visit](VISITS.md) sequence, a fresh mount number and a declared target.
   Use `Posts` for the list and `Post(id)` for a positive detail ID. Retain the
   original public URL including the pagination query. A replacement gets a
   new mount even at the same URL. The first `begin_region` starts a read.
3. Call `signal_region` on a change, reconnect, poll, history restoration
   or permission change. Honor `Clear` synchronously. Call `begin_region`
   after each signal and completion. Issue one authorized GET only when
   it returns a ticket. A busy reader holds at most one pending refresh.
   A change supersedes the active data. A due poll alone allows slow reads
   to finish so the reader can make progress.
4. Validate the final URL, origin, media type and asset revision before
   using a 200 response. Parse inert HTML in a detached document. Stage
   exactly one matching `posts` or `post_<id>` frame for the ticket. Never
   stage `post_editor`, scripts or event handlers. Take keys only from
   canonical positive `post_<id>` row IDs under the list, or the detail
   frame itself. Reject missing keys. The planner checks uniqueness and
   Journal's page limit of 100.
5. Build a `ReaderImage` for the current mount and the staged response.
   Assign local revision tokens by comparing the actual inert contents of
   each keyed row. Reuse a token only for identical contents. Change the
   permission token whenever access changes or cannot be proven equal.
   Change `chrome` on incompatible structure, such as a list becoming an
   empty state. Include changes to non-row markup in the comparison so
   counts, locale and pagination cannot become stale.
6. Call `finish_region` with the original ticket, mounted image, HTTP
   status and eligible candidate. Use status zero for transport failure
   and no candidate for rejected HTML. Apply its decision synchronously
   while the same mount and contents are current. Release unused staged
   nodes on every path.

| Result | Host action |
| --- | --- |
| `Discard` | Ignore a stale or failed response. Service any queued read. |
| `Keep` | Leave the already current reader untouched. |
| `Clear` | Remove content immediately on restoration, permission change, 401, 403, 404 or 410. Retain the empty mount until revalidated. |
| `Reload` | Hide stale content and use ordinary browser navigation to the original public URL. Never install a malformed candidate. |
| `Refresh` | Install the verified complete reader. This handles permission changes, ambiguous old keys, moves and interior insertions. |
| `Patch` | Preflight the whole edit list against the live mount. Remove and replace by key, prepend from the inside out, then append in order. Resolve inserted and replaced nodes only from the staged reader. |

Apply a patch as a unit. If its preconditions changed, discard it and
revalidate. Keep unchanged nodes in place. Preserve selection, scroll,
focus and dirty fields outside the reader. On removal, visit replacement
or drain, call `stop_region`. Only its first successful result owns
cancellation and listener release. Close the stream and timers when the
last reader leaves. A late callback after removal cannot remount a reader.

## Form completion

Only an authorized public follow-up GET can provide rows. Reserve a
`FollowForm` ticket before such a GET. Require the matching H07 edit root,
serial, follow or read-back phase and an installed result before applying
the public candidate. If the reader was busy, use the queued GET. If the
form supplied only an editor frame, signal a change and read the public
URL separately. Never interpret the POST body, a 422 or an uncertain
write as reader HTML. Never replay a POST. Subsequent invalidations of
the same saved rows yield `Keep`.

The [WebKitGTK adapter](../../tools/webkit/extension/live.blood) implements
this policy in Blood on Linux for Journal's marked reader pages. The
[browser exercise](../../tools/webkit/README.md#test-live-reader-updates)
compares two live readers to fresh authorized GETs, checks focus and
unsaved edits, and verifies subscriber counts after closing. Ordinary
browsers can still use the server-rendered Refresh link.
