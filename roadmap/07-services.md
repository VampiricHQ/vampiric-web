# Jobs, mail, files and caching

Build one card at a time. Paths start at the repository root. Run `vamp` examples in a disposable generated app with fictional data. These commands are targets. Add package tests for every case below and run `cd framework && blood check && blood test` from the root. Inject the clock, storage and delivery effects so the default suite needs no network or real credentials.

## B01 Enqueue a typed job in a transaction

- [x] [Job generation](../framework/web/JOBS.md) verified in a clean app with two registered jobs, one queue migration, matching preview and repeat, rollback and duplicate-key coverage. Worker recovery belongs to B02.

**Requires** D01 G06

**Files** `framework/web/jobs.blood`, `framework/vamp/commands.blood`, `framework/vamp/job_generator.blood`, `framework/web/jobs_tests.blood`

1. Register `job` through G06. Generate `app/jobs/publish_post.blood`, `test/publish_post_job_tests.blood`, a typed handler registration and one shared queue migration on first use. Derive help and JSON discovery from the same entry. Compose this installer in later generators.
2. Define a versioned payload with explicit fields. Pass record IDs and reload the record at execution. Reject unknown kinds, unsupported versions and oversized payloads. Keep payloads out of diagnostics.
3. Store ID, kind, version, payload, queue, due time, state, attempt count, lease token and expiry, last error code and optional deduplication key. Index ready work by queue, state, due time and ID. Enforce uniqueness on kind and non-null key for the lifetime of the row.
4. Insert using the caller's database transaction. Return the existing ID on an identical keyed enqueue and an error on differing input. Wake workers only after commit. Polling must recover a missed wakeup.

**Verify** Run `vamp generate job PublishPost`, `vamp db migrate`, then `vamp test`. Generate the same job again and check for zero new files. Test that rollback leaves no job and two identical enqueues commit one row.

**Stop** Keep the queue in the application database. A separate queue needs a durable handoff across databases.

## B02 Claim, retry and finish work

- [x] [Lease tests](../framework/server/job_worker_tests.blood) race workers on disk, expire leases and reject late acknowledgements. The [fresh-app exercise](../framework/test/jobs_smoke_tests.blood) verifies idle work, parking, manual retry, bounded listings and SIGTERM. Delivery is at least once.

**Requires** B01

**Files** `framework/web/job_worker.blood`, `framework/web/job_worker_tests.blood`, `framework/vamp/jobs.blood`, `framework/vamp/commands.blood`

1. Register `vamp jobs work`, `list` and `retry ID`. Dispatch through the built application's handler registry. Make `work --once` attempt at most one due job and exit cleanly if idle. List bounded rows of metadata without arguments or stack traces.
2. Claim one due or expired row in a short transaction with a conditional update. Increment the attempt count and issue a fresh lease token. Commit before calling the handler. Match the current unexpired token on renewal, completion and failure. Stop claiming on shutdown.
3. Use capped exponential delays for retryable errors. Park permanent errors and exhausted attempts for inspection, including repeated worker crashes. Allow explicit retry only for parked work. Preserve the original ID and deduplication key.
4. Document at-least-once delivery. Have the sample handler guard its write using the job ID in the same transaction. Pass stable idempotency keys to capable external providers.

**Verify** Run `vamp jobs work --once` and `vamp jobs list --json` against an empty queue. In tests race two workers on one file-backed database, expire the winner's lease, then reject its late acknowledgement. Advance the fake clock through retry, exhaustion and manual retry. Assert one committed business change.

