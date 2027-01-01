# Rehearse a rollback on Linux x64

Run the test from `framework/` with Blood 0.0.30, a local Docker daemon,
a working native linker and room for two temporary images. It creates a
fictional application in a private directory. Never mount an existing database.
The native release test and the container exercise are separate results.

```sh
blood test --engine native test/release_smoke_tests.blood
blood test --engine native test/container_recipe_tests.blood
docker image inspect docker.io/library/ubuntu:26.04@sha256:59ece4bf6b7ecc5850550e13c2703fd252715fa4b0108bddb402651f68274c4c
VAMP_TEST_CONTAINER=1 blood test --engine native --show-output test/container_smoke_tests.blood
```

If the base image is absent, preload that exact digest on a machine with access
to the registry before the rehearsal. The harness never pulls it. Without the
opt-in the container test reports a skip. A missing daemon, image or privilege
with the opt-in enabled is a setup failure.

## Read the stage results

1. Build two releases from one scaffold with the same schema and distinct
   reader pages. Verify each manifest digest and materialize the typed image
   recipe. It allows the pinned base, fixed runtime libraries, UID 65532,
   a read-only root and an external writable data directory.
2. Run the first artifact's database migration and seed explicitly, close
   the writer, reject an outstanding WAL and hash an independent offline copy.
   The test grants the container user access only to the disposable mount
   below a private temporary root. Never use those test permissions for real data.
3. Start A without external networking or published ports. Run the native
   Blood probe inside the container to read liveness, readiness, both reader
   routes and a fingerprinted asset. Begin a delayed request. Wait for a second
   worker to confirm admission before sending SIGTERM. Require the delayed
   response and a zero exit within the drain deadline.
4. Start B with the same data. Confirm the new page marker and original post.
   A test-only POST in B trips readiness using the application's own database
   connection. Require 503 on readiness while liveness remains 200. Stop B and
   start A against the same schema. Confirm the old page and migration status.
   Neither the delay nor the failure route ships in generated apps.
5. Damage the migration checksum on a separate offline copy. The old artifact
   must refuse startup. Stop rollback here. Preserve the affected data and
   inspect the migration history. Never edit a real checksum to force startup.

## Restore to a fresh path

Stop all writers first. Use a separately verified, compatible backup made with
a closed database or an appropriate SQLite backup tool. Copying the main file
alone while a WAL is live can lose committed changes. Check the backup digest
against its original record, copy it to a **new** data directory, verify the copy
again and select the matching artifact. Confirm `db status`, then start the
application there and repeat the liveness, readiness, data and asset checks.
A restore can lose changes after the backup. Retain the original volume for
reconciliation. The test removes its named containers, temporary image tags
and temporary directory on exit. It never prunes unrelated Docker resources.

## Limits

This exercise covers a local restart. It does not authorize a live deployment.
[Blood's HTTP package warning](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/http/README.md)
describes pre-alpha code and unaudited TLS and cryptography. Include WebSocket
handshakes in an independent runtime and cryptography review. Require supported
drivers, packaging, backup tooling and operational review before public use.
