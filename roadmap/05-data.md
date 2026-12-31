# Models, queries and database operations

Keep the editable rules in `app/models/`. Build on Blood's [SQL layers](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/README.md) and the existing migration registry. These are planned checks. Paths start at the repository root. Run Blood checks from `framework/`, and run `vamp` against a disposable generated app unless specified. Use fictional data. Repeat `blood check && blood test` after each card.

## D01 Share typed queries, validation and transactions

- [x] Verified [paging](../framework/journal/test/query_tests.blood), [transaction boundaries](../framework/journal/test/transaction_tests.blood), generated models and [a task counting 101 public rows](../framework/test/runner_smoke_tests.blood) alongside two hidden drafts.

**Requires** G06 S05

**Files** `framework/web/{model,query,transaction,model_tests,transaction_tests}.blood`, `framework/journal/app/models/{post,page}.blood`, `framework/vamp/templates/components/`

1. Run the hand-written Post and Page tests before extraction. Keep three types separate for stored rows, writable fields and field errors. Use `sql.Row` for decoding. Make normalization and validation callable without a database so forms can reuse them. Test presence, length and a cross-field rule.
2. Build typed query functions around `sql.where_all`, `sql.opt`, bound values, allowlisted sort fields and a capped page size with a stable key tie-breaker. Compose count, list and optional single-row lookup from the same scope. Preserve each model's reader predicate and G06's closed default. Keep raw SQL fragments out of request parameters.
3. Make the write sequence explicit in a named model function. Validate, enter `sql.tx_write`, run local pre-save checks, apply a bounded insert, update or delete, then collect typed results and pending events. Translate known constraint errors into field errors. Let unexpected storage failures roll back.
4. Wrap calls to database helpers in [`sql.InTx(tx.id())`](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/README.md#transactions). Use a separate database function for nested savepoints. Merge pending events only after a successful inner scope. Propagate broken savepoints. Dispatch S05 once after the outer commit releases locks. Report failed notifications separately from the committed write.
5. Update component templates with the proven common code. Keep hooks as ordinary typed functions in visible call order. Have a generated app run the same transaction and validation cases.

**Verify** Run `blood test web/model_tests.blood web/transaction_tests.blood journal/test/posts_tests.blood journal/test/pages_tests.blood`. Check stable paging, invalid sort, blank input, competing unique writes, an inner rollback and an outer rollback after inner success. No aborted transaction may notify readers. A successful commit emits once and its observer sees the new data.

**Stop** Avoid automatic retries of arbitrary write blocks. Blood can retry after an ambiguous commit. Keep irreversible work outside the transaction and use B01 for durable follow-up.

## D02 Generate associations and bound query counts

- [x] Verified [grouped loading](../framework/web/associations_tests.blood) for 0, 20 and 66 parents, [generator contracts](https://github.com/VampiricHQ/cli/blob/main/generate/association_tests.blood) and real Post, Comment, Profile, Tag and Tagging fixtures.

**Requires** D01

**Files** `framework/web/{associations,associations_tests}.blood`, `framework/vamp/generate/{spec,components,association_tests}.blood`, `framework/vamp/templates/components/`

1. Extend G01 with `post:references`. Resolve Post through existing registrations and the shared inflector. Require a known single key. Plan a typed `post_id`, an index and a foreign key restricting deletion by default. Opt into downstream deletes per relationship with `post:references:cascade`. Reject unresolved names or a duplicate `post_id` before writing.
2. Generate a child-to-parent lookup and a parent-to-children loader in the child module. Keep existing parent files untouched. Use both models' visibility scopes for relationship methods. Require explicit authorized predicates for the bulk loader. Restrict assignment of a new parent to an explicit authorized model operation.
3. Fetch a bounded parent page, collect distinct IDs and skip the child query on empty input. Bind one list per chunk within adapter limits. Order by parent and child key, group the sorted rows, then return groups in parent order including empty groups. Avoid implicit queries during rendering.
4. For one-to-one links add a unique foreign key. Exercise many-to-many through an explicit join model with a unique pair. Require a declared delete policy. Add a `sql.QueryBudget` test that fails when one lookup per parent sneaks back in.

**Verify** Run `vamp generate resource Post title:str`, `vamp generate resource Comment post:references body:str --dry-run --json`, then apply without preview. Run `vamp db migrate && vamp test`. In `blood test web/associations_tests.blood` expect two queries for 20 parents in a single chunk, one for an empty page and zero extra during rendering. Test an orphan, a hidden parent and a chunk boundary.

**Stop** Do not expose a parent by bypassing its visibility rule. Reject composite targets until D06.

## D03 Run one model suite on SQLite and PostgreSQL

- [x] Verified [adapter matrix](../framework/README.md), [isolated fixtures](../framework/test/pg_fixture_tests.blood), migration replay, readiness and live [HTTP reads](../framework/test/journal_pg_tests.blood) with PostgreSQL 18.7. Local development only.

**Requires** D02

**Files** `framework/web/{database,database_tests,database_pg_tests}.blood`, `framework/journal/config/app.blood`, `framework/journal/db/migrate/`, `framework/vamp/templates/components/`, `framework/test/{pg_fixture,pg_fixture_tests}.blood`, manifests, workspace grants, lock and `framework/README.md`

1. Add `sql.pg` in a consuming member with `blood pkg add sql.pg`. Review workspace grants and run `blood pkg lock`. Select the provider at app boot. Keep SQLite as the default. Use [`sql.pg.Open`](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/pg/README.md) with bounded pool size and checkout timeout. Budget web, job and S09 polling connections separately.
2. In the Blood test package write a shared fixture independent of app and library imports. Use [`test_deps` and `test_caps`](https://github.com/anomalyco/blood/blob/v0.0.24/docs/guide/packages.md) in web and journal. Start a temporary cluster with local `initdb` and `pg_ctl` via argument vectors. Bind only loopback, use a private data directory, an ephemeral credential and a fresh database. Pass connection details privately to the test and its child servers. Ignore ambient database settings. Wait for readiness, bound execution and close only the owned cluster in cleanup.
3. Keep adapter-specific DDL in migration functions. Preserve existing SQLite SQL bytes. Test generated keys, 64-bit integers, booleans, nullable values, bound text, foreign keys, unique conflicts and returning rows. Use a stable order for every comparison. Do not require identical SQL or lock behavior.
4. Exercise the same model and transaction scenarios against SQLite memory, SQLite file and PostgreSQL. Record an adapter matrix in the README covering schema creation, repeated migration, query limits, nested rollback, after-commit delivery, pool exhaustion and connection recovery. Report unsupported cases with the exact failing test.
5. Gate live tests on `VAMP_TEST_PG=1`. Offline runs must never dial PostgreSQL. Explicit PG checks must fail if a required tool is missing or no integration case ran. Once S09 lands, share one fixture across its two servers and run `VAMP_TEST_PG=1 blood test --engine native journal/test/events_pg_tests.blood`.

**Verify** Run `blood test web/database_tests.blood`, `VAMP_TEST_PG=1 blood test --engine native test/pg_fixture_tests.blood` and `VAMP_TEST_PG=1 blood test --engine native web/database_pg_tests.blood`. Start two fixtures concurrently and force one child failure. Assert isolated data, bounded pool waits, redacted diagnostics, correct exit statuses and complete cleanup.

**Stop** Use local fictional data only. [Blood's driver](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/pg/README.md) uses unaudited cryptography even for SCRAM without TLS. Do not claim production readiness or mark an unavailable adapter as passing.

## D04 Verify migration history and reproduce a schema

- [x] Verified [catalog and history checks](../framework/web/schema_tests.blood) and [a generated application](../framework/test/cli_smoke_tests.blood). Repeated dumps matched, clean replay loaded no rows, drift was detected and an edited snapshot or existing target was refused. PostgreSQL snapshot support remains disabled.

**Requires** D01 C04

**Files** `framework/web/{migrate,schema,schema_tests}.blood`, `framework/vamp/{commands,db,db_tests}.blood`, `framework/test/cli_smoke_tests.blood`, generated `db/schema.json`

1. Register `db verify`, `db schema dump` and `db schema load` in C01. Extend C04's ordered status check to compare the current schema with a clean replay of the same migration registry in an isolated scratch database. Report the first differing object or migration and its editable path.
2. Probe catalog support per adapter, starting with SQLite. Capture table names, ordered columns, types, nullability, defaults, primary keys, foreign keys and indexes. Sort by stable identities, preserve key order and exclude row data, environment paths and credentials. Refuse unsupported schema objects explicitly.
3. Dump the verified structure, adapter, format version and migration identities atomically to `db/schema.json`. A second dump with no changes must match byte for byte. Keep every migration in source control.
4. For the first load implementation validate the snapshot against the compiled registry and a clean replay before touching the target. Restrict to empty disposable databases and schema-only migrations. Rebuild via the checked registry and compare again. Let [`sql.migrate`](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/README.md#migrations) own its version history. Treat snapshot contents only as data.

**Verify** In a migrated app run `vamp db verify --json` and `vamp db schema dump` twice. In a clean copy without a database run `vamp db schema load`, `vamp db verify` and `vamp db migrate`. Expect no pending changes. Test drift, a missing version, edited snapshot, unsupported object and nonempty target with `blood test web/schema_tests.blood` and `blood test --engine native test/cli_smoke_tests.blood`.

**Stop** This first load path needs the original migrations and does not shortcut replay. Never certify a partial catalog, execute snapshot text or rewrite applied checksums. Require D03 parity tests before enabling the PostgreSQL path.

## D05 Route requests to named databases

- [x] All 24 focused checks passed, including [three PostgreSQL fixtures](../framework/web/databases_tests.blood) and the [native Journal round trip](../framework/test/cli_smoke_tests.blood). The Journal archive uses SQLite. The replica tests use an isolated database and read-only role.

**Requires** D03 D04

**Files** `framework/web/{databases,databases_tests}.blood`, `framework/vamp/db.blood`, `framework/journal/config/databases.blood`, `framework/journal/db/migrations.blood`, `framework/test/cli_smoke_tests.blood`

1. Declare named databases with a writer, optional replicas, optional shard ID, connection limits, migration registry and schema snapshot path. Default to `primary`. Keep credentials outside metadata. Reject unknown names and conflicting options before opening a connection.
2. Pass one typed selection into a request or job. Pin transactions, authorization decisions and reads following a write to the writer. Permit an explicitly stale-tolerant read on a replica with database-enforced read-only privileges. A wrapper alone cannot enforce that restriction.
3. Extend C04 and D04 with `--db NAME`. Keep C03's `--database PATH` distinct. Resolve the target once and report the name in every result. Give each writer its own migration lock and version history. Refuse schema operations on replicas.

**Verify** Run `blood test --engine native test/cli_smoke_tests.blood` and `VAMP_TEST_PG=1 blood test --engine native web/databases_tests.blood` with independent D03 fixtures. Run `vamp db prepare --db primary` and `vamp db status --db archive --json` in a configured fixture. Identical row IDs must stay isolated. Test a stale replica after write, an unknown shard, an attempted replica write and a failed archive migration.

**Stop** Reject cross-database transactions and joins. Keep [shard selection](https://guides.rubyonrails.org/active_record_multiple_databases.html) explicit and scoped to the current operation.

## D06 Keep composite identity intact

- [x] [Composite resources](https://github.com/VampiricHQ/cli/blob/main/README.md) passed the two-tenant, foreign-key and editor checks. Three migrations and ten generated app tests passed. The schema dump retained tuple order.

**Requires** D02 D04

**Files** `framework/web/{keys,keys_tests}.blood`, `framework/vamp/generate/{spec,resource,keys_tests}.blood`, `framework/vamp/templates/components/`

1. Add an explicit ordered `--key tenant_id,user_id` declaration. Validate distinct, required fields. Emit a typed key, matching table constraint and key-aware fixture. Retain existing single-ID defaults elsewhere. Use `sql.Row` with explicit predicates when table helpers assume one key.
2. Carry both parts through lookups, scoped updates, deletes, ordering, association joins and schema snapshots. Build foreign keys against the complete ordered tuple. Reject mismatched part counts and types at generation time.
3. Generate one route segment per part for a scaffold. Parse into the same key type and compare with the authorized scope. Preserve both parts in links and form targets. Block key mutation through form fields. Include full identity in cache and job references when available.

**Verify** Run `vamp generate resource Membership tenant_id:i64 user_id:i64 --key tenant_id,user_id`, `vamp db migrate` and `vamp test`. In `blood test web/keys_tests.blood vamp/generate/keys_tests.blood` create two tenants sharing a user ID. Confirm fetch, update, associations and delete affect only the selected tuple. Test missing and swapped parts.

**Stop** Refuse unsupported [composite key](https://guides.rubyonrails.org/active_record_composite_primary_keys.html) operations. Never fall back to the first column.

## D07 Protect selected stored fields

- [x] [Protected fields](../framework/README.md#opt-into-protected-fields) passed six native cases including an isolated libsodium 1.0.22 provider run. Default workspaces keep the provider disabled.

**Requires** D01 D04

**Files** `framework/web/{encrypted_field,encrypted_field_tests}.blood`, `framework/journal/test/encrypted_field_tests.blood`, `framework/README.md`

1. Define an opt-in field type and provider effect for seal, open and key version selection. Keep stored bytes separate from a deliberately revealed value. Exclude the field from derived display, JSON, logs, fixtures, telemetry and generated forms by default.
2. Require a maintained external encryption library or managed provider with authenticated encryption and documented [key management](https://cheatsheetseries.owasp.org/cheatsheets/Cryptographic_Storage_Cheat_Sheet.html). Keep key material in the provider. Bind the field to stable record identity and purpose using the provider's supported context. Fail closed on missing configuration or authentication failure.
3. For an existing table add a separate nullable column. Use a resumable, bounded backfill with per-record verification and a checkpoint. Recheck concurrent changes before replacing values. Test read compatibility during key rotation. Make any eventual plaintext removal a separate reviewed migration.

**Verify** Run `blood test web/encrypted_field_tests.blood journal/test/encrypted_field_tests.blood`. Use a recording fake to check redaction and provider errors. Require isolated provider integration tests for round trips, wrong context, modified data, unavailable keys, interrupted backfill and rotation before enabling the feature.

**Stop** Without a supported provider keep [encrypted fields](https://guides.rubyonrails.org/active_record_encryption.html) unavailable. No homegrown cryptography, plaintext fallback or automatic search on encrypted fields.

## D08 Plan an explicit compensating migration

- [x] [Index compensation](https://github.com/VampiricHQ/cli/blob/main/README.md) verified in a populated app. Version 3 stayed pending until explicit migrate. Replay passed and membership (4,7) survived.

**Requires** D04

**Files** `framework/web/migrate.blood`, `framework/vamp/{commands,db}.blood`, `framework/vamp/generate/{compensation,compensation_tests}.blood`

1. Add optional app-owned compensation definitions keyed by migration ID outside immutable migration bodies. Require a named inverse and a check for its preconditions. Begin with a reversible index change in a fixture.
2. Implement `db rollback VERSION --dry-run` as a G02 plan to create a higher-numbered migration and registration. Show both IDs and the source of the inverse. Mark live status as unverified in preview. Reject missing inverses, later dependents and repeated compensation.
3. On apply check C04 status against the selected development database under the migration lock. Require the requested version to be the latest applied entry with no pending work. Use G03 to write files only. Instruct the user to review, then run `vamp db migrate` separately. Recheck preconditions at execution.

**Verify** Run `blood test vamp/generate/compensation_tests.blood`. In an app with version 2 adding an index run `vamp db rollback 2 --dry-run --json`, then apply. Verify version 3 is pending and the index still exists. Migrate, check the index is removed, all rows remain, and `vamp db verify` passes on replay.

**Stop** Blood supports [forward-only migrations](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/README.md#limits). Refuse guessed or data-destroying inverses. Never decrement versions, edit history or use generator destruction as database rollback.

## D09 Load isolated test fixtures

- [x] The [generated app exercise](../framework/test/cli_smoke_tests.blood) verifies repeatable parent and child loads, path alias refusal, zero rows after a failed validation and cycle detection. See the [fixture commands](https://github.com/VampiricHQ/cli/blob/main/README.md#validate-fixtures-in-a-generated-app).

- D09 (1/3) and (2/3) landed: the fixture graph is validated in isolation and generators register typed builders in `test/fixtures/registry_tests.blood`, reusing seeded parents. The generated Post+Comment end-to-end load (3/3) is still pending, so D09 stays open.

**Requires** D04

**Files** `framework/vamp/{commands,db,fixtures_tests}.blood`, `framework/vamp/templates/components/`, `framework/test/cli_smoke_tests.blood`, generated `test/fixtures/`

1. Have G05 register typed fixture builders in a test-only registry. Give each fixture a stable label and explicit dependencies. Detect unknown references, duplicate labels and cycles before writes. Reuse model validation.
2. Implement `db fixtures load` by dispatching to a test-only executable with a fresh app-local test database. Verify the target cannot alias development data. Apply migrations and insert fixtures in dependency order within one data transaction. Supply recording effects for jobs, broadcasts and mail.
3. Return labels, counts and failed fixture origins only. Keep the fixture registry and sample payloads out of normal app builds. Preserve C04's independent seed command.

**Verify** Run `vamp db fixtures load --json` twice in a generated Post and Comment fixture. Expect identical counts and no duplicate rows. Run `blood test vamp/fixtures_tests.blood` and `blood test --engine native test/cli_smoke_tests.blood` with a broken child, cyclic dependency and a development database alias. Confirm a failed load leaves zero partial fixtures and development data is unchanged.

**Stop** Never truncate a caller-selected database. Keep all fixture writes in isolated test storage.
