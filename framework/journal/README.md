# Night Journal

To build Journal from a new scaffold, follow the [generated app exercise](../test/fixtures/interactive/README.md).
It covers the explicit publication rule, server validation, optional
title feedback and live readers. See [measured browser runs](../../bench/http/interactive-journal.md)
for the three modes and their requirements.

The journal keeps its own schema in [database/changes/](database/changes/) and registers each version in [database/migrations.blood](database/migrations.blood). Leave applied migrations intact. Add the next version to change the schema.

The archive has its own [changes](database/archive_changes/) and [registry](database/archive_migrations.blood). Run `vamp db seed` on the primary database to load the [starting draft](database/starting_data.blood).

Run the checks from `framework/`.

```sh
blood check
blood lint
blood test journal/test/migrations_tests.blood
blood test
```

Model tests use a fixed UTC clock and a fresh in-memory SQLite database. The migration suite applies the registry twice, checks that new posts default to private and rejects an invalid publication flag. The upgrade test uses an isolated database file.

## Reader and editor operations

[Post](app/data/post.blood) holds the row. A `Draft` accepts only title and body. Saving with `save_draft(.None, draft)` creates a private post. Saving with `save_draft(.Some(id), draft)` returns an existing post to drafts. A blank title raises `DraftError.BlankTitle` before a write. Use `publish_post(id)` or `withdraw_post(id)` for explicit visibility changes.

Use `visible_posts(.None)` for the reader list and `visible_posts(.Some(id))` for one reader lookup. Both exclude drafts. A hidden post and an unknown ID produce the same empty result. Only the editor uses `post_for_editor(id)`. It and the single-record writes report `sql.Error.NotFound` for an unknown ID.

The [shared title rule](../journal_rules/title.blood) checks for a blank title without changing the submitted text. The model enforces it before a write, even when no browser enhancement runs. From `framework/`, run `blood test journal_rules/` for the pure examples and `blood test --engine native journal/test/post_model_tests.blood journal/test/posts_tests.blood` for the model and HTTP behavior.

## Reader requests

[Routes](config/routes.blood) dispatch `GET /posts` and `GET /posts/{id}` to the [posts controller](app/actions/posts.blood). It applies the same reader scope to both pages. The [views](app/pages/posts.blood) render escaped HTML and link to the local stylesheet at `/assets/vamp.css`.

Run `blood test journal/test/posts_tests.blood` from `framework/`. These tests use Blood's in-process HTTP dispatcher. They check the actual reader pages and headers without opening a socket.

## Local editor

The reader app defaults to no editor routes. For local development a listener bound to `127.0.0.1` can opt into the editor through [local_config](config/app.blood). Each run gets a fresh form token. Only that host and port may open the editor. Writes require the same origin and a form token. This local experiment has no user accounts. Use fictional data.

Open `/editor/posts/new` to write a draft. A blank title leaves the submitted body on the form. A successful save redirects to `/editor/posts/{id}/edit`. Publish or withdraw the saved version from that page. Saving an edit makes the post private again.

## HTML regions

Direct visits return complete documents. A matching `Vamp-Frame` header asks
for the region alone, using the same handler and renderer. List, detail and
editor regions use `posts`, `post_ID` and `post_editor`. Unknown targets
keep the full page. Responses vary by the header and local editor responses
disable caching. The server checks host, origin and form token independently.
The editor form remains usable with browser scripting disabled.

Run `blood test web/frame_tests.blood journal/test/posts_tests.blood` to verify
full and targeted responses and escaped validation failures.

On a local editable Post, `#post_editor` starts as an empty sibling of
the reader section. The Edit link targets it and declares the same GET
as `data-vamp-read`. Only the authorized editor response contains fields
and a token. Existing forms mark save, publish or withdraw explicitly,
keeping their ordinary POST action. Creation uses the full document.

## Reader navigation

