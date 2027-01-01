# Full-stack application workflows

These tasks build on the [data](05-data.md), [web](06-web.md) and [service](07-services.md) contracts. Use Blood 0.0.24 and fictional records. Run the checks from `framework/`. Keep editable policies in `app/permissions/`, queries in `app/data/` and controller actions in `app/actions/`. Changes to generators, commands and setup belong in [Vamp CLI](https://github.com/VampiricHQ/cli). Reuse the [existing extensions](../extensions/README.md) where indicated. A local fixture establishes only the behavior it exercises.

For browser trials install matching Chromium and ChromeDriver binaries. For W09 and S13 set `VAMP_BLOOD_WEB` to the absolute path of the [pinned Blood Web checkout](../framework/web/ISLANDS.md#build-the-island-examples). Check the executed and skipped counts before recording a result.

## D10 Report and batch over scoped associations

- [x] [Report, cursor and export tests](../framework/test/scoped_report_tests.blood) passed on SQLite and PostgreSQL 18.7.

**Requires** D03 D06

**Files** `framework/web/{query,associations,keys}.blood`, new `framework/test/scoped_report_tests.blood`.

1. Build an order report that joins authorized customers and line items. Keep customers with no orders. Apply visibility before [grouping and filtering totals](https://guides.rubyonrails.org/active_record_querying.html#grouping-records). Count each order once across repeated lines.
2. Reuse `vamp_filters` and `vamp_pagination` in the fixture. Bind declared filters and batch by a stable sort plus the complete ordered key. Reject cursors from another scope.
3. Compare the report and a bounded export with an independently calculated fixture. Include duplicate dates and two tenants sharing local IDs.

**Verify** Run `VAMP_TEST_PG=1 blood test --engine native test/scoped_report_tests.blood`. Require matching SQLite and PostgreSQL totals, zero hidden rows, no skipped or repeated keys and a fixed query budget per batch.

**Stop** Keep raw query fragments out of request inputs. Document consistency limits when rows change between batches.

## D11 Reserve the last seat once

- [x] [File SQLite and PostgreSQL trials](../framework/test/reservation_tests.blood) verified the scoped receipt, single reservation and single queued confirmation.

**Requires** D03 W05 B01

**Files** `framework/web/transaction.blood`, `framework/server/{mutations,jobs}.blood`, new `framework/test/reservation_tests.blood`.

1. Race two authorized requests for the final seat. Guard capacity with a conditional update or [adapter-supported row lock](https://guides.rubyonrails.org/active_record_querying.html#pessimistic-locking). Commit the reservation, request receipt and confirmation job in one transaction.
2. Scope each idempotency key to tenant, actor and operation. Compare normalized inputs, reject changed intent and recheck access before returning a stored result.
3. Drop the winning response after commit and repeat the request. Force a rollback in a separate trial.

**Verify** Run `VAMP_TEST_PG=1 blood test --engine native test/reservation_tests.blood`. On SQLite and PostgreSQL expect one reservation, one queued confirmation, zero remaining seats and the same ID on replay. Rollback leaves the seat available.

**Stop** Keep external effects outside database locks. Never retry arbitrary application code after an uncertain commit.

## D12 Rehearse a PostgreSQL schema change across releases

- [x] [PostgreSQL 18.7 rollout and replay](../framework/test/schema_rollout_tests.blood) passed using disposable clusters.

**Requires** D05 B04

**Files** `framework/web/{schema,migrate,databases}.blood`, `framework/server/checkpoints.blood`, new `framework/test/schema_rollout_tests.blood`.

1. Compare a named PostgreSQL writer with clean migration replay. Produce deterministic, data-free [schema snapshots](https://guides.rubyonrails.org/active_record_migrations.html#schema-dumping-and-you) covering defaults, constraints, indexes and ordered keys. Report unsupported objects and drift by name.
2. Expand a populated table with a nullable replacement column. Exercise old and compatible writers together. Resume a bounded backfill after interruption and reconcile concurrent edits.
3. Retire old writers, verify every value, then rehearse tightening constraints and removing the old column in a separate forward migration.

**Verify** Run `VAMP_TEST_PG=1 blood test --engine native test/schema_rollout_tests.blood`. Expect byte-identical dumps after clean replay, detection of a missing index, preserved edits and refusal to contract early.

**Stop** Use disposable local databases. Never rewrite migration history or certify incomplete catalogs.

## D13 Validate typed changes before saving a record

- [x] [Typed change tests](../framework/test/model_change_tests.blood) passed for HTML and JSON, draft and submit errors, a stale write, rollback and one notification. See the [model guide](../framework/web/CRUD.md).

**Requires** D01 W05 W06

**Files** `framework/web/{model,derive,mutations}.blood`, new `framework/test/model_change_tests.blood`, CLI scaffold templates.

1. Extend the generated two-string example with optional dates, a typed status and a bounded integer. Distinguish absent input, a deliberate clear and an unchanged normalized value in HTML and JSON.
2. Share [model validation and change tracking](https://guides.rubyonrails.org/active_model_basics.html) with a form that spans multiple steps and has no table. Validate draft and submit separately. Collect ordered field and record errors for translation.
3. Return the changed fields and saved revision after commit. Suppress notifications for unchanged records and aborted saves.

**Verify** Run `blood test --engine native test/model_change_tests.blood`. Compare both transports for a missing end date, an invalid transition, repeated input and a stale write. Require one committed change and one notification.

**Stop** Keep transitions and allowed fields explicit in app code. Never include protected values in change reports.

## W07 Edit a parent and its children in one form

- [x] [Invoice and line-item trials](../framework/test/nested_form_tests.blood) passed with HTML, JSON, SQLite and scripts-disabled Chromium.

**Requires** W05 D02

**Files** `framework/web/{forms,form_control,mutations}.blood`, `framework/server/mutations.blood`, new `framework/test/nested_form_tests.blood`.

1. Render an invoice and editable lines as a [nested form](https://guides.rubyonrails.org/form_helpers.html#building-complex-forms). Give each row a stable input key, labelled controls and an explicit removal action. Support ordinary HTML submissions.
2. Decode bounded HTML and JSON collections into one typed change set. Authorize every child against the parent. Reject duplicate IDs, undeclared fields and stale revisions before committing the whole change.
3. Preserve submitted values and link each error to its control. Return the equivalent field path and code in JSON.

**Verify** Run `blood test --engine native test/nested_form_tests.blood`. Add, edit and remove lines together. An invalid quantity identifies one row in both formats. A foreign or stale line rolls back every write.

**Stop** Never infer deletion from an omitted child.

## A04 Enroll accounts and revoke sessions across workers

- [x] [Account lifecycle tests](../framework/test/account_lifecycle_tests.blood) passed with two workers, two Chromium profiles and shared SQLite state. See the [provider requirements](../framework/web/IDENTITIES.md#enroll-an-account-and-manage-devices).

**Requires** A02 A03 B05

**Files** `framework/web/{identity,sessions}.blood`, `framework/server/sessions.blood`, new `framework/test/account_lifecycle_tests.blood`, CLI authentication generator.

1. Extend [account and recovery flows](https://guides.rubyonrails.org/security.html#authentication) with pending enrollment, verified activation and deactivation. Delegate verification to reviewed providers. Exercise the `vamp_auth` or `vamp_oidc` adapter where supported.
2. Apply shared attempt limits through `vamp_throttle`. Record recovery mail locally, return generic responses and require one atomic redemption before expiry. Preserve enrolled factor requirements.
3. List a user's active sessions. Revoke one device or all devices through a shared store. Invalidate old sessions on recovery.

**Verify** Run `blood test --engine native test/account_lifecycle_tests.blood`. Use two workers and two browsers. Reject pending accounts, expired or replayed recovery and revoked sessions after restart. Preserve the other device on individual logout.

**Stop** Keep live sign-in disabled pending provider and host review. Use fictional identities.

## A05 Keep tenant boundaries through background work and live updates

- [x] [Tenant isolation tests](../framework/test/tenant_boundary_tests.blood) passed with two workspaces and a reopened SQLite queue.

**Requires** D06 W05 B02 B10 S11

**Files** `framework/web/{policy,cache,channel_mux}.blood`, `framework/server/jobs.blood`, new `framework/test/tenant_boundary_tests.blood`.

1. Resolve a workspace from verified membership. Use `vamp_permissions` in the fixture. Pass the selected tenant explicitly to scoped reads and writes. Clear request state before worker reuse.
2. Carry tenant and actor references into jobs and private subscriptions. Recheck current access before execution, delivery and reconnect. Partition public cache keys and invalidations by tenant.
3. Give two workspaces identical record IDs and slugs. Warm both caches, enqueue work and revoke one membership while both readers remain connected.

**Verify** Run `blood test --engine native test/tenant_boundary_tests.blood`. Denied and missing records agree. The revoked actor gets no job effect or stream data. The other workspace retains its own cached representation and updates.

**Stop** Reject missing context. Keep personalized responses outside shared caches.

## W08 Evolve versioned JSON APIs and typed write clients

- [x] [Four contract and transport cases](../framework/test/api_compatibility_tests.blood) and ten regressions passed. The development CLI generated three passing API tests in a fresh ownership-scoped project.

**Requires** W05

**Files** `framework/web/api.blood`, `framework/server/{api,mutations}.blood`, new `framework/test/api_compatibility_tests.blood`, CLI schema and client generators.

1. Derive versioned [JSON API](https://guides.rubyonrails.org/api_app.html) contracts from controller declarations. Describe writable fields, required inputs, response projections, status codes and field errors separately.
2. Generate typed Blood create, update and delete calls. Carry required authorization and revisions. Distinguish validation, denial, stale writes and uncertain transport outcomes.
3. Compare the proposed schema against a frozen client contract. Exercise a compatible optional response field and a breaking rename. Serve the renamed field under a second version.

**Verify** Run `blood test --engine native test/api_compatibility_tests.blood`. Both clients complete authorized writes over loopback. Reject an unversioned break at its declaration. A stale edit leaves the record unchanged.

**Stop** Never serialize private model fields or replay uncertain writes automatically. Keep OpenAPI and GraphQL in optional packages.

## W09 Declare browser access and response policies per route

- [x] [Response policies](../framework/web/CONFIG.md#declare-browser-policy-per-route) passed the [two-origin Chromium trial](../framework/test/browser/response_policy_tests.blood), including a pinned Blood island.

**Requires** W04 W03 A03 I03

**Files** `framework/web/{middleware,assets,config}.blood`, `framework/server/routing.blood`, new `framework/test/browser/response_policy_tests.blood`.

1. Derive an inspectable [content security policy](https://guides.rubyonrails.org/security.html) for plain and enhanced pages from declared asset needs. Check framing, referrer handling and error responses. Report a missing host capability at build time.
2. Opt selected API routes into [cross-origin resource sharing](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS). Declare the exact origins, methods, headers and credential policy. Reuse routing for preflight and include response variants in cache decisions.

**Verify** Run `blood test --engine native test/browser/response_policy_tests.blood`. Serve two local origins. Verify a permitted read, a refused origin, a denied write, cache separation and successful island startup with the declared policy.

**Stop** Preserve server authorization and form protections. Keep development allowances out of releases.

## B12 Stage private uploads before attaching them

- [x] [Disk staging and offline connector checks](../framework/test/staged_upload_tests.blood) passed. Direct provider grants remain disabled.

**Requires** B06 A03

**Files** `framework/web/storage.blood`, `framework/server/storage.blood`, new `framework/test/staged_upload_tests.blood`.

1. Issue a bounded, expiring upload reservation tied to actor, owner and slot. Support private disk staging and a [direct upload](https://guides.rubyonrails.org/active_storage_overview.html#direct-uploads) adapter using provider grants where available. Evaluate `vamp_s3` against a disposable store.
2. Transfer bytes outside database transactions. Verify the immutable object version, size and type. Recheck access and claim that version once in a short attachment transaction.
3. Retain valid staged files through form errors. Race finalization with retryable cleanup of expired, unclaimed objects.

**Verify** Run `blood test --engine native test/staged_upload_tests.blood`. A paused transfer permits unrelated writes. Duplicate completion links once. Reject changed bytes, oversized files and revoked access. Cleanup preserves attached files.

**Stop** Disable direct transfer for providers lacking enforceable limits or immutable object identity. Report remote checks separately.

## B13 Control queue priorities and concurrent work

- [x] [Queue controls](../framework/web/JOBS.md#queue-control) passed [SQLite and PostgreSQL trials](../framework/test/queue_control_tests.blood) and paired development CLI checks. The durable eight-claim cycle reserves two ordinary turns and one for each intermediate priority.

**Requires** B04 A02

**Files** `framework/web/jobs.blood`, `framework/server/{jobs,job_worker,checkpoints}.blood`, new `framework/test/queue_control_tests.blood`, CLI job commands.

1. Schedule ready jobs by bounded priority with an explicit fairness rule. Enforce [concurrency limits](https://guides.rubyonrails.org/active_job_basics.html#concurrency-controls) per account across worker processes. Release capacity on completion or lease expiry.
2. Expose redacted queue depth, oldest wait and blocked counts. Authorize and audit pause, resume, retry and cancellation. Check cancellation at safe batch boundaries.
3. Flood one account with urgent exports, leave ordinary work queued for another and interrupt a lease holder.

**Verify** Run `VAMP_TEST_PG=1 blood test --engine native test/queue_control_tests.blood` with the [PostgreSQL fixture tools](../framework/README.md#database-adapter-checks) on PATH. Confirm one active lease per account, bounded wait for ordinary work, no claims while paused and recovery after expiry. Denied operator actions leave queue state unchanged.

**Stop** Preserve at-least-once delivery. Reject stale completions. Cancellation cannot undo committed effects.

## B14 Edit a formatted document in an ordinary browser

- [x] [Document trials](../framework/test/browser/document_editor_tests.blood) passed with ordinary Chromium controls and the [opt-in WebKitGTK keyboard host](../tools/webkit/README.md#edit-a-structured-document). Both forms produced the same typed tree and escaped output.

**Requires** B09 I05

**Files** [Structured editor](../framework/web/RICH_TEXT.md), `framework/web/{rich_editor,rich_text}.blood`, new `framework/test/browser/document_editor_tests.blood`.

1. Add keyboard commands for emphasis, links, lists and undo to the existing structured form. Map selections to typed blocks through a pinned host. Keep the existing controls when selection APIs are unavailable.
2. Exercise an [attachment in the editor](https://guides.rubyonrails.org/action_text_overview.html), plain-text paste, rejected links and a concurrent edit. Preserve the user's draft and focus for explicit conflict resolution. Check attachment access again on save and render.

**Verify** For both hosts use the [WebKit dependencies](../tools/webkit/README.md#edit-a-structured-document) and run `VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/document_editor_tests.blood`. Round-trip the same document through enhanced and ordinary forms. Compare the block tree, escaped HTML and plain text after undo, reload and access loss.

**Stop** Report unsupported browser operations individually. Keep raw HTML import disabled.

## S13 Deliver private updates across two server processes

- [x] All three [private fanout tests](../framework/test/private_fanout_tests.blood) passed on loopback. Native and Chromium WebSockets received bounded revision hints. [The HTTP fallback](../framework/journal/app/channels/README.md#private-delivery-across-two-processes) recovered across adapter outages.

**Requires** S09 S11 R02 A05

**Files** `framework/web/{websocket,channel_mux}.blood`, [Journal channels](../framework/journal/app/channels/README.md), new `framework/test/private_fanout_tests.blood`.

1. Extend the [channel workflow](https://guides.rubyonrails.org/action_cable_overview.html) with an app-selected private invalidation adapter. Subscribe on one process and commit on another. Send scoped revision hints, reauthorizing the actual read locally.
2. Bound per-subscriber work and recover from missed hints with a fresh snapshot. Compare native WebSocket and ordinary browser delivery through a supported Blood host. Keep the existing HTTP refresh fallback.

**Verify** Run `blood test --engine native test/private_fanout_tests.blood`. Restart a subscriber process, disconnect the adapter, revoke membership and reconnect two readers. Check final revisions, denied reads, queue limits and teardown on each transport.

**Stop** Record browser WebSocket support separately from HTTP recovery. Keep the trial on loopback.

## P09 Trace work across services and report errors once

- [x] [Three SQLite service trials](../framework/test/service_trace_tests.blood) passed with 21 regressions. See [event and error subscriptions](../framework/web/JOBS.md#follow-a-request-into-a-job).

**Requires** P01 B05 B06 B10

**Files** `framework/web/{instrumentation,mail,cache}.blood`, `framework/server/{job_worker,storage}.blood`, new `framework/test/service_trace_tests.blood`.

1. Extend request traces with typed [event subscriptions](https://guides.rubyonrails.org/active_support_instrumentation.html) for queries, cache lookups, jobs, mail and storage. Carry a correlation ID from enqueue to execution and identify each attempt separately.
2. Provide a bounded [error reporter](https://guides.rubyonrails.org/error_reporting.html) for handled and unhandled failures. Record operation, severity and editable source. Exclude arguments, raw SQL, addresses and credentials.
3. Follow a request through a cache miss and queued delivery. Fail the first attempt, then retry with a slow or failing subscriber.

**Verify** Run `blood test --engine native test/service_trace_tests.blood`. Expect one report for the failed attempt, linked spans for both attempts, counted drops under pressure, unchanged delivery and no sentinel secret in output.

**Stop** Keep exporters optional. Subscriber failures must never change transaction outcomes.

## T07 Share application test helpers across generated projects

- [x] [Four app helper cases](../framework/test/app_helper_tests.blood) passed, including a generated mailer, two separate servers and a [keyboard submission and reload](../framework/test/browser/announcement_tests.blood) in Chromium.

**Requires** T05 D09 B05

**Files** `framework/web/{request_test,fixtures}.blood`, `framework/test/browser/`, new `framework/test/app_helper_tests.blood`, CLI test templates.

1. Extend the existing Blood [integration and system test](https://guides.rubyonrails.org/testing.html) workflow with isolated fixtures, a controllable clock, independent cookie jars, redirect assertions and field error checks.
2. Record queued jobs and mail per test. Advance time, drain only eligible work under a fixed limit and assert recipient, count and delivery outcome without network access.
3. Generate a scheduled announcement example. Reuse the request scenario in a keyboard journey through the existing browser harness. Report browser prerequisites separately.

**Verify** Use a matching development CLI as described in the [announcement test guide](../framework/README.md#test-a-scheduled-announcement). Run `blood test --engine native test/app_helper_tests.blood`. Two parallel apps see separate clocks and records. Only the due announcement sends once. With Chromium installed, verify the visible result after refresh.

**Stop** Keep helpers out of release builds. Never count a skipped browser run as passing.
