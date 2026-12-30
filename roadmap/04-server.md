# Parallel HTTP and realtime

Start S01 as soon as the workspace builds. S02–S04 test whether the journal can serve simultaneous requests and use multiple cores. S05–S07 deliver Server-Sent Events (SSE) to Blood clients and test whether browsers can refresh automatically using Blood alone. S09 and S10 are independent extensions. S11 and S12 make the two transports available through generators. Keep every experiment on loopback with fictional data.

Paths start at the repo root. Run checks from `framework/` on Blood 0.0.24. Use `blood check && blood test` for every card in addition to its focused checks. Each new test or harness named below is part of that card. Bound every wait and report the last completed step on timeout.

## S01 Prove the worker pool runs

- [x] Two native loopback tests passed, including a negative control without the worker lane. See [the probe](../framework/probes/server/README.md).

**Requires** F01

**Files** `framework/workspace.blood`, `framework/probes/server/`, `framework/package.lock`

1. Add a workspace-only program named `server_probe` with `package.blood`, `main.blood` and `main_tests.blood`. Add Blood's `http` dependency and required grants, then run `blood pkg lock`. Keep probe routes out of the library and generated apps.
2. Bind `http.BoundServer` on loopback port 0. Use `http.Exchange` for an inline ping and mark two routes with `BodyPlan.Worker`. Make inline dispatch of those routes fail the test. A missing worker lane can silently run them inline.
3. Under native [PoolTasks](https://github.com/anomalyco/blood/blob/v0.0.24/docs/guide/concurrency.md), check `WorkerPool.max_workers()`, start two workers with four in-flight slots and provide a shareable `WorkerHandler`. Follow the [worker lifecycle](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/server/worker.blood#L25-L87). Fork `pool.run()` in a scope, provide `WorkerLane.FromPool` around the reactor, close before joining and release every owned handle.
4. Block the first worker on a test gate. Wait for its entry signal. Send ping and the second worker request over separate connections, record their completions, then release the first worker even on failure.

**Verify** Run `blood test --engine native probes/server/main_tests.blood`. Both requests finish while the first is held. Removing the lane breaks the test.

**Stop** If the host cannot run two workers, report the runtime limit and rerun on a suitable host. Overlapping waits alone prove concurrency.

## S02 Own listener startup and shutdown

- [x] Verified the [listener lifecycle](../framework/server/README.md) on real sockets in a dedicated package to isolate HTTP grants from the CLI.

**Requires** S01 J04

**Files** `framework/server/server.blood`, `framework/server/server_tests.blood`, `framework/journal/main.blood`

1. Move the tested listener lifecycle into `vamp_server`. Accept a typed config with bounded connection count, body size, read and write deadlines and drain duration. Bind once, default to loopback and expose the assigned port through the [server handle](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/server/server.blood#L112-L148).
2. Start the journal through `Exchange.FromApp`. Use the same route declarations as the in-memory tests. Check route conflicts and storage readiness before advertising the port. Keep signal handling at the executable boundary.
3. On shutdown clear readiness, stop accepting connections and allow admitted requests to finish within the drain budget. Then close resources and join scoped tasks. Handle early bind and startup errors too. Scope cancellation is an immediate stop, so use the graceful path first.

**Verify** Run `blood test --engine native server/server_tests.blood`. Bind port 0, read a response, reject a second bind on the same port, drain a held request, force a timeout on another run and rebind after exit. Test by readiness signals, without startup sleeps.

**Stop** Keep the inline path for comparison. A [runtime trap](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md#http11-server) exits the process and skips cleanup. Never rely on drain for durability.

## S03 Dispatch journal requests off the reactor

- [x] Verified [worker dispatch](../framework/journal/README.md#worker-dispatch) and response parity. A held SQLite writer allowed ping, returned 503 on contention and committed on retry. File-backed SQLite with multiple workers can serve committed post and page projections on up to four read-only tasks while the writer waits. Writes and cache operations still serialize.

**Requires** S02

**Files** `framework/server/server.blood`, `framework/server/http_worker.blood`, `framework/journal/main.blood`, `framework/journal/test/http_worker_tests.blood`

1. Reuse S01's pool setup. Assign routes that do database, filesystem or CPU work to the worker lane. Keep cheap head checks and socket operations on the reactor. Pass an owned request and request-local context into the same action functions used by J03.
2. Compile a minimal handler against the [SQLite layer](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/sqlite/README.md#transactions-and-pooling). Scoped forks can share an open layer, but `sql.Db` lacks a shareable service declaration. If the worker cannot reach it, start a scoped task owning one database and send typed operations over a bounded channel with individual reply channels.
3. Keep each write transaction in one task. Set a finite busy timeout. Release database resources before sending the reply. Map queue saturation and transient contention to a retryable 503. Keep validation errors distinct. File-backed WAL readers are optional and writes still serialize.

**Verify** Run `blood test --engine native journal/test/http_worker_tests.blood`. Compare inline and worker status, headers and bodies for draft, publish and withdraw. Hold a write, race another write and a ping, then check bounded contention, committed state and zero pending requests.

**Stop** If the database path serializes reads, record it. Never bypass Blood's sharing checks or open an unbounded connection per request.

## S04 Measure parallelism and exercise overload

- [x] Verified [parallel CPU work on loopback](../framework/probes/server/README.md#local-result-on-2026-12-26). One and two workers served 43.034 and 83.934 requests per second with 144 correct responses. Database throughput is separate.

**Requires** S03

**Files** `framework/probes/server/main.blood`, `framework/probes/server/main_tests.blood`, `framework/probes/server/parallel_tests.blood`, `framework/web/http_worker.blood`

1. Make the probe use S03's server. Add a fixed CPU workload with a checked result and periodic cancellation checks. Expose test-only counters for active, admitted, rejected and finished jobs. Keep cancellation separate from a normal response.
2. Hold every admission slot, confirm an additional worker request receives 503 promptly and verify ping still succeeds. Release the gate and check that admission recovers. Disconnect a queued client and a running client, then request shutdown. Bound work by deadlines, discard late replies and ensure a reused connection never receives one. [RequestMeta.cancelled](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/server/exchange.blood#L51-L67) is a snapshot.
3. Write a native Blood test that builds the probe once with `blood build server_probe.main -o <temporary-path>`. Start it with one and then two workers. Wait for readiness, warm both configurations and repeat identical batches over independent sockets. Use Blood's process and clock services to measure the server's CPU seconds over elapsed seconds where supported. Record throughput, p50/p95 latency, failures, host limits and worker counts. Always stop and reap child processes.
4. Follow the [benchmark plan](../BENCHMARKS.md). Check every response before reporting timings. Compare repeated runs on a host with at least two available cores. Save raw samples separately from a short summary.

**Verify** Run `blood test --engine native probes/server/main_tests.blood probes/server/parallel_tests.blood`. Require bounded admission, eventual zero in-flight work and correct results. Look for sustained process CPU usage above one core plus improved throughput over the single-worker baseline. Mark parallel CPU use unverified if the server's own CPU time is unavailable.

**Stop** Report inconclusive measurements honestly. Avoid a timing threshold in CI. Disconnects cannot guarantee cancellation of an in-flight SQL statement or undo a commit.

## S05 Signal committed public changes

- [x] Verified [commit timing and dropped notifications](../framework/journal/test/events_tests.blood) with both direct and queued writes. Delivery is best effort.

**Requires** S03 J04

**Files** `framework/web/events.blood`, `framework/journal/app/models/post.blood`, `framework/journal/test/events_tests.blood`

1. Define a small event service with a recording test layer and a disabled layer. Give it one public invalidation for the posts collection. Its wire payload is the constant `refresh`. Exclude record IDs, titles, draft counts and editor metadata.
2. Inside the write transaction, compare the reader-visible projection before and after the change using J01's shared visibility rule. Return a changed flag to the transaction owner. An absent projection on both sides means no event.
3. Publish once after the outermost commit succeeds and locks are released. If the in-memory notification fails, count the failure and preserve the successful write response. Readers can recover by fetching the page.

**Verify** Run `blood test journal/test/events_tests.blood`. A draft edit, failed validation, rollback and unchanged save emit nothing. Publishing, editing visible content and withdrawing each emit one invalidation. A subscriber reading immediately sees committed data.

**Stop** This is a local refresh hint. A crash between commit and publish can lose it. Keep background jobs and guaranteed delivery separate.

## S06 Stream public invalidations

- [x] Verified [real SSE connections](../framework/journal/test/sse_tests.blood), draft silence, exact public frames, heartbeat, overflow, admission and cleanup. The hub is local to one reactor.

**Requires** S05

**Files** `framework/web/sse.blood`, `framework/web/server.blood`, `framework/journal/config/routes.blood`, `framework/journal/test/sse_tests.blood`

1. Add a public `GET /posts/events` before the dynamic post route. Return `Outcome.Sse` with a fixed topic for the public collection. Set a heartbeat interval and cap open streams, queued bytes and write time. Refuse excess streams before opening the response.
2. Provide one bounded [SseHub.Memory](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/server/sse_hub.blood#L1-L80) around both worker and reactor scopes. Subscribe the connection in `Exchange.on_send` for a successful stream. Handle a rejected subscription and release reservations on every failure. Remove live subscriptions on close and drain.
3. Map S05 to a named `posts_changed` frame. Publish outside locks. Bound topic count and frames per connection. Track rejected frames and slow consumers. The hub reports enqueued frames, so allow clients to resynchronize independently of push.

**Verify** Run `blood test --engine native journal/test/sse_tests.blood`. Open two real streams and a separate editor connection. Assert event-stream headers, heartbeat, silence for drafts, one frame per public transition, continued progress with one stalled reader and zero subscribers after close. Inspect raw bytes for private text.

**Stop** Single-shot [exchange tests](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/server/exchange.blood#L214-L220) cannot verify live SSE cleanup. Keep each hub attached to one reactor.

## S07 Refresh reader HTML and recover missed events

- [x] Verified [two native readers](../framework/journal/test/posts_live_tests.blood) and [manual refresh in Chromium](../framework/test/browser/keyboard_tests.blood). The [H03 WebKitGTK host](../tools/webkit/README.md#observed-browser-operations) received a fixed SSE signal and read fresh HTML. Two live browser sessions, reconciliation and reconnect were subsequently verified under [H08](../framework/test/browser/live_posts_tests.blood).

**Requires** S06

**Files** `framework/journal/app/views/posts.blood`, `framework/web/stream_client.blood`, `framework/journal/test/posts_live_tests.blood`

1. Mark a stable reader region in list and detail HTML. Include an ordinary refresh link to the current reader URL. Keep every reader and editor action usable through HTML alone.
2. Write a Blood client using [http.HttpStream](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md#http11-client) against the S06 listener. On open, reconnect and `posts_changed`, fetch the reader URL afresh. Treat a genuine detail 404 as a removal and clear the withdrawn title and body. Never request an editor URL.
3. Model refresh decisions as a pure Blood state machine. Coalesce bursts into one active request plus one pending refresh, ignore stale replies, revalidate periodically to recover a lost final event and back off on errors. Release the stream and timers on close.
4. Probe a Blood-only browser target separately. Prove it can start, open SSE, fetch same-origin HTML, update the reader DOM and handle page visibility without any additional host code. The pinned [ui.web adapter](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/web/README.md) depends on separate browser modules and does not satisfy that requirement. Only after the probe passes wire one subscription per tab to the same state machine. Dispose on page exit and revalidate on return.

**Verify** Run `blood test --engine native journal/test/posts_live_tests.blood`. Inject fake events, clock and fetch responses for ordering tests. Then publish and withdraw against two real Blood subscribers, disconnect one and check convergence after reconnect. In the browser confirm the refresh link follows J03. Require a separate two-tab test without reloading before claiming automatic browser refresh.

**Stop** If the browser probe fails, record the missing capability and retain working SSE, Blood clients and HTML navigation. Later server cards can proceed. Do not emit browser glue, include HTML in events or update editor forms automatically.

## S08 Expose server controls through vamp

- [x] Verified [native CLI startup and shutdown](../framework/test/cli_smoke_tests.blood), duplicate bind, disabled SSE, two workers with eight slots, live post frames, interrupt and restart. New apps keep default startup until they explicitly support these controls.

**Requires** C03 C04 S04 S07

**Files** `framework/vamp/commands.blood`, `framework/vamp/server.blood`, `framework/vamp/server_tests.blood`, `framework/web/server.blood`, `framework/journal/main.blood`

1. Extend C03's existing command declaration with `--workers N`, `--max-in-flight N`, `--drain-ms N` and `--realtime off|sse`. Forward a single typed config to the app. Start with one worker, four slots, 5000 ms and realtime off. Enable SSE explicitly in the journal example.
2. Validate positive counts against `WorkerPool.max_workers()` and admission capacity before binding. Reject invalid modes and out-of-range durations. Report resolved mode, port, pool size and limits through the CLI's existing output contract.
3. Add CLI tests against a fresh journal database. Exercise startup, duplicate bind, disabled SSE, explicit SSE, live traffic and signal-driven shutdown. Check that the disabled mode omits the live endpoint and any automatic subscription.

**Verify** From `framework/journal/` use a disposable development file and run `vamp db prepare && vamp check && vamp test` and `vamp server --editor --workers 2 --max-in-flight 8 --drain-ms 5000 --realtime sse` on a capable host. Repeat S07, stop with Ctrl-C and restart. `vamp server --workers 0` must exit before binding.

**Stop** Keep controls on the existing `vamp server` command. Report unavailable capabilities explicitly. Never silently substitute inline execution.

## S09 Propagate invalidations between processes

- [x] Verified [two live servers](../framework/journal/test/events_pg_tests.blood) with one dedicated poller apiece. Drafts and rollbacks stayed silent. Publication, temporary loss, coalesced updates, shutdown and restart passed.

**Requires** S07 D03

**Files** `framework/web/events.blood`, `framework/journal/db/migrate/`, `framework/journal/test/events_pg_tests.blood`

1. Add one PostgreSQL revision row per public topic. Increment it atomically inside S05's transaction only for a changed reader projection. Rollbacks leave the revision unchanged.
2. Start one bounded poller per server with a dedicated connection budget, a configurable interval and retry backoff. Read the initial revision before readiness. On change, notify the local hub once and retain the last observed revision. Disable direct local publishing in this mode to avoid duplicates.
3. Re-read after reconnect, coalesce jumps into one refresh and reconcile via S07 on restart. Keep connection handles local to each process. Expose lag, failures and current poller state without logging content.

**Verify** Run `VAMP_TEST_PG=1 blood test --engine native journal/test/events_pg_tests.blood` using D03's isolated Blood fixture. Connect a reader to process B, commit in A and verify B refreshes. Repeat across a poller interruption, rollback, rapid writes and restart. Assert no draft signal and eventual agreement with a fresh GET.

**Stop** This design synchronizes current state. Ordered durable messages and job delivery need separate storage and acknowledgment rules.

## S10 Prototype authorized WebSocket channels

- [x] Verified [the separate loopback listener](../framework/journal/app/channels/README.md) with two authorized clients, revocation, denied requests, malformed frames, overload and repeated drains alongside SSE. Normal Journal boot keeps it disabled.

**Requires** S07 A02

**Files** `framework/web/websocket.blood`, `framework/journal/app/channels/posts.blood`, `framework/journal/config/routes.blood`, `framework/journal/test/channel_tests.blood`

1. Add an opt-in loopback endpoint. Validate the handshake and allowed origin before upgrading. Use [Exchange.on_upgrade](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/server/exchange.blood#L205-L219) on the reactor. A worker upgrade returns 501. Transfer ownership to a bounded session task or close the detached connection immediately.
2. Authenticate using A02 before accepting subscriptions or sending application data. Apply the app policy to each typed subscribe and command, recheck before delivery and close on revocation. Let the server choose topic keys. Start with authorized refresh requests and responses.
3. Use Blood's [frame helpers](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/websocket.blood). Enforce client masking, complete message and queue limits, heartbeat deadlines, clean close and explicit teardown. Reject unsupported fragmented messages until tested. Keep slow sockets off the reactor.
4. Test two authorized clients and one unauthorized client, wrong origin, revoked access, malformed input, overload, disconnect and server drain. Verify each detached socket closes exactly once and subscriptions return to zero.

**Verify** Run `blood test --engine native journal/test/channel_tests.blood` against real loopback sockets. Confirm bidirectional exchange for allowed clients, no private data for denied clients and unaffected SSE readers.

**Stop** [Blood warns](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md) that WebSocket handshakes use unaudited cryptography even without TLS. Keep the feature experimental and disabled by default. Defer public deployment and channel generation.

## S11 Generate a channel and a small browser client

- [x] The [fresh app](../framework/test/channel_smoke_tests.blood) denied access until the owner grant changed. The [socket test](../framework/journal/test/multiplex_tests.blood) exercised two topics, revocation, disconnect and shutdown. The [native client](../framework/journal/app/channels/README.md#two-subscriptions-on-one-socket) requires a new GET after reconnect. Per S11's fallback rule, only native client support is enabled: the browser WebSocket binding stays disabled because the [Chromium probe](../framework/probes/wasm/README.md#chromium-host-probe) rejects direct Wasm module startup. The listener is experimental and loopback-only.

**Requires** S10 G09

**Files** `framework/vamp/generate/{channel,channel_tests}.blood`, `framework/vamp/commands.blood`, `framework/vamp/templates/components/`, generated `app/channels/posts.blood`, `test/posts_channel_tests.blood`, `app/clients/posts_channel.blood`.

1. Register `vamp generate channel Posts`. Plan a named typed subscription and action, one keyed route, explicit authorization hooks and a matching Blood client. Generate rejection by default. Require the experimental transport flag in local fixtures.
2. Implement subscribe, unsubscribe, bounded reconnect with backoff and independent channel IDs on one socket. Reset the subscription set when the session changes. On reconnection fetch current state before displaying it. Never queue write actions for blind replay.
3. Exercise two channels on one native connection. Test allowed and denied subscriptions, an unknown action, revocation, one disconnected client and server shutdown. Keep the S07 read-only SSE path usable without the client.
4. Repeat S07's browser capability check for bidirectional WebSocket messages and close events. Only enable the browser binding after a Blood-only target passes the same subscription and teardown tests. Otherwise report native client support only.

**Verify** Run `blood test vamp/generate/channel_tests.blood`. Preview and apply `vamp generate channel Posts` in a fresh authenticated fixture. Run `vamp test test/posts_channel_tests.blood` before and after explicitly granting owner access. Expect no send on denied routes, no duplicate subscription on reconnect and no leaked sessions.

**Stop** No production WebSocket support or blanket channel permission. S09 covers cross-process public refresh only. Private cross-process messaging needs a separate authenticated adapter and tests.

## S12 Bring live updates to a generated resource

- [x] [Generated stream test](../framework/test/generated_stream_tests.blood) passed on two workers. Page stayed independent, rollback stayed quiet and ordinary HTML remained available after restart with realtime off.

**Requires** S08 G09 W02

**Files** `framework/vamp/{commands,generate/stream,generate/stream_tests}.blood`, `framework/vamp/templates/{app,components}/`, `framework/web/{events,sse}.blood`, `framework/test/generated_stream_tests.blood`.

1. Start outside the checkout with a fresh G04 app and a G06 scaffold. Confirm that the generated entry accepts S08 worker controls and stays fully usable with realtime off. Move reusable stream registration and subscription cleanup from the journal into web helpers. Keep Post and its visibility rule entirely app-owned.
2. Register `vamp generate stream Post`. Resolve the existing reader endpoints and typed reader query. Preview one named stream registration, a reader refresh link, a typed Blood client and `test/posts_stream_tests.blood`. Restrict edits to keyed blocks the templates supply. If a needed block is missing, show the exact manual insertion and stop before writing.
3. Wire S05's event service into the scaffold's explicit write path. Require an app-supplied public projection before enabling delivery. With no public rows no draft write may signal. Emit a fixed refresh only after a committed visible change. Reuse S07 reconciliation. Only add a browser subscription and W02 asset when the S07 browser probe succeeds. Never stream model rows.
4. In the native Blood harness generate Post and Page with different reader rules. Apply the stream plan for Post twice. Check for one registration and connection per subscribed client. Enable only the Post stream. Force rollback, reconnect a reader and trigger one missed event. Verify Page has no new live route or subscription.
5. Add a short recipe to the generated app help for the supported path. Include the reader query to inspect, how to opt in, how to turn streaming off and the focused test. Keep a plain HTML response on every reader URL.

**Verify** Run `blood test vamp/generate/stream_tests.blood` and `blood test --engine native test/generated_stream_tests.blood`. In a disposable app preview and apply `vamp generate stream Post`, then run `vamp db prepare`, `vamp assets build`, `vamp test test/posts_stream_tests.blood` and `vamp server --editor --workers 2 --realtime sse`. On a capable host publish and withdraw across two Blood readers. Both must converge with fresh GETs. Repeat in two tabs if browser support passed S07. Restart with realtime off and confirm the same HTML behavior after refresh.

**Stop** No framework edits should be needed for a third resource. Keep private streams, client writes and cross-process delivery outside this generator until each has its own policy and transport checks.
