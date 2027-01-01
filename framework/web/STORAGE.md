# Private attachments

Install from an application root. Preview returns the exact migration numbers,
registration edits and focused test for an agent to inspect.

```sh
vamp generate storage --dry-run --json
vamp generate storage
vamp db migrate
vamp test test/storage_tests.blood
```

The installer adds the application queue if needed and a single storage migration.
It registers `PurgeBlob` and a private `GET /attachments/{id}` route.
New applications ignore `storage/` and releases omit its contents. Existing
applications should ignore that directory before the first write. Provision
the application root and storage directory as private, trusted local paths.
The disk provider creates new directories with mode 0700 and objects with
mode 0600. Its root must never point into the public tree. Back up private
objects with their database and use a persistent volume across releases.

## Upload and link

1. Authenticate the request and authorize the owner and slot from application
   policy. Enforce the request size limit before buffering. Construct a
   `vamp_web.Upload` with display filename, content type and bytes.
2. Provide `vamp_server.BlobStorage.Disk(STORAGE_ROOT)` and system filesystem,
   randomness and database services. Call `vamp_server.stage_blob(file, now)`
   with Unix seconds. The maximum is 8 MiB. UTF-8 text rejects NUL. PNG
   requires the signature and IHDR prefix. JPEG, WebP and still AVIF require matching container headers. AVIF dimensions include the primary item’s crop and rotation. Animated uploads also require bounded frames inside the declared canvas. Opaque bytes remain opaque.
   These checks never authorize rendering or execution.
3. Keep the returned `StagedBlob` inside trusted application code. Its opaque
   key proves possession of the staged bytes. In the owner's write transaction
   call `vamp_server.attach_blob(tx, staged, owner_id, "avatar", false)`.
   Use `true` for a collection. Slot cardinality stays fixed. Granting another
   owner a link requires a separate authorization decision.
4. A rollback leaves the object staged. Schedule
   `vamp_server.reclaim_blobs(now, grace_seconds)` periodically, choosing a
   grace period longer than a normal upload and transaction. Each call queues
   up to 50 abandoned objects. Repeat while a full batch is returned.

## Keep an upload through form errors

Freeze `vamp_web.upload_schema()` in a new application migration after
the storage tables. Keep the existing purge worker. Use a private disk
directory controlled exclusively by the application, with an immutable
key for each upload. Enforce the byte limit before buffering the request.

1. Choose the target and limits in application code. For example, issue
   `vamp_server.reserve_upload(handle, plan, now)` for a
   `vamp_web.UploadPlan` with `owner: 7`, `slot: "notes"`,
   `filename: "notes.txt"`, `content_type: "text/plain"`,
   `limit: 65536` and `ttl: 300`. The maximum lifetime is 900 seconds.
   Bind the returned token to the private form. Keep it out of URLs and
   logs. Never accept an owner or storage key from the form.
2. Call `vamp_server.transfer_upload(handle, token, file, now)` once.
   The server checks the actor, target, type and limit, records the digest
   and releases its database lock before sending bytes to the provider.
3. On each form attempt, call `vamp_server.verify_upload(handle, token, now)`
   outside the database transaction. This reads the stored object and
   checks its size, type and digest. Only the server keeps the resulting
   `UploadVersion`. A form validation error can return the same token.
4. In the short application write transaction, call
   `vamp_server.claim_upload(tx, handle, version, owner, slot, now)` with
   a fresh timestamp. Propagate failures. The claim rechecks access, the
   reservation and its deadline. A retry before expiry returns the same
   attachment target. A rollback leaves the original object staged.
5. Run `vamp_server.expire_uploads(now)` periodically. Each call queues up
   to 50 expired, unclaimed blobs. In-flight transfers have up to 900
   additional seconds before reclamation. The queue retries failed deletes.

Call `stage_blob` and `transfer_upload` outside any caller-owned transaction.
Both release the writer during transfer. The disk and memory providers
refuse overwrites. Keep other writers out of the storage directory.
The framework issues no direct-to-bucket grant. The pinned `vamp_s3`
connector supports conditional creation but lacks provider-enforced
upload grants and version-specific reads.

Run `blood test --engine native test/staged_upload_tests.blood` from
`framework/`. The connector trial uses a disposable in-process object
store and an HTTP stub. A real S3-compatible service remains unverified.

## Private reads and removal

Downloads start closed. In `config/storage.blood` configure the trusted host.
In `config/routes/attachments.blood` replace disabled session, identity and
policy providers with the application's reviewed implementations. Denied
and absent objects share a private non-cacheable 404. Successful reads use
a forced attachment, a generic type and no content sniffing.

Call `vamp_server.detach_blob(tx, owner_id, slot, id, mut pending)` in the
authorized write. Dispatch pending notifications only after commit. Other
links keep the object readable. The last link marks it deleting and queues
a purge in the same transaction. Run `vamp jobs work --queue default`.
Interrupted deletes retain their tombstone and retry safely. The memory
provider follows the same contract in tests. No remote object store is
enabled.
