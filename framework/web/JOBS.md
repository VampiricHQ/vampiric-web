# Enqueue a record in the application transaction

A record job carries a positive record ID. Its registered kind and version
determine how the application decodes it. The handler must read current data
when it runs. Exclude user text, credentials and object snapshots from the
payload. The first version accepts one field named `record_id`. Extra,
duplicate and missing fields fail validation. The encoded limit is 16 KiB.

`vamp_web.record_job("PublishPost", id)` constructs a job due immediately.
A nonzero `due_at` uses UTC Unix seconds. The queue defaults to `default`.
Queue and kind names use up to 64 ASCII letters, digits, hyphens or
underscores. An optional key contains up to 192 printable ASCII characters
without spaces.

Use `vamp_server.enqueue_in` for a job that depends on a local change.
Borrow the same `sql.Tx` for the write and enqueue. Return the pending
notifications from the transaction and dispatch them after it commits.

```blood
let (job_id, changes) = sql.tx_write(|mut tx: sql.Tx| -> (i64, vamp_web.PendingChanges) {
    let pending = vamp_web.PendingChanges {}
    let _ = tx.exec(sql"INSERT INTO posts (id, title) VALUES (42, 'Snow')")?
    let job = vamp_web.record_job("PublishPost", 42, key: .Some("post:42"))
    let id = vamp_server.enqueue_in(tx, app_jobs(), job, mut pending)?
    (id, pending)
})?
changes.dispatch()
```

The example assumes the application supplies `app_jobs()` and has the
indicated `posts` table. The caller needs `sql.Db` and `vamp_web.Events`
and propagates `sql.Error` and `vamp_web.JobIssue`. For a standalone
enqueue, `vamp_server.enqueue(app_jobs(), job)` owns the transaction.

The queue table lives in the same database. A rollback discards both
writes. A committed insert records the topic `jobs:default` once per
transaction. A worker can poll the indexed queue after any lost wake.
A missed notification leaves the row eligible.

A key is unique within its kind for the row's lifetime. An identical
request returns the same ID without a second wake. Changing the original
schedule, queue, priority, account, version or payload cannot replace the existing job.
The initial schedule is stored independently from the mutable retry time.
Each enqueue with no key inserts a distinct row.

Run `blood test --engine native web/jobs_tests.blood server/jobs_tests.blood`
from the framework workspace for the payload and transaction cases.

## Recover a reservation after a lost response

A job key protects one queue row. To protect the reservation itself, freeze
`vamp_web.mutation_schema()` in an application migration in the same database
as the seats and jobs. After session and CSRF checks, construct a
`vamp_web.MutationRequest` from the authenticated tenant and actor IDs,
a fixed operation name, the client's retry key and a canonical encoding
of the validated inputs. For example, parse a positive screening ID once
and use its decimal string for `intent`. Include every input that changes
the requested effect. Use a new key for each new request.

Supply a `vamp_server.MutationHandler` and call `vamp_server.mutate_once`.
The [reservation fixture](../test/reservation_tests.blood) shows both methods.

- `allowed` checks current membership. On replay it also checks the
  caller's access to the stored record ID. A revoked caller gets `Denied`.
- `apply` uses the supplied transaction to decrement a positive remaining
  seat count, insert the reservation and call `enqueue_in`. It returns
  the reservation ID. A failure rolls back the receipt and all three writes.

The receipt stores the intent digest and resulting ID. For a given tenant,
actor, operation and key, changing the intent returns `Conflict`. If the
response is lost, send the same request with the same key. A committed
receipt returns the ID without another job or wake. Keep receipts for
the entire retry window. A deleted receipt cannot prevent a duplicate.
Commit errors propagate to the caller. The helper never retries the handler.
Send confirmations from the job worker after commit.