**Stop** Keep [background workers](https://guides.rubyonrails.org/active_job_basics.html) independent of HTTP workers. Never promise exactly-once external delivery.

## B03 Schedule recurring work

- [x] [Concurrent ticks](../framework/server/schedules_tests.blood) and the [generated schedule](../framework/test/jobs_smoke_tests.blood) cover two invocations in one slot, restart, missed intervals and rollback. Run the scheduled worker separately.

**Requires** B02

**Files** `framework/web/schedules.blood`, `framework/web/schedules_tests.blood`, `framework/vamp/jobs.blood`, `framework/vamp/job_generator.blood`, `framework/journal/config/schedules.blood`

1. Add a typed schedule with a unique name, UTC start, positive interval and registered job. Validate the configuration before writes.
2. Register `vamp jobs tick` for one pass by an external scheduler. Add a migration for the last dispatched slot per schedule. In one transaction claim the latest due slot, enqueue with a name-and-slot key and advance the cursor. Coalesce missed slots and report how many were skipped.

**Verify** Run `vamp jobs tick --json` twice at the same fixture slot. Expect one enqueue, then zero. Test concurrent ticks, restart after several intervals, a backward clock jump and rollback before cursor update.

**Stop** Defer cron expressions and local calendar times until a maintained scheduler handles timezone transitions.

## B04 Resume a multi-step job

- [x] The [checkpoint tests](../framework/server/checkpoints_tests.blood) cover interruption, stale leases, incompatible versions and failed acknowledgement. The [application test](../framework/test/jobs_smoke_tests.blood) runs the generated workflow and checks its durable checkpoint.

**Requires** B02

**Files** `framework/web/checkpoints.blood`, `framework/web/checkpoints_tests.blood`, `framework/vamp/job_generator.blood`

1. Extend the queue installer with an additive migration for job ID, workflow version, named step and cursor. Give each step a stable name and a bounded batch size.
2. Commit each batch's local writes and checkpoint together after validating the current lease. Resume at the next batch on retry. Park jobs whose saved step or version no longer matches the handler. Use per-step idempotency keys for external calls.

**Verify** Run `blood test web/checkpoints_tests.blood` from `framework/`. Interrupt a three-batch export before and after its second commit. Both runs must produce three distinct batches. Test stale leases and an incompatible workflow upgrade.

**Stop** Keep [resumption](https://guides.rubyonrails.org/8_1_release_notes.html#active-job-continuations) local to a single job. Do not persist executable continuations.

## B05 Render, preview and deliver mail

- [x] [Weekly preview and delivery](../framework/web/MAIL.md) passed in a [fresh application](../framework/test/jobs_smoke_tests.blood). Tests cover escaping, rollback, revoked consent, hidden content, transient failure and replay. Only the recording provider is available. No live mail was sent.

**Requires** B02 W01

**Files** `framework/web/mail.blood`, `framework/web/mail_tests.blood`, `framework/vamp/mail.blood`, `framework/vamp/commands.blood`

1. Register `mailer` and `mail preview`. Generate `app/mailers/digest.blood`, paired escaped HTML and plain text views under `app/views/digest/`, a fictional weekly preview and `test/digest_mailer_tests.blood`.
2. Render a typed envelope and both bodies independently of delivery. Reject invalid addresses and multiline header values. Route previews to a local renderer and tests to a recording provider.
3. Implement immediate and queued delivery using the same [mailer](https://guides.rubyonrails.org/action_mailer_basics.html). For queued messages recheck recipient consent and resource visibility at send time. Use a maintained delivery client with explicit timeouts and provider error classification.

**Verify** Run `vamp generate mailer Digest`, `vamp db migrate`, `vamp mail preview Digest weekly` and `vamp test`. Preview sends zero messages. Test HTML escaping, rollback, revoked consent and a transient provider failure followed by success.

**Stop** Ship only the recording provider until the real client passes isolated integration tests. Never send a live message from the default suite.

## B06 Attach private files

- [x] [Storage](../framework/web/STORAGE.md) passed both provider contracts. A [fresh application](../framework/test/storage_smoke_tests.blood) ran its queue worker, deleted a private disk object and retired the matching database row. Remote providers remain disabled.

**Requires** A02 B02

**Files** `framework/web/storage.blood`, `framework/web/storage_tests.blood`, `framework/vamp/storage_generator.blood`, `framework/vamp/commands.blood`

1. Register `vamp generate storage`. Install blob metadata and attachment migrations, `config/storage.blood` and a download route guarded by the owner's policy. Model one or many attachments by owner and named slot.
2. Implement a memory provider and private disk storage outside the public tree. Use opaque server-issued keys. Enforce [upload limits and type checks](https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html) while staging bytes. Keep original names as display metadata only.
3. Link an authorized owner only after storage succeeds. Reclaim abandoned uploads after a grace period. On detach enqueue a purge that atomically marks an unreferenced blob as deleting before removing bytes. Block new links to deleting blobs and retry interrupted deletes.

**Verify** Run `vamp generate storage`, `vamp db migrate` and `vamp test`. Exercise both providers with an oversized upload, duplicate names, a failed database write, unauthorized reads, two owners sharing one blob and a retried purge.

**Stop** Gate remote object stores on a maintained SDK passing the same contract. Keep untrusted files private.

## B07 Route inbound mail

- [x] The [mailbox adapter](../framework/web/MAILBOX.md) passed delivery, replay, rejection and retention tests with private storage. The [generated app](../framework/test/storage_smoke_tests.blood) shares its queue and receipt migrations. Public ingress and MIME parsing remain disabled.

**Requires** B05 B06

**Files** `framework/web/mailbox.blood`, `framework/web/mailbox_tests.blood`, `framework/vamp/mailbox_generator.blood`, `framework/vamp/commands.blood`

1. Register `mailbox`. Generate `app/mailboxes/replies.blood`, `config/mailboxes.blood`, an inbound receipt migration and `test/replies_mailbox_tests.blood`. Start with a local fixture adapter.
2. For a live [ingress](https://guides.rubyonrails.org/action_mailbox_basics.html), bound request bytes and verify the provider's delivery using its supported library before persistence. Store the private message and atomically record its blob reference, unique provider delivery ID and routing job before acknowledging it.
3. Parse with a maintained MIME library under part and size limits. Dispatch by envelope recipient. Require independent authorization for changes to records. Track delivered, rejected and failed outcomes. Expire raw content and attachments per configured retention.

**Verify** Run `vamp generate mailbox Replies`, `vamp db migrate` and `vamp test`. Duplicate deliveries create one job. Unknown recipients, invalid verification, malformed messages and forged senders cause no application write.

**Stop** Leave public ingress disabled without verified delivery and a supported parser. Accept pre-parsed local fixtures for routing tests.

## B08 Derive bounded file variants

- [x] [Variant generation](../framework/web/VARIANTS.md) passed the [generated app exercise](https://github.com/VampiricHQ/cli/blob/main/variants_smoke_tests.blood) and the [native processor checks](../framework/server/variants_tests.blood). Without a supported processor, original files remain available through the private policy.

**Requires** B06

**Files** `framework/web/variants.blood`, `framework/web/variants_tests.blood`, `framework/vamp/storage_generator.blood`

1. Add an additive migration with a unique key on source blob, named preset and processor version. Queue generation once per key and render a placeholder while pending.
2. Run a maintained image processor outside the request with format, pixel, memory and time limits. Recheck source availability before linking the result. Serve through the original policy and purge derived files with the source.

**Verify** Run `blood test web/variants_tests.blood` from `framework/`. A fake processor must see one invocation for two simultaneous requests. Test invalid input, timeout, preset upgrade and deletion during processing.

**Stop** Without a bounded [processor](https://guides.rubyonrails.org/active_storage_overview.html), expose only original downloads and a capability diagnostic.

## B09 Edit rich text with attachments

- [x] [Rich text](../framework/web/RICH_TEXT.md) passed structured round trips, escaping and revoked access tests. The [generated application](../framework/test/storage_smoke_tests.blood) migrated, linted and tested a Post with a separate body document. HTML import stays disabled.

**Requires** B06 W01

**Files** `framework/web/rich_text.blood`, `framework/web/rich_text_tests.blood`, `framework/vamp/rich_text_generator.blood`, `framework/vamp/commands.blood`

1. Register `rich_text MODEL FIELD`. Generate a separate versioned document table keyed by owner and field, a typed accessor, a form helper and tests. Reject existing field collisions and leave plain text columns intact.
2. Support a small structured document of paragraphs, emphasis, links and authorized attachment references. Validate depth, size and URL schemes. Render through escaped helpers and derive a plain text alternative. Recheck access when resolving attachments.
3. Provide a plain textarea fallback and an enhanced editor that round-trips the same document. Require a maintained [sanitizer](https://cheatsheetseries.owasp.org/cheatsheets/Cross_Site_Scripting_Prevention_Cheat_Sheet.html#html-sanitization) before accepting pasted HTML.

**Verify** In a fixture with a Post lacking a body field run `vamp generate rich_text Post body`, `vamp db migrate` and `vamp test`. Check round trips, escaping, disallowed URLs and a revoked attachment. Editing plain text must never silently drop existing formatting.

**Stop** Keep HTML import disabled when sanitization is unavailable. Require explicit conversion before flattening a rich document.

## B10 Cache public fragments across workers

- [x] [Journal’s cache](https://github.com/VampiricHQ/cli/blob/main/README.md#cache-public-html-fragments) passed shared-worker, late-fill, expiry, withdrawal, rollback and PostgreSQL revision tests. [CLI coverage](../framework/test/cli_smoke_tests.blood) confirms successive generation bumps and refusal to create an absent database.

**Requires** D01 W01 S05

**Files** `framework/web/cache.blood`, `framework/web/cache_tests.blood`, `framework/vamp/cache.blood`, `framework/vamp/commands.blood`

1. Define get, put, fetch and delete with expiry. Supply a fake clock and memory store for tests. Add a migration for shared SQL entries and namespace generations with bounded cleanup. Register `vamp cache clear` to advance the current application's environment-specific cache generation.
2. Wrap an escaped public fragment after the visibility check. Scope keys by app, environment, generation, locale, format, template revision and all contributing data versions. Never cache session values or form tokens. Skip caching when dependencies are unknown.
3. Advance record and list versions transactionally with writes. Use S05 after commit for eviction. A late renderer must write under its original version. Expire scheduled content by its next visibility transition. On store failure render fresh content.

**Verify** Run `vamp cache clear --json` in the fixture. Check that a second app and environment retain entries. Run `vamp test` with two workers, a rolled-back edit, a late fill after unpublish, a template change, an expired entry and an unavailable store. The draft must disappear from both reader routes.

**Stop** Defer personalized [fragments](https://guides.rubyonrails.org/caching_with_rails.html) until every access dependency has a tested key.

## B11 Validate conditional GET and HEAD

- [x] [Public response validators](../framework/web/CONDITIONAL.md) passed weak tag, list, wildcard, precedence, HEAD, frame, locale and time-based visibility checks. Journal omits Last-Modified because it lacks a timestamp covering all representation changes.

**Requires** B10

**Files** `framework/web/conditional.blood`, `framework/web/conditional_tests.blood`, `framework/journal/test/posts_tests.blood`

1. Resolve routing, authorization and current visibility before evaluating validators. For public representations derive an ETag from the complete representation version, including time-dependent state. Send Last-Modified only when a reliable modification time exists.
2. Apply [HTTP conditional rules](https://www.rfc-editor.org/rfc/rfc9110.html#section-13.1.2). Check If-None-Match first using weak comparison, lists and wildcard. Evaluate If-Modified-Since only in its absence. Preserve applicable cache headers, ETag and Vary on a bodyless 304. Require revalidation on reader pages and disable storage for private responses.

**Verify** Run `blood test web/conditional_tests.blood` and `blood test journal/test/posts_tests.blood` from `framework/`. Fetch a published post, replay its ETag for a 304, edit for a 200 and withdraw for a 404 even with the old tag. Test HEAD, conflicting validators, locale changes and scheduled publication.

**Stop** If version coverage is uncertain, omit validators and serve the current authorized response.
