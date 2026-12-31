# Offline replica experiment

This is an isolated native SQLite proof using the [private publication's
public row types](../connected/shared/projection.blood). No application
database is copied to a client. Browser readers stay in memory.

## Run

From `framework/` with Blood 0.0.24, use a session-enabled `sqlite3` on PATH.

```sh
VAMP_SQLITE_SESSION=1 BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --show-output probes/replica/replica_tests.blood
```

Without `VAMP_SQLITE_SESSION`, both two-replica tests still run. The additional
comparison uses SQLite's `.session` commands against disposable data. It
checks the actual binary changesets for the private fields and both tenants.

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
proposal fails. The history retains three revisions, then falls back to a
full authorized snapshot. Withdrawals send removed IDs.

[Each replica](local.blood) uses a separate SQLite file with a single
active account and tenant. Selecting an account clears previous rows, the
cursor and the pending proposal in one transaction. Downloads must match
that active identity and schema version. The server rechecks membership on
every read and write. A disconnected replica cannot learn about revocation
until it reconnects. Use only public projections.

The outbox holds one edit. On a title conflict the caller renders both
titles. For a queued withdrawal it shows the current title and offers
to keep the story published or withdraw the displayed revision. Keeping
the saved version discards the proposal. Retrying requires an explicit
choice, a refreshed base revision and a new operation ID. No user action
is automatically replayed.

The [native tests](replica_tests.blood) interrupt a transaction after writing
rows and before updating the cursor, reject a new schema and exceed an
application byte budget. They verify that all three failures preserve the
previous rows, cursor and pending edit. The quota test is an application
limit. It does not exhaust a user's disk.

The withdrawal test closes the laptop database with a queued deletion.
Another writer changes the story before the laptop reconnects. The
test first keeps the revised story, then exercises a second conflict
and confirms a withdrawal. Sending that confirmation twice advances
the server cursor once. Both snapshot and replay messages pass through
the JSON encoder and decoder. With one delta missing from a three-change
batch, the phone rolls back its first write and retains its outbox.
A fourth change expires the phone's original cursor. Its next incremental
request receives a full snapshot. The laptop replays two deltas, including
the removal, and both clients agree with fresh server reads at cursor 4.

## Two Linux runs

| Two public titles | Bytes | Included private data |
| --- | ---: | --- |
| SQLite session attached to the source table | 257 | Draft, internal notes and another tenant |
| SQLite session on a projected table | 66 | None |
| Application snapshot envelope | 174 | None |

The projected changeset required a separate filtered table. A client
changeset is never applied to the authority. The application protocol
includes scope, schema version, cursor and JSON metadata.

| Operation | Transferred bytes | Run 1 | Run 2 |
| --- | ---: | ---: | ---: |
| Initialize a file and queue an edit | 174 | 8.36 ms | 6.81 ms |
| Catch up two revisions | 228 | 4.13 ms | 4.20 ms |
| Full replacement at the same cursor | 146 | 6.47 ms | 2.81 ms |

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