The Posts list and detail Back link opt into [H06 visits](../../tools/webkit/README.md#test-reader-visits)
with `data-vamp-visit`. Keep one focusable `main#content` and the existing
frame IDs. Change the shell revision in both view and host when the layout
changes. The dedicated host requests the current document again on Back
and Forward. Ordinary browsers follow each link directly.

## Worker dispatch

The journal server defaults to one HTTP worker, four requests in flight, a five-second drain and realtime off. The preloaded stylesheet stays on the reactor. All controller routes go to the workers, with a retryable 503 if the lane is unavailable. The [worker adapter](config/worker.blood) calls the same actions as the inline tests.

The startup JSON reports the assigned port, `workers`, `max_in_flight`, `drain_ms` and `realtime`. Use 1–256 slots to stay within the listener's connection cap. Worker count cannot exceed either the slot count or the scheduler's available workers. Choose a drain time from 1 to 60000 milliseconds. Invalid controls fail before binding.

The [store](config/store.blood) keeps transactions and fragment cache operations on one task with a two-slot queue. A cache lookup can update expiry. Each request gets a private reply channel and renders after its query returns. One worker, in-memory SQLite and PostgreSQL use the same task for model reads.

For file-backed SQLite with multiple HTTP workers, the [worker adapter](config/worker.blood) starts up to four read tasks. The count is bounded by the number of HTTP workers and the remaining scheduler capacity. The read queue has one slot per read task. The SQLite layer opens the corresponding read-only WAL connections before serving requests. On systems without WAL readers the adapter serializes access on the writer. Each read task checks the schema before startup and uses `sql.ReadOnly` for post and page projections, including the editor lookup. An independent read can see the last committed version during an uncommitted write. Post-commit events and transaction-local reads stay with the writer.

The database busy timeout is 500 ms. A full queue or a busy database returns 503 with `Retry-After`. Workers stop waiting for a reply after three seconds. Expired reads skip SQL. On shutdown the server drains HTTP work, closes both queues and joins the database tasks. A timeout or disconnect cannot undo a committed write. Check the stored result before retrying a change.

From `framework/`, run `blood test --engine native journal/test/http_worker_tests.blood journal/test/readers_tests.blood` to compare inline and two-worker responses and check contention, rollback, timeouts and traces. Run `blood test --engine native test/journal_smoke_tests.blood` for a restart with the default server. The [HTTP probe](../../bench/http/README.md) includes a held-writer measurement with one and two HTTP workers.

## Public refresh notifications

The [store](config/store.blood) compares the affected post through `visible_posts` before and after the write, inside the same transaction. A public change sends a single `refresh` hint after commit. Raw model helpers never publish during a transaction. A draft-only edit, a rejected write or a rollback sends nothing.

SQLite delivery is local and best effort. A failed notification increments the miss count and leaves a successful write intact. A crash between commit and notification can lose the hint. Readers can recover by fetching the public URL again. Run `blood test --engine native journal/test/events_tests.blood` from `framework/` to check the commit boundary.

## PostgreSQL refresh between processes

Migrate the loopback PostgreSQL database first. Migration 3 creates a revision row for each public topic. A writer locks the topic before comparing reader-visible rows and only increments its revision inside the transaction when that view changes. Rollback discards the increment. This also works for an editor running with realtime off.

With `--realtime sse`, each PostgreSQL server reserves one connection from its separate `polling` budget for the [posts poller](config/polling.blood). The server must read the initial revision before announcing readiness. The optional `poll_ms` in the local `.pg.json` file defaults to 250 and accepts 50 through 5000. Set `polling` to at least 1 for a streaming server and allow for each process's connection budget on the database. The posts poller is the sole publisher on its local hub. A jump in revisions sends one hint to fetch the current reader view. Page revisions are tracked without opening a Page stream.

On a failed read the poller keeps its cursor and doubles the delay up to five seconds. JSON records on stderr report `tracking` or `retrying`, the next delay, cumulative failures, elapsed milliseconds since a successful read during an outage and skipped intermediate revisions. A poller outage can delay updates even while ordinary requests succeed. Reconnect and fetch current state after a restart. The revision count cannot replay missed messages.

With the isolated PostgreSQL fixture tools on PATH, run `VAMP_TEST_PG=1 blood test --engine native journal/test/events_pg_tests.blood` from `framework/`. The suite starts two servers and checks drafts, rollback, a poller interruption, rapid edits and restart.

## Public post stream

Only an SSE-enabled listener marks authorized list and detail sections
with `data-vamp-stream="/posts/events"`. The same opt-in applies to a
targeted frame response. The fragment cache and HTTP validators distinguish
this variant from a reader served by an ordinary listener. The local
editor is a sibling and has no subscription marker.

`GET /posts/events` opens a loopback Server-Sent Events (SSE) connection with `--realtime sse`. Without it the path returns 404 and the app starts with no event hub. The fixed `posts_changed` event has only the data `refresh`. Refetch the ordinary posts list or detail URL after connecting or receiving a hint. A missing detail clears its old content. There is no replay log.

The journal uses one in-memory topic, up to 64 clients, eight pending frames per connection, a 16 KiB write queue, a 15-second heartbeat and a five-second write timeout. The stream runs on the reactor and uses no database connection. Extra clients receive a 503 with `Retry-After`. A failed topic subscription ends with 204. The server counts refused subscriptions, missed notifications and connections closed for slow delivery.

From `framework/`, run `blood test --engine native journal/test/sse_tests.blood` to verify two clients, a third refusal, private draft silence, exact event bytes, delayed reads and cleanup.

## Recovering a missed update

The [native Blood reader](config/post_reader.blood) connects to the public stream and fetches only `/posts` or a numeric post URL. It refreshes on the first connection, after reconnecting and on a `posts_changed` hint. The [refresh state](../web/stream_client.blood) coalesces bursts, ignores stale responses and revalidates every 30 seconds as the stream receives heartbeats. Connection retry delays grow from 500 ms to 8 seconds. Run `blood test --engine native journal/test/posts_live_tests.blood` for two real readers, including a missed withdrawal.

In a browser, use the **Refresh** link on a list or detail page. The [dedicated WebKitGTK host](../../tools/webkit/README.md#observed-browser-operations) received an event and fetched new HTML. Automatic refresh remains disabled pending the two-reader browser test. The [browser suite](../test/browser/README.md) verifies ordinary links with scripts disabled.

## Ordered queries and transaction boundaries

`page_visible_posts(.None, vamp_web.reader_window("-title", "title", 20)?)`
orders a reader page by descending title and breaks ties by ID. Counts and
detail lookups share the same publication or archive rule. Direct page sizes
outside 1 through 100 fail before a query runs.

[Store transactions](config/transactions.blood) collect changes in the
transaction that owns the write. Savepoints merge only completed changes.
Notify observers once after the outer commit. Map a uniqueness failure with
`unique_write` only when the write can hit exactly one known unique constraint.
Journal permits duplicate titles. The conflict test creates a temporary index.

Run `blood test journal/test/query_tests.blood journal/test/transaction_tests.blood journal/test/events_tests.blood`
from the framework workspace to cover ordering, concurrent writes, failed
savepoints, commit failure and post-commit delivery.

## Request logs and health

The executable writes a single readiness line to stdout. For ordinary requests, it writes one JSON record to stderr when the response headers are ready. Match the decimal `X-Request-ID` header to `request_id`. The server takes route patterns and failure locations from the registered catalog. A valid incoming W3C `traceparent` supplies `trace_id` and `parent_id`. Otherwise the server generates a local trace identifier. Raw paths, query strings, cookies, bodies, environment values and SQL stay out of the record.

`elapsed_ns` measures dispatch to final response headers. Worker wait starts after the body is buffered. Database wait and execution are totals for the request. A 5xx record includes the handler and its source path. A scoped writer drains a 64-record queue. A full queue drops new records and increments the local drop counter. The in-process `vamp_web.Instrumentation.snapshot()` reports counts by route and status class, 503 responses, running workers and open streams.

When Journal runs with `--realtime sse`, each logged route includes
`open_streams`. This counts accepted event streams still open when Journal
sends the response headers, including the stream just accepted. A later
request reports zero once all readers disconnect. The field is absent
when realtime is off.

- `GET /up` returns 200 as long as the reactor can answer.
- `GET /ready` requires the reactor's ready state and a recent successful storage check. It returns 503 on failure. The SQLite owner checks migrations and the presence of both tables about every 250 ms. The last success expires after one second. Neither probe waits for a worker or produces a request log.

From `framework/`, run `blood test web/instrumentation_tests.blood` and `blood test --engine native test/journal_smoke_tests.blood`. The smoke test renames a table in its own disposable database, checks a single correlated failure and restores the table to verify recovery. No metrics endpoint or external log service is required.

## Local assets and complete navigation

List browser-ready names in [the declaration](app/assets/manifest.json).
Run [vamp assets build](https://github.com/VampiricHQ/cli/blob/main/README.md#publish-a-local-asset-bundle)
from the journal directory, then restart the server. It checks the manifest
and file digests and loads at most 16 MiB at startup. Individual files may
be up to 4 MiB. Only an exact fingerprint returns immutable bytes. A missing
published manifest retains the ordinary local stylesheet. In development,
`vamp dev` reloads current source assets and returns them with `no-store`.

In a view use `vamp_web.AssetUrls.url("art/cover.png")` to look up a declared
file and validate the result with `html.Url.parse_local`. An unknown name
has no URL. Asset paths never come from a request parameter.

[Navigation decisions](../web/navigation.blood) describe a matching frame,
a correctable 422 and full navigation for redirects or incompatible results.
Automatic partial updates remain disabled. Native forms, links, browser
history and accessible error anchors work without scripts.

To exercise optional packaging, run
[`vamp assets build --wasm`](https://github.com/VampiricHQ/cli/blob/main/README.md#package-the-blood-client)
from this directory. Journal's workspace already contains the client and
shared rule. Only Post forms declare `data-vamp-behavior="title_feedback"`
and a fingerprinted `data-vamp-client` URL, including on a rejected edit.
The nearby live output carries the localized blank-title message. The
[dedicated WebKitGTK host](../../tools/webkit/README.md#test-the-packaged-client)
can display it as you type. The server always validates the submission.
These attributes never initiate a download in an ordinary browser.
Run `vamp assets build` to return to the ordinary bundle.

Run `blood test --engine native journal/test/navigation_tests.blood`
from the workspace for lookup, caching, validation and fallback behavior.

## HTML and JSON from one Posts controller

The journal mounts two read-only JSON endpoints beside the HTML reader.
Use `GET /api/v1/posts?limit=20&offset=0` or `GET /api/v1/posts/42`.
Both formats use the same publication scope and read queue.
The list is ordered by ID. A hidden or withdrawn post returns the same
`404 {"error":"not_found"}` as an unknown ID.

The [Posts controller](app/actions/posts.blood) declares the output
for each reader route in `posts_routes()`. Its JSON routes form the API.
The same app serves both formats. The route output selects the response
and body limit, and only JSON routes enter the exported schema.
Only `id`, `title` and `body` go over the wire. A Blood caller can provide
`http.Call.Loopback` in a test or `http.Call.FromClient` with a configured
`http.ClientFetch` for a live listener, then call the same client.

```blood
let client = PostsApi.Http.Client { base: "http://127.0.0.1:3000" }
let page = client.list(.Some(10), .None)?
let item = client.detail(42)?
```

From the framework workspace, `blood run journal.main -- api schema` prints
the declared JSON contract without opening the database. Compare intentional
public changes with [the v1 fixture](test/sample_data/posts_api_v1.json).
Run `blood test --engine native journal/test/posts_api_tests.blood` for
publication, pagination, rejection, contract and real-listener coverage.

## Localized posts

The post list, detail and local editor use English or French. A request
can select `Vamp-Locale: fr` directly or negotiate with
`Accept-Language: fr-CA, en;q=0.5`. The explicit header wins. A malformed
explicit selection receives 400. Requests without a supported preference
use English. The application chooses the provider separately for each
request, including requests running on workers.

Check the `Content-Language` and `Vary` headers on an HTML page or a frame.
The editor shows the date in UTC and reports validation errors in the same
language as the controls. The action paths and submitted field names stay
stable. Page content, author-written titles and JSON records are unchanged.

Edit [the declared keys](config/locales/catalog.blood),
[English](config/locales/en.blood) and [French](config/locales/fr.blood)
together. Run `vamp locales check` in the journal directory. From the framework
workspace run `blood test --engine native journal/test/locale_tests.blood`
to exercise simultaneous requests and a rejected edit with escaped input.
