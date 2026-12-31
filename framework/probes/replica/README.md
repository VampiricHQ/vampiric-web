# Offline replica experiment

This is an isolated native SQLite proof using the [private publication's
public row types](../connected/shared/projection.blood). No application
database is copied to a client. Browser readers stay in memory.

## Run

From `framework/` with Blood 0.0.24, use a session-enabled `sqlite3` on PATH.

```sh
VAMP_SQLITE_SESSION=1 BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --frozen --show-output probes/replica
```

Seven tests run without extra tools. The flag enables two more. One uses
SQLite's `.session` commands to check binary changesets for private fields
and both tenants. The other forces SQLite to exceed a disposable file's
page limit. Neither uses an existing database.

For Chromium use the [connected reader setup](../connected/README.md)
and set the extra flag to exercise two tabs and storage clearing.

```sh
VAMP_TEST_REPLICA=1 VAMP_BLOOD_WEB=/absolute/path/to/blood-web BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --show-output test/browser/connected_tests.blood
```

## What the client can keep

[The authority](server.blood) derives tenancy from a fixture account,
requires membership before any write or replay, and compares a proposed edit
with the current public record revision. The edit, change log and accepted
operation ID commit together. Reusing an operation ID with a different
proposal fails. A receipt survives eviction from the three-revision replay
log, so even a repeat after withdrawal returns its original cursor without
restoring the row. A client behind that log gets a full authorized snapshot.
Withdrawals send removed IDs.

[Each replica](local.blood) uses a separate SQLite file with a single
active account and tenant. Selecting an account clears previous rows, the
cursor and the pending proposal in one transaction. Downloads must match
that active identity and include a schema version and final cursor. Each
proposal records the original actor and tenant. The server derives the
current scope from the session before accepting a mutation or returning a
receipt. Moving the same account to another tenant invalidates its pending
work, even if both tenants have the same story ID and revision. A disconnected
replica cannot learn about revocation until it reconnects. Use only public
projections.

The outbox holds one edit. The [review tests](review_tests.blood) render
an HTML form and exercise its choices directly in Blood. On a title conflict
the form shows both titles. For a queued withdrawal it offers to keep the
story published or withdraw the displayed revision. A removed story offers
only a discard button. The native probe has no browser submission endpoint.

The caller retains the original review while the form is open. The form
supplies only the choice. Before either action, one write transaction checks
the active account and tenant, the entire pending edit and the saved story
against that review. Switching accounts, moving tenants, replacing a draft
or receiving a new revision invalidates the old form, even if an operation
ID is reused. The caller must show a fresh review. Retrying also requires
a new operation ID.

The [native tests](replica_tests.blood) interrupt a transaction after writing
rows and before updating the cursor, reject a new schema and exceed an
application byte budget. All three failures preserve the previous rows,
cursor and pending edit.

The withdrawal test closes the laptop database with a queued deletion.
Another writer changes the story before the laptop reconnects. The
test first keeps the revised story, then exercises a second conflict
and confirms a withdrawal. Sending that confirmation twice advances
the server cursor once. Both snapshot and replay messages pass through
the JSON encoder and decoder. The phone rejects missing middle and final
deltas, and rolls back two title changes when a withdrawal names an
unknown row. It retains its outbox throughout.
A fourth change expires the phone's original cursor. Its next incremental
request receives a full snapshot. The laptop replays two deltas, including
the removal, and both clients agree with fresh server reads at cursor 4.

## Running out of space

The [capacity tests](capacity_tests.blood) exercise two different limits.

* Blood's SQLite adapter executes the normal merge on `std.sys.SimFs`. The
  filesystem budget permits one new write-ahead log frame. Writing the
  changed row and the cursor requires two. The simulated filesystem reports
  `ENOSPC`, which Blood 0.0.24 maps from `bsqlite.Full` to `sql.Error.Internal`.
* SQLite 3.54.1 opens a disposable replica created by Blood. The shell
  compacts it to 512-byte pages and caps growth with `PRAGMA max_page_count`.
  Within one transaction it reads back the changed cursor and a 256-byte
  title. A second valid 256-byte title needs another page and fails with
  `database or disk is full` (`SQLITE_FULL`).

After either failure, the reopened replica passes `integrity_check` and
keeps its old rows, cursor and pending edit. Removing the cap and replaying
the authorized changes brings it to the same state as a fresh read. Neither
test fills the host volume or measures browser storage limits.

## Two Linux runs

| Two public titles | Bytes | Included private data |
| --- | ---: | --- |
| SQLite session attached to the source table | 257 | Draft, internal notes and another tenant |
| SQLite session on a projected table | 66 | None |
| Application snapshot envelope | 185 | None |

The projected changeset required a separate filtered table. A client
changeset is never applied to the authority. The application protocol
includes scope, schema version, final cursor and JSON metadata.

| Operation | Transferred bytes | Run 1 | Run 2 |
| --- | ---: | ---: | ---: |
| Initialize a file and queue an edit | 185 | 3.33 ms | 3.03 ms |
| Catch up two revisions | 239 | 2.91 ms | 2.01 ms |
| Full replacement at the same cursor | 157 | 1.84 ms | 1.72 ms |

The second file occupied 16,384 bytes in both runs. Byte counts use
the JSON envelope, excluding transport headers. The catch-up and
replacement measurements include opening the local file and acknowledging
its edit. Two rows on a shared host are too few to infer which is faster.

## Browser capability boundary

The [storage check](../../test/browser/replica_tests.blood) records the
origin quota and initial usage in a disposable Chromium profile. It
checks the response headers and looks for dedicated or shared workers.
The Blood test writes a fixed, harmless marker to local storage through
ChromeDriver and reads it in a second tab. It then asks Chromium to clear
the origin's IndexedDB, filesystem and local storage. Both tabs must
report the marker absent and show the same stories as fresh reads.
The marker contains no story, operation ID or account data.

Chromium and ChromeDriver 159.0.8154.112 reported a 25,227,635,097-byte
origin quota and zero initial usage. Both tabs saw the marker before
clearing and neither saw it afterwards. The same run recovered from a
missed removal in 342 ms across the two-profile reader test.

The pinned DOM host supports fetch, timers and local storage. It does not
expose dedicated worker creation or SQLite Wasm filesystem bindings. The
fixture also has no cross-origin isolation headers. No persistent VFS was
selected. The test explicitly clears browser storage to check fallback.
Automatic browser eviction, actual persistent database quota failure,
multi-tab SQLite locking and recovery from a worker crash remain unverified.
Keep persistent browser sync disabled until those capabilities are tested.

## Dedicated worker result

Run the [separate WebKit fixture](../../../tools/webkit/README.md#test-sqlite-in-a-dedicated-worker)
to exercise SQLite Wasm with isolation headers and a temporary disk profile.
It uses one public story and a cursor, independently of the native replay
tests. WebKitGTK 2.54.3 exposed a quota and a filesystem directory, but
the SQLite worker offered no persistent OPFS VFS. Its in-memory transaction
rolled back on a full database and a new worker saw an empty database.

The fixture stored a 3,072-byte export using the Cache API. The second
window and a reload read it byte for byte. Explicit removal made it
unavailable. Native SQLite verified the image, story and cursor. This
does not restore a worker database or authorize an offline read. Keep the
ordinary browser reader in memory and obtain a fresh authorized projection
after a disconnect.
