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