With the [PostgreSQL fixture tools](../README.md#database-adapter-checks)
on PATH, run `VAMP_TEST_PG=1 blood test --engine native test/reservation_tests.blood`
from `framework/` to exercise both adapters.

## Follow a request into a job

An app can opt into [typed service events](instrumentation.blood) for
queries, cache lookups, storage, enqueue, execution and mail. The default
provider is silent. Give `ServiceEvents.Recording` two bounded channels, one
for `ServiceEvent` spans and one for `ServiceFailure` reports. Drain them in
an independent consumer. The producer never waits for channel space. Use
`ServiceEvents.dropped()` to count overflow, invalid sources and missed
links. Retain the channels until producers and consumers have stopped.

Use `request_key.services()` to start with the same numeric request ID as
the HTTP completion. Assign IDs uniquely within the period being observed.
Pass the trace explicitly to `traced_get`, `stage_traced` or `enqueue_traced`.
For a query, call `trace.span(.Query, .Succeeded, start, end)` with the
monotonic clock readings. Report failures with the operation, severity,
handled flag and a fixed application source path. Never build a source
path from user data. The events omit SQL, recipients, bodies and keys.

For [job correlation](../server/service_trace.blood), freeze
`vamp_server.job_trace_schema()` in an application migration after the queue
migration. The link is best effort. The queue commits first and wakes
workers after the link attempt. If the process exits between writes, a
worker polls early or the table is unavailable, the worker reports request
ID zero. Duplicate enqueues preserve the original recorded link.

Workers use `lease.service_trace()` for each attempt and
`vamp_server.finish_traced` for the conditional completion. Only the first
report per request, job and attempt is kept in a rolling window of 256
failures per recording provider. Manual retries reset the queue's attempt
counter. This local window cannot guarantee deduplication across restarts,
manual retries or several processes. The [tests](../test/service_trace_tests.blood)
exercise retry, a full channel, an absent link store and redaction.

## Generate a background job

From an application created with this version of `vamp`, run

```text
vamp generate job PublishPost --dry-run --json
vamp generate job PublishPost
vamp db migrate
vamp test
```

Review `app/jobs/publish_post.blood` and `test/publish_post_job_tests.blood`.
The generator registers the typed kind and handler in `config/jobs.blood`.
The first job installs one shared queue migration. Further jobs verify
the migration and reuse it. Repeating the same command reports unchanged
outputs. Remove dependent jobs first if undoing a pending installation.

Call `enqueue_publish_post(tx, id, mut pending, key: .Some("post:42"))`
inside the write transaction. Use an ID-specific key when some requests
may be replayed. After commit, call `pending.dispatch()`. See
the transaction example above for rollback and wake semantics.

The `PublishPost` example expects a `posts` table with an integer `id`
when its handler runs. It reloads the row and records a publication
request in `vamp_job_effects`, guarded by the job ID. Publication stays
under the application's explicit visibility rule. Other generated
handlers return `.Unconfigured` until you implement them.

## Run work separately from HTTP

Start `vamp jobs work` in its own process. Use `vamp jobs work --once`
to attempt at most one due job. An empty queue is successful.
`vamp jobs list --json` returns at most 50 records in descending ID order
with state, queue, attempts, timing and a short error code. It omits
arguments, lease tokens, keys and stack traces. The default queue is
`default`. Select a queue with `--queue NAME` on work and list.

The worker polls every 250 milliseconds when idle. SIGINT or SIGTERM
stops further claims. The independent web process can keep serving
requests. A short claim transaction increments the attempt counter and
writes a fresh 60-second token. The worker commits that claim before
calling application code. `vamp_server.renew_job` can extend a live
lease. Renewal, completion and failure all require the current token
before expiry. Losing a lease prevents an old worker from acknowledging
a replacement's work.

The first retry follows a five-second delay. Later delays double up to
one hour. Five attempts exhaust the default budget. A crash after the
last claim parks the row on the next poll after expiry. Permanent
failures, missing records and unconfigured handlers also park immediately.
After inspecting and correcting the cause, an authorized operator can
run `vamp jobs retry ID`.
This resets the attempt budget for a parked row and retains both ID
and deduplication key.

Delivery is **at least once**. A worker can finish an effect and die
before acknowledging the job. Guard local effects by job ID inside
the same transaction that changes application data. The generated
PublishPost test demonstrates replay across an expired lease.
For external delivery, pass the same idempotency key on each attempt
if the provider supports one. Network delivery can still occur twice.
Avoid holding a local write transaction during any external operation.

## Queue control

These additions require the paired development builds of Web and Vamp CLI.
New queues include the control tables. For an existing SQLite or PostgreSQL
queue, stop old workers and freeze the SQL from
[`queue_control_upgrade`](jobs.blood) in a new numbered migration.
Preserve the original migration's checksum. Back up and rehearse the change
before switching all processes together.

```blood
let job = vamp_web.record_job("Export", request_id,
    account: account_id, queue: "exports", priority: 3, due_at: now)
let id = vamp_server.enqueue_in(tx, app_jobs(), job, mut pending)?
```

Use an application-owned positive account ID to limit the account to one
active lease across all queues. Zero preserves unscoped scheduling.
The scheduler locks one shared row for short claim and renewal transactions.
It releases the lock before execution. Completion, a committed intermediate
checkpoint and expiry release capacity. The account controls scheduling
only. The handler must still reauthorize the request.

Priorities run from 0 (ordinary) through 3 (urgent). Successful claims
repeat the order `3, 3, 3, 0, 3, 2, 1, 0`. An empty turn goes to the highest
eligible tier. When all four have ready work, ordinary work gets a turn
every four claims. Each middle tier gets one every eight. These are bounds
on eligible tiers. An individual job may have to wait for its account
or earlier jobs at the same priority. The earliest due job wins within a
tier, with ties resolved by ID. Each queue keeps its own turn counter
across processes and restarts. A deduplication key cannot change the
original account or priority.

The generated `AppQueueOperator` in `config/jobs.blood` denies mutations
until the application authenticates a local operator and grants a specific
operation on that queue. Return a positive, stable operator ID for a grant.
Each successful change writes one `vamp_queue_audit` row in its transaction
with operator ID, action, queue, optional job ID and UTC time.
For a web confirmation, use `retry_reviewed_job` with the count of prior
manual retries from the preview. A stale submission cannot retry the same
job a second time even after another failure. Keep the audit rows until
the job is retired.

```text
vamp jobs status --queue exports --json
vamp jobs pause --queue exports
vamp jobs resume --queue exports
vamp jobs retry 17
vamp jobs cancel 18
```

Status reports due and reclaimable depth, running leases, blocked count
and the oldest known wait in seconds. Expired leases that have exhausted
their attempts are excluded even before cleanup. Pass the worker's policy
to `queue_stats` if it differs from the default. A paused queue blocks its entire
depth. Otherwise only occupied accounts count as blocked. Use a positive
UTC due time for wait measurements. The immediate sentinel zero has no
timestamp and contributes no measured age. Status omits accounts, job
arguments, tokens and keys.

Pausing leaves active leases alone. Cancellation immediately retires
waiting work. A running cancellation retains capacity until the next
safe batch boundary, acknowledgement or expiry. The job stays parked
with the code `cancelled`. It cannot be retried. Cancellation preserves
committed checkpoints and cannot undo an external effect.

Run the [queue tests](../test/queue_control_tests.blood) with
`blood test --engine native test/queue_control_tests.blood`. The process
case interrupts one holder in a disposable SQLite database.
With the [PostgreSQL fixture tools](../README.md#database-adapter-checks)
on PATH, run `VAMP_TEST_PG=1 blood test --engine native test/queue_control_tests.blood`
to include lease exclusion and transactional audit rollback in an isolated
local cluster.

## Schedule recurring work

Start in a newly generated app. Review the schedule before running a tick.

```text
vamp generate job PublishPost
vamp generate schedule PublishPost --dry-run --json
vamp generate schedule PublishPost
vamp db migrate
vamp jobs tick --json
vamp jobs tick --json
vamp jobs list --queue scheduled --json
```

The example in `app/jobs/publish_post_schedule.blood` queues record 1
daily at 00:00 UTC. Set your real start and ID before use. The start is a
nonnegative Unix timestamp in seconds. The interval is a positive number of
seconds. Use a unique ASCII name for each rule in `config/schedules.blood`.
Keep a rule's name stable while it owns a cursor. Changing the name starts
a new schedule. A job on the separate `scheduled` queue only runs when
you start `vamp jobs work --queue scheduled`.

An external timer calls `vamp jobs tick` periodically. Each invocation
validates the complete schedule before writing. It locks each due cursor,
queues at most the latest due slot, and advances its cursor in the same
transaction. The key format `schedule:NAME:SLOT` is reserved for ticks.
A failed transaction rolls back every cursor and job in that pass.
Two invocations in the same slot report one enqueue followed by zero.
A backward clock jump leaves committed cursors unchanged.

`enqueued` counts dispatched slots, and `skipped` counts earlier due
slots coalesced by the tick, including missed intervals since the configured
start on the first run. No backlog is replayed. A daily interval always
means 86,400 seconds. Local calendar rules and daylight saving adjustments
are outside this scheduler.

## Resume a job in bounded batches

A workflow extends an existing job. Install it before enabling the worker.

```text
vamp generate workflow PublishPost --dry-run --json
vamp generate workflow PublishPost
vamp db migrate
vamp test test/publish_post_workflow_tests.blood
vamp jobs work --once
```

Edit `app/jobs/publish_post_workflow.blood`. The generated one-step
workflow calls the original handler once. Replace that call with your
local batch. Each named step has its own limit from 1 to 1,000.
Read from `batch.cursor`, process at most `batch.limit` entries in
a deterministic order, and return `BatchProgress` with the number
processed and whether this step has ended. For the final partial batch,
set `end_of_step` even when no records remain. An unfinished batch must
advance by at least one record. A completed step starts the next step
at zero. A completed workflow remains recorded until its job is removed.

Use the provided transaction for every local write. The framework checks
the lease before the first read and again when persisting the cursor.
A failure or an expired lease rolls back both the writes and the cursor.
An intermediate commit makes the row ready with a fresh retry budget.
Each `--once` invocation handles at most one batch. A crash between the
last commit and acknowledgement resumes at the completed checkpoint.

Keep step names stable. Increase the workflow version whenever the step
order or cursor meaning changes. A saved version, step name or position
that no longer matches parks the job with `workflow_changed`. Restore a
compatible definition or migrate the saved cursor deliberately before
running `vamp jobs retry ID`.

When an effect must cross a process boundary, record a delivery request
in the batch transaction and send it separately. Use `batch.key(job_id)`
as the provider idempotency key. It includes the workflow version, step
and starting cursor and stays constant on replay. Keep external calls
outside the write transaction.
