# Private image previews

Run `vamp generate storage`, then `vamp generate variants --dry-run --json`.
Review the additive migration, job registration and `config/variants.blood`.
Run `vamp generate variants`, `vamp db migrate` and
`vamp test test/variants_tests.blood`. Repeating the generator leaves matching
files unchanged. Remove an untouched, pending installation with
`vamp destroy variants BlobVariant --dry-run` before removing storage.

## Attach form uploads to a record

Web 0.0.18 and `vamp add image` provide a
[working form and action](https://github.com/VampiricHQ/vamp_image/blob/main/examples/record_images.blood.in).
Declare the file control with `vamp_image.Field { slot: "cover" }`. Use
`many: true` to append a gallery. Set the HTML POST endpoint's
`image_field` to that slot and use `image_file(field)` in a multipart
form with the session's hidden `token`. A request supports one named
file control, up to 16 files sharing 4 MiB and a separate 64 KiB for
text and framing. Ordinary routes retain their existing limits.

`image_request` checks the configured host, origin, session, token and
write policy. Load the parent with the returned owner as a bound predicate.
Construct `vamp_web.ImageRecord` with that owner, a stable application
type and a positive database ID. Check the owner again in the parent write.
Never trust an owner, type, slot or blob ID from the form.

Call `stage_images` before the write, then `save_record_images` in the
parent transaction. A blank control leaves the field alone. The association,
replacement, purge request and both variant jobs commit with the parent.
Dispatch the returned pending changes after commit. Rollback leaves the
prior image intact. Schedule `vamp_server.reclaim_blobs` with a grace
period longer than an in-flight upload to clean up unlinked originals.

Read the authorized parent's images with
`vamp_server.record_images(image_binding(row, field))`. Render each
with `record_image(image, alt, sizes)` when both sizes are ready.
Use `vamp_server.remove_record_image` to remove one image or
`vamp_server.remove_record_images` inside a parent deletion.
The database cannot infer deletes for application-defined record types.

New variants migrations include `vamp_record_images`. For existing
applications use a new migration and merge the route changes following the
[upgrade instructions](https://github.com/VampiricHQ/vamp_image#upgrading-an-existing-variants-installation).

## Install a bounded processor

If `vamp help add` lists `--setup`, accept the [local setup](../../extensions/README.md#local-setup)
prompt after `vamp add image` or run `vamp add image --setup` later. This prepares
`app/images/`, `tmp/bin/` and `storage/`. Otherwise create the directories yourself
and keep private storage accessible only to the application owner.

With Vamp CLI 0.0.18 and `vamp add image`, build the generated worker with
`blood build APP.worker.main -o tmp/bin/vamp-variants` from the application
root. Replace APP with your application namespace. For an existing install,
drain queued jobs before changing processor versions and follow the
[extension upgrade guide](https://github.com/VampiricHQ/vamp_image#upgrading-a-png-only-app).
The worker emits JPEG at quality 82, lossless WebP and PNG. It applies all
eight EXIF orientations to pixels, including each frame of an animated WebP.
It removes the orientation tag. The server checks the MIME type, animation
status and frame count against the original before saving a variant.
Use the generated `attachment_image` helper to get the displayed dimensions.

For still AVIF install the libavif tools at `/usr/bin/avifdec` and
`/usr/bin/avifenc` on the worker host. The worker handles crop, rotation
and mirroring, resizes in Blood and encodes 8-bit AVIF at quality 60 with
lossless alpha. AVIF sequences are rejected. Existing workers need the
`resize_for_worker` entry point and `std.sys.Process` before accepting AVIF.

From the framework checkout, use the pinned Blood compiler and the separate
image package. Replace the absolute application path below. Keep the binary
operator-owned, executable and outside public assets.

```console
cd tools/variants
blood check
blood lint
blood test --engine native
blood build vamp_variants.main --frozen -o /absolute/app/tmp/bin/vamp-variants
```

This worker requires Linux and the system resource limiter at
`/usr/bin/prlimit`. The web process checks both direct paths without launching
the processor. A worker starts a fresh child with an empty environment, a fixed
preset and a private temporary input. No upload filename becomes a command
or a filesystem path.

| Limit | Value |
| --- | --- |
| Input | JPEG, PNG, WebP or still AVIF, 4 MiB, 1,048,576 canvas pixels, 1,024 chunks |
| Animated WebP | 64 frames, 16,777,216 canvas pixels across all frames |
| Child | 256 MiB address space, 4 CPU seconds, 5 seconds elapsed |
| Output | Same format as the upload, 1,100,000 bytes |
| Longest edge | 128 px for `thumbnail`, 512 px for `preview` |

Both presets preserve the aspect ratio, clamp the shortest edge to at least
one pixel and never upscale. Keep original downloads available when the
bounded processor is missing. The generated response reports
`VAMP_VARIANT_UNAVAILABLE` to an authorized caller.

## Wire the same policy as the original

Like private storage, downloads start disabled. Configure the trusted
`STORAGE_HOST` and supply the same session, identity, access policy and private
blob storage providers to both `attachment_download` and `attachment_variant`.
Provide `vamp_server.VariantAccess.Native(STORAGE_ROOT)` where filesystem and
randomness are available. Keep `vamp_server.VariantProcessor.Native` confined
to the jobs entry point. Start the default worker with `vamp jobs work`.
Web and worker processes need the same database, storage root and processor
installation.

To run the optional process test from the repository root, build the worker
at the fixture path. The test creates a private app beside that binary and
removes its input files and working directory on exit.

```sh
mkdir -p framework/tmp/variant-smoke/tmp/bin
(cd tools/variants && blood build vamp_variants.main --frozen -o ../../framework/tmp/variant-smoke/tmp/bin/vamp-variants)
(cd framework && blood test --engine native server/variants_tests.blood)
```

A GET to `/attachments/42/variants/thumbnail` returns a private 404 when the
actor cannot download the original. An authorized reader sees a 202 status
placeholder with Retry-After while processing, the resized image on success or a 415 for
an unsupported input. Every response disables shared storage. Unknown preset
strings never reach the worker.

The database serializes new requests by active source. The first request
reserves one object key and enqueues a single record job in the same
transaction. Decoding runs outside the transaction. Publication checks the job
lease and locks the active source again. Invalid output never becomes public.
Transient worker failures use the queue's bounded retry policy. Removing the
last attachment queues cleanup of all revisions, including unfinished writes.
Increase `vamp_web.VARIANT_VERSION` when a processing change requires a new
rendering. Keep storage reclamation enabled for older revisions.

## Reproduce locally

From `framework/` run `blood test web/variants_tests.blood` and
`blood test --engine native server/variants_tests.blood`. To exercise the real
Linux child too, place the built worker in
`framework/tmp/variant-smoke/tmp/bin/vamp-variants` and create an empty private
`framework/tmp/variant-smoke/storage/` before the server test. Remove this
disposable tree afterwards. The [generated application smoke test](https://github.com/VampiricHQ/cli/blob/main/variants_smoke_tests.blood)
lives in the Vamp CLI repository.
