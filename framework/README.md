# Vampiric Web for Blood

[Build a Jamstack site with Hemocortex and Studio](JAMSTACK.md) · [Choose a static site, a Web server or an API](APPLICATIONS.md)

Use Blood 0.0.30 and Clang 16 or later. Work from this directory. You can [build Night Journal](#build-night-journal) directly with Blood. The workspace pin and package lock travel with the checkout.

Use [Vamp CLI 0.0.25](https://vampiric.dev/cli/#install) with this checkout. For integration tests, set `VAMP_CLI` to the absolute path of a matching [local build](https://github.com/VampiricHQ/cli#build-from-source). Verify it with `"$VAMP_CLI" version`. See the [ownership guide](../roadmap/ARCHITECTURE.md) for cross-repository checks.

Coming from Rails? Start with `vamp docs rails` and the generated app's README.
Use `vamp add permissions --dry-run` to preview an extension. See the
[extension catalog](../extensions/README.md), [staff authentication and admin example](../examples/staff/README.md),
[membership example](../examples/memberships/README.md), [matched SQLite API comparison](../bench/migration/README.md)
and [SQLite contention benchmark](../bench/sqlite/README.md).
Use `vamp docs toolkit` for the development loop and
[popular Rails gems](../extensions/ECOSYSTEM.md) to find existing equivalents.

- `web/` provides the framework library `vamp_web`.
- [Page metadata and audits](web/SEO.md) shows how to set titles, descriptions and social cards from public records and check the resulting HTML.
- [Static site generation](web/STATIC.md) plans canonical pages from named GET routes and renders a deployable `dist/` with Vamp CLI.
- [Mixed releases](APPLICATIONS.md#add-the-preview-to-a-public-only-app) keep the public archive on disk while serving previews and optional article details from the same app.
- [Optional islands](web/ISLANDS.md) let a page request its own Wasm controls. [Development reload](browser/DEVELOPMENT.md) keeps a compatible public search field in a local Chromium session.
- `server/` provides the server runtime. [Night Journal](journal/) uses both packages.
- [`live/`](live/README.md) provides authorized, read-only live pages for ordinary browsers.
- `test/` provides `vamp_test`, an independent harness with fictional Night Journal fixtures. It never imports the application.

Run `blood check`, `blood lint`, `blood test --list` and `blood test`. Use `blood test --engine native` for native coverage.

Several integration cases compile fresh applications. On a shared host use
`BLOOD_JOBS=2 blood test` to limit simultaneous test work. The CLI also passes
a positive `BLOOD_JOBS` to Blood. Cold checks, lint, native builds and test runs have a ten-minute deadline.
App commands and test listings retain the two-minute limit. Frozen CI steps have at least five minutes.

The browser, Wasm and PostgreSQL checks need extra tools. The [keyboard test](test/browser/README.md) drives Chromium with scripts disabled. The [Wasm probe](probes/wasm/README.md) compares the shared title rule in native Blood and Wasmtime. The ordinary suite reports each disabled check as skipped.

## Check generated applications

The [application examples](../examples/README.md) pair each project with its trial. Check the guide for the required CLI build, cached dependencies and browser flags. In particular, the [Image lifecycle trial](../extensions/README.md#upgrade-or-remove-image) needs a development CLI with `extension upgrade`. The trial skips with the published 0.0.19 CLI.

Run these native suites from the framework root. They use the installed
`vamp` on `PATH`. To test a particular build, set
`VAMP_CLI=/absolute/path/to/vamp`. Each suite removes the app it creates.

The generated desktop tests and [connected mobile readers](probes/connected/MOBILE.md) compile Blood UI. If Blood
refuses a Clang header outside the external package root, check
`clang -print-resource-dir`. On Linux with a user-installed Clang ahead of
the distribution compiler, run the tests with the pinned Blood directory
and the distribution tools first on `PATH`. For example, with a standard
Blood installation and Clang under `/usr/bin`, use

```sh
PATH="$HOME/.blood/toolchains/v0.0.30:/usr/bin:$PATH" blood test --frozen --engine native test/native_reader_tests.blood test/mobile_reader_tests.blood
```

```sh
blood test --engine native test/acceptance_tests.blood
blood test --engine native test/api_smoke_tests.blood
blood test --engine native test/ci_smoke_tests.blood
blood test --engine native test/impact_smoke_tests.blood
```

The [API test](test/api_smoke_tests.blood) generates an API-only app, checks
its public schema and starts a two-worker server. It verifies the exact
JSON for list, detail, hidden draft and invalid pagination requests.

The [journal acceptance test](test/acceptance_tests.blood) previews the scaffold,
applies it, prepares a test database, tests the private defaults and opts into
publication. It checks real requests across a restart with the same reader
assertions used by the handwritten journal. Two intentional defects must be
detected before the test can pass.

The [independent Page app](test/ci_smoke_tests.blood) has its own active flag
and no Post model. It runs `vamp ci --parallel 2 --json` and checks that one
and two test workers report the same injected failure. The [Git fixture](test/impact_smoke_tests.blood)
checks that the focused and full test runs both detect a broken detail lookup.
See [the CLI guide](https://vampiric.dev/docs/cli/#test) for focused test selection and CI output.

## Check a versioned write client

The [compatibility suite](test/api_compatibility_tests.blood) exercises the
session-protected JSON scaffold. Run `blood test --frozen --engine native
test/api_compatibility_tests.blood` here. To exercise the generated writer
too, set `VAMP_CLI` to a matching source build and run the
[owned scaffold test](test/crud_smoke_tests.blood).

Decode the output of `vamp api schema` as `vamp_web.ApiSchema`. Store the
JSON from `schema.write_contract()?` alongside the client at release time.
The contract keeps the route version in each path, the body allowlist and
required inputs in `params`, and the returned fields and failures separate.
It contains header names only. Keep session material out of the file.

```blood
let client = std.json.decode<vamp_web.WriteContract>(frozen)?
let proposed = schema.write_contract()?
proposed.check_client(client)?
```

A break identifies the affected method, path and field. An older client can
ignore an extra response property. To rename a required property, keep the old
URL available and introduce a new version. The checker supports owned writes
at `/api/vN/resource` and `/api/vN/resource/{id}`. Custom routes can still
export the ordinary schema. Only the session fixture enables writes.

The [transport](server/api.blood) makes a single call. Use a trusted HTTPS
origin or local loopback. Treat `Uncertain` as a possible commit and check
server state before deciding what to do. A stale revision requires a fresh
read. The loopback tests use the HTTP router and framing in memory.

## Test a scheduled announcement

Run `blood test --frozen --engine native test/app_helper_tests.blood`
with `VAMP_CLI` set to the matching local CLI executable. The [suite](test/app_helper_tests.blood)
uses independent test clocks and cookie jars, generates an Announcement
mailer and starts two copies of a disposable app on loopback. Chromium
and ChromeDriver are needed for the keyboard check. The [browser
fixture](test/fixtures/announcement/host.blood.in) is copied only into
the temporary project. All recipients use reserved addresses.

Start each example with its own `vamp_web.TestApp.new(unix_seconds)?`.
Call `schedule` with the application's job registry, advance time explicitly,
then `drain(queue, limit)` to take at most 100 eligible jobs in due-time and
insertion order. The fixture holds up to 1,024 pending jobs. It deduplicates
pending keys. The test owns each drained job and checks its outcome against
the local recording mailbox. Exercise durable retries and lease expiry
separately with the [real queue](web/JOBS.md).

`TestBrowser` handles the framework's single root session cookie for one
origin. Use `assert_redirect` with the raw response headers and
`assert_field_error` with the generated form markup. These helpers check
server responses. Use the keyboard journey for browser focus and refresh.

## Build Night Journal

```sh
blood build journal.main -o ./journal-app
./journal-app
```

With no arguments the journal prints its name and framework version. Git ignores the local binary.

## Run Night Journal on loopback

Build `journal-app` as above. Start in `framework/` and use the app directory so the journal can preload its [local stylesheet](journal/STYLING.md). These are internal journal commands. Use fictional data.

```sh
cd journal
db=$(mktemp -d)/journal.sqlite3
../journal-app db migrate --database "$db"
../journal-app server --database "$db" --port 0 --editor
```

Migrate explicitly. A second run reports `{"applied":0}`. Server startup refuses a missing database or an out-of-date migration ledger. Port 0 asks the OS for a free port. After binding, the journal prints one line such as `{"event":"ready","port":43210}` on stdout. Diagnostics go to stderr.

Use the reported port at `http://127.0.0.1:43210/posts`. The local editor at `/editor/posts/new` is available only with `--editor`. Ctrl-C or SIGTERM stops accepting requests and allows up to five seconds for active requests to drain. Restart with the same `"$db"` to keep posts.

From `framework/`, run `blood test --engine native test/journal_smoke_tests.blood` for the complete save, restart, publish and withdraw sequence on a temporary database.

## Compare the two hand-built resources

Open `/posts` or `/pages` in a running journal. With `--editor`, add a post at `/editor/posts/new` or a page at `/editor/pages/new`. Both forms require a title and retain rejected text. **Saving a page makes it public immediately.** Saving a post keeps it private until the editor publishes it.

| Surface | Post | Page |
| --- | --- | --- |
| Reader GET | `/posts`, `/posts/{id}` | `/pages`, `/pages/{id}` |
| Editor GET | `/editor/posts/new`, `/editor/posts/{id}/edit` | `/editor/pages/new`, `/editor/pages/{id}/edit` |
| Save POST | `/editor/posts`, `/editor/posts/{id}` | `/editor/pages`, `/editor/pages/{id}` |
| Transition POST | `/editor/posts/{id}/publish`, `/editor/posts/{id}/withdraw` | `/editor/pages/{id}/archive` |
| Reader query | `visible_posts(id: Option<i64>) -> Vec<Post>` | `visible_pages(id: Option<i64>) -> Vec<Page>` |
| Save | `save_draft(id: Option<i64>, draft: Draft) -> Post` | `save_page(id: Option<i64>, input: PageInput) -> Page` |
| Transition | `publish_post(id: i64) -> Post`, `withdraw_post(id: i64) -> Post` | `archive_page(id: i64) -> Page` |

All model operations need `sql.Db` and may return `sql.Error`. Save operations also report `DraftError.BlankTitle` or `PageError.BlankTitle`. Archiving needs `std.sys.Clock` and stores UTC nanoseconds. The editor loads drafts with `post_for_editor(id: i64) -> Post`. Archived pages no longer open in the editor.

For future template tests, compare the [routes](journal/config/routes.blood), [editor checks](journal/app/actions/editor.blood) and [shared HTML](journal/app/pages/journal.blood). Both resources use a bound optional ID, typed row decoding, the same form limits and an escaped error beside the rejected field. Names, keys, typed inputs and route registrations vary predictably. Keep the publication predicate in [Post](journal/app/data/post.blood) and the archive predicate in [Page](journal/app/data/page.blood). A generator cannot infer either rule from column types.

Run `blood test journal/test/pages_tests.blood journal/test/posts_tests.blood` for both route sets and `blood test journal/test/migrations_tests.blood` for the on-disk upgrade from the first version.

## Database adapter checks

Journal uses SQLite for ordinary paths. An explicit `--database /private/dev.pg.json`
selects an existing development PostgreSQL database on IPv4 loopback. Supply
the port, user, password and database as JSON fields in a private file outside
the repository. Use this path with `vamp db prepare` and `vamp server` from
`journal/`. The file path is safe to log only if it does not include secrets.
The CLI never needs a password argument. Register a single configuration file
per database so concurrent local migrations share the same lock.

PostgreSQL uses a bounded web pool with four slots and a 500 ms checkout wait.
The configuration reserves two additional slots for jobs and one for polling.
The optional `web`, `checkout_ms`, `jobs` and `polling` fields override those
defaults. The combined slot budget cannot exceed 12. These reservations do
not start background workers. Connection establishment times out after three
seconds. The local driver uses SCRAM without TLS. Its cryptography is unaudited.
Use only fictional data and disposable development credentials.

The generator keeps SQLite in the default migration registry. It also emits
a companion such as `create_pg_posts_001()` with the same version and name
for explicit PostgreSQL registries. Journal demonstrates selection at boot.
Always run each registry against its own adapter and database.

| Contract | SQLite memory | SQLite file | PostgreSQL loopback |
| --- | --- | --- | --- |
| Fresh schema, replay, generated IDs and bound values | Passed | Passed | Passed |
| Unique and foreign key failures | Passed | Passed | Passed |
| Query budget and nested rollback | Passed | Passed | Passed |
| Journal reader visibility after commit | Passed | Passed | Passed |
| [Last seat, lost response and confirmation job](web/JOBS.md#recover-a-reservation-after-a-lost-response) | Requires two connections | Passed | Passed |
| Checkout timeout and server restart | No pool | No pool | Passed |

The ordinary suite skips live cases. To run them, put matching PostgreSQL
`initdb`, `pg_ctl` and `createdb` executables on PATH. Run these commands as a
non-root user from `framework/`. The tests own their directories, ports and
credentials. They ignore ambient database settings and never stop an existing
server.

```sh
blood test web/database_tests.blood
VAMP_TEST_PG=1 blood test --engine native test/pg_fixture_tests.blood
VAMP_TEST_PG=1 blood test --engine native web/database_pg_tests.blood
VAMP_TEST_PG=1 blood test --engine native journal/test/adapter_tests.blood
VAMP_TEST_PG=1 blood test --engine native test/journal_pg_tests.blood
VAMP_TEST_PG=1 blood test --engine native test/reservation_tests.blood
VAMP_TEST_PG=1 blood test --engine native test/scoped_report_tests.blood
VAMP_TEST_PG=1 blood test --engine native test/schema_rollout_tests.blood
```

Each opted-in test must execute. Missing tools, startup failure or a skipped
live case means the adapter has not been verified on that machine.

### Batch a customer report

The [report fixture](test/scoped_report_tests.blood) accepts one declared
minimum total and an optional forward cursor. It scopes customers by the
authenticated tenant and viewer, filters child rows inside their joins and
counts distinct purchases. A customer with no visible order stays in the
report with a zero total.

Order by opening date and the **entire** customer key, shop then customer
ID. Pass the normalized filters, order and viewer scope to
[`report_position` and `report_resume`](web/keys.blood). The scope digest
detects accidental cursor reuse. The query still checks access on every
batch. The fixture pins `vamp_filters` and `vamp_pagination` as test-only
dependencies and bounds the export by both batch size and total rows.

Each statement sees its own database snapshot. A customer moved across a
cursor between statements may be skipped or repeated. For an export
that must reflect a single instant, read from a consistent snapshot or
materialize the authorized rows first.

### Rehearse a PostgreSQL rollout

Use `selection.endpoint(.Schema)` to choose the named writer, open its pool
and call [`vamp_server.postgres_schema`](server/postgres_schema.blood) with
the selection and endpoint. Repeat against an empty disposable database
after applying the same migration registry. Compare `vamp_web.schema_text`
byte for byte and use `vamp_web.schema_difference` to name the first drift.
Treat the snapshot as data. Only the application registry supplies migrations.

The PostgreSQL 18.7 fixture uses ordinary tables in `public`. Its format 2
receipt captures the ledger and ordered catalog definitions in one
repeatable-read transaction. It includes default expressions, constraints,
indexes and sequence definitions. Row values and sequence counters stay
out. Compare on matching server versions. Extra application schemas,
views, custom types, triggers and other unsupported objects stop the
comparison. Privileges and deployment settings are outside this structural
check. The SQLite format and CLI commands remain unchanged.

The [release rehearsal](test/schema_rollout_tests.blood) adds a nullable
heading while the old writer still edits titles. A compatible writer
updates both columns. The backfill scans two positive IDs per transaction,
checks the revision before copying and commits progress with the changes.
After retiring the old writer, a second pass reconciles earlier edits.
The final migration refuses any registered old writer or unequal pair
before making the heading required and removing the title. Production
releases need their own writer drain and lock budget.

## Opt into protected fields

`vamp_web.FieldProtection` defaults to `Disabled`. Selecting a field is an application decision. Use `encrypt_field("memberships/4/7", "private_note", value)` and persist `field.version()` alongside `field.stored()`. Only call `field.reveal(identity, purpose)` after authorization. Keep the full stable identity, including tenant and every key part, and purpose identical on both paths. A changed context, invalid authenticator, unavailable key or missing provider fails the operation. Use `field.redacted()` in diagnostics. Keep the opaque field and its revealed value out of display, JSON, fixtures, forms, queries, job payloads, traces and logs.

The optional `providers/sodium` Blood package links [libsodium's XChaCha20-Poly1305 implementation](https://doc.libsodium.org/secret-key_cryptography/aead/chacha20-poly1305/xchacha20-poly1305_construction). It uses the combined format with a new 24-byte random nonce prepended to each ciphertext and authenticates the key version, record identity and purpose. Run the isolated native test with a host installation of libsodium and its linker files.

```sh
blood test --engine native web/encrypted_field_tests.blood journal/test/encrypted_field_tests.blood
VAMP_TEST_SODIUM=1 blood test --engine native test/encrypted_provider_tests.blood
```

To opt in, add this package as an application workspace member with `vamp_web` available. Grant the direct `vamp_sodium` dependency `caps: [.Fs, .Random]` and `allow_ffi: true`. Relock using Blood 0.0.30. At the application boundary provide `std.sys.SystemFs`, `std.sys.Random.Live` and `vamp_sodium.Sodium`, then `vamp_sodium.LocalFields(directory, active_version)` inside that scope. The default framework workspace and generated apps have no sodium grant. Supply a trusted absolute directory outside the checkout and releases. Provision independent 32-byte binary keys as `1.key`, `2.key` and so on using your approved secrets system. Limit access to the service account. Keep prior versions available until all data and retained backups can be recovered. Review [key lifecycle and access controls](https://cheatsheetseries.owasp.org/cheatsheets/Key_Management_Cheat_Sheet.html) before deployment. The local adapter reads a file per operation and does not promise locked memory or secure erasure.

For existing rows, ship nullable encrypted and key-version columns and a persisted checkpoint first. The example in `journal/test/encrypted_field_tests.blood` demonstrates a `FieldArchive` adapter over SQLite. Use `protect_batch(limit)` with 1 to 100 records per call. Compare the source revision and previous checkpoint, write only an empty destination, read it back, verify against the source and advance the checkpoint within one transaction per record. Stop on conflicts, reload the checkpoint and resume. Coordinate concurrent writers so no legacy-only writes occur behind that checkpoint. Check coverage before switching readers. Plaintext removal requires a separate reviewed migration.
## Build the same Linux server for two CPUs

From a generated app on Linux, choose a new package version for each release.
Use the same source files and frozen lockfile for both builds. Blood 0.0.30,
LLVM inspection tools and a suitable GNU linker and sysroot for each target
must already be installed. A local cross compiler can be selected with
`BLOOD_CC` or through the toolchain on PATH.

```console
vamp doctor --target linux-x64 --json
vamp doctor --target linux-arm64 --json
vamp build --release --target linux-x64 --json
vamp build --release --target linux-arm64 --json
```

Each target has its own build slot and staging directory. The published
directories are `tmp/releases/VERSION/linux-x64/` and
`tmp/releases/VERSION/linux-arm64/`. Copy one complete directory for the
matching machine. The source revision is a deterministic digest of the staged
Blood source and lockfile. It includes vendored framework code and local edits.
Both manifests must agree on that digest, dependency lock, application version,
schema and immutable assets. A digest-checked read-only asset pool uses local
hard links. No symlink into the application tree is required after relocation.

`release.json` records the binary digest, CPU and generic tuning profile, ABI, GNU loader, imported
libraries and highest required glibc symbol version. The build inspects the
ELF header and runtime dependencies before publishing. Keep the existing x64
container recipe for x64 only. Unavailable linkers or a mismatched sibling
manifest leave existing bundles in place. Fix the indicated target and retry,
or increment the package version for changed inputs.

**Build and execution are separate.** The manifest reports `built` and
`execution: unverified`. On the destination host, run the binary's
`db migrate --database /private/path.sqlite3` explicitly before starting its
server. Rehearse both public readers, health and readiness, a missing database,
the fingerprinted stylesheet and a graceful restart. Save the runtime result
separately with the exact binary digest.

The local cross-target test uses Linux x64 and an emulated GNU/Linux arm64
guest. With the arm64 cross toolchain configured on PATH, an absolute arm64
sysroot in `VAMP_TEST_ARM64_SYSROOT` and `/usr/bin/qemu-aarch64-static`
available, run `blood test --engine native test/target_release_tests.blood`
from `framework/`. Each server runs from its own relocated bundle with an
empty tool search path and a private database. Emulation leaves physical
arm64 host verification outstanding. No remote deployment is performed.

The local rehearsal uses Blood 0.0.30 with `BLOOD_CPU=generic`, Clang 23,
glibc 2.44 for both architectures and QEMU user mode 11.1.3. The manifest
records symbol requirements from each linked executable, which can be lower
than the build system's installed glibc version.
