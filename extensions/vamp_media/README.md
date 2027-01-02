# Resumable private image uploads

[Install `vamp_media` v0.0.1](https://vampiric.dev/ecosystem/media/) with `vamp add media` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This Blood 0.0.30 companion uses `vamp_s3` v0.0.1 for conditional
object writes and `vamp_image` v0.0.8 for private responsive markup. It
has no setup actions. The [Web consumer](../../framework/test/fixtures/media/consumer_tests.blood.in)
shows how to use the existing upload, attachment and variant APIs with
a disposable private disk store.

Copy `media.blood` and `package.blood` to a workspace member such as
`vendor/vamp_media`. Add the member and the HTTP grants in
[workspace.blood](workspace.blood), then refresh the app lock with
`blood pkg lock`. Declare the app dependency with the adapter grants.

```blood
Dep { name: "vamp_media", caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler] }
```

## Keep the upload identity stable

1. Authenticate the actor, check membership and authorize the slot.
   Reserve an upload with `vamp_server.reserve_upload`. Persist its
   token, tenant, actor, original byte count, whole-file SHA-256 digest
   and Unix expiry together. Keep the Web deadline and the media
   deadline identical. Never accept a replacement declaration on retry.
2. Construct `Plan.new` from that server record. Resolve the current
   scope again before each operation. Use a private `Parts` provider
   with conditional creation. `vamp_media.S3(config, keys)` stores
   separate private objects through the pinned S3 connector. The app
   supplies the credentials, clock and HTTP client.
3. Call `send` with a zero-based index. The limit is 16 parts of
   256 KiB each. Only the last may be shorter. `missing` reads bounded
   objects to list absent indexes. Repeated writes must match the
   existing bytes. Discard a conflicting upload and start a fresh
   reservation.
4. Call `complete` outside a write transaction. It verifies every part,
   assembles at most 4 MiB and checks the complete digest. Its result
   remains quarantined. Keep the moderation decision in trusted app
   state for the exact reservation, current membership and digest.
   Supply that rule through `Review`. Release only approved bytes.
5. Use `transfer_upload` and `verify_upload` before taking the app's
   write lock. Clear parts only after verification. A retry after
   staging verifies the same Web token again. Confirm approval in the
   attachment transaction and propagate errors so a failed replacement
   restores the old link. Dispatch pending purges after commit.
6. Schedule `Plan.expire` for unfinished parts and Web's upload expiry
   and purge jobs for abandoned originals. Stop accepting parts at the
   deadline. Coordinate cleanup with in-flight writes and repeat cleanup
   after their maximum duration. Retain the app's declaration until
   all parts are gone.

## Show private sizes

Run the [bounded worker](../../framework/web/VARIANTS.md) outside request
handlers. Check permission and the current attachment on each named
variant request. Pass the original dimensions, display orientation,
alt text and layout sizes to `picture` when both `thumbnail` and
`preview` are ready. Keep originals and derivatives out of public
asset directories. Return private, non-cacheable responses.

## Verify locally

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen`
and `blood test --frozen --engine native` here for the signed HTTP stub
and package checks. No real S3 account or hosted bucket is involved.

With Blood 0.0.30 first on PATH, cached package pins, Linux
`/usr/bin/prlimit`, Chromium and ChromeDriver, run the following from
`framework/`.

```sh
VAMP_TEST_BROWSER=1 blood test --engine native --frozen test/media_adapter_tests.blood
```

The disk trial uses genuine PNG data, SQLite, a second writer with a
20 ms busy budget, and an isolated PNG [worker](../../framework/test/fixtures/media/replica.blood.in).
The [browser trial](../../framework/test/media_adapter_tests.blood)
serves the resulting private bytes behind a temporary session grant.
It verifies the actual request and decoded image in separate 390 px
and 1,280 px profiles and checks access again after revocation. The
tests exercise PNG only. No production storage, moderation service or
external image host is configured.
