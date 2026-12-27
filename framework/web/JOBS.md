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
schedule, queue, version or payload cannot replace the existing job.
The initial schedule is stored independently from the mutable retry time.
Each enqueue with no key inserts a distinct row.

Run `blood test --engine native web/jobs_tests.blood server/jobs_tests.blood`
from the framework workspace for the payload and transaction cases.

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
After inspecting and correcting the cause, run `vamp jobs retry ID`.
This resets the attempt budget for a parked row and retains both ID
and deduplication key.

Delivery is **at least once**. A worker can finish an effect and die
before acknowledging the job. Guard local effects by job ID inside
the same transaction that changes application data. The generated
PublishPost test demonstrates replay across an expired lease.
For external delivery, pass the same idempotency key on each attempt
if the provider supports one. Network delivery can still occur twice.
Avoid holding a local write transaction during any external operation.
