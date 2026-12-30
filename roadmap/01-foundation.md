# The first working app

Build the smallest useful framework around Night Journal. The independent examples and offline demo remain usable throughout. Each ID is one handoff.

These completed briefs describe the initial workspace. For current builds, use the [framework guide](../framework/README.md) and the separate [Vamp CLI guide](https://github.com/VampiricHQ/cli#build-from-source).

## F01 Bootstrap a pinned Blood workspace

- [x] Implemented and verified in Blood 0.0.24. Both entry points report the shared version. See [build instructions](../framework/README.md).

**Requires** none

**Files** `framework/workspace.blood`, `framework/{web,vamp,journal,test}/package.blood`, `framework/web/version{,_tests}.blood`, `framework/{vamp,journal}/main.blood`, `.gitignore`, `framework/README.md`. Read `examples/visibility/{main,package}.blood` first.

1. From the repo root record `git status --short`, `blood --version`, `clang --version`. Use the [0.0.24 release](https://github.com/anomalyco/blood/releases/tag/v0.0.24) and Clang 16+. If the compiler is absent give the exact platform and missing command. Run `(cd examples/visibility && blood check && blood test && blood run)` and `(cd examples/effects && blood test)` for a baseline.
2. Create `framework/` below this checkout. The outer repo also hosts the site. Keep both examples outside the new workspace. Use this [workspace manifest](https://github.com/anomalyco/blood/blob/v0.0.24/docs/guide/packages.md#workspace-and-tests).

   ```text
   Workspace {
       members: ["web", "vamp", "journal", "test"]
       toolchain: "0.0.24"
   }
   ```

3. Give each member version `0.0.1`. Name the library `vamp_web` with no entry. Name the two programs `vamp` and `journal` with entries `vamp.main` and `journal.main`. Both declare the local dependency `Dep { name: "vamp_web" }`. Use namespace matching each package. Start with empty library capabilities and just Stdio for the mains. Make `test/` a separate Blood package named `vamp_test` with no entry. Give it a tiny test-only fixture helper and a passing test. Keep app and framework imports out of the harness to avoid circular dependencies. Add process, network and filesystem test capabilities only when used. No HTTP dependency yet.
4. In the library write a test that expects `version()` to return `"0.0.1"`. Implement the function and have each main print its program name and this version using the example's Stdio pattern. The CLI smoke output is `vamp 0.0.1`. Use `blood pkg lock` from `framework/` and track any produced lockfile. Avoid hand-writing lock data.
5. Ignore the local outputs `/framework/journal-app` and `/framework/tmp/`. Document the two build commands, version and checks in the new README. Use `tmp/bin/vamp` locally so the executable name matches the distributed CLI.

**Verify** From `framework/` run `blood check`, `blood lint`, `blood test --list`, `blood test`, `mkdir -p tmp/bin && blood build vamp.main -o tmp/bin/vamp`, `blood build journal.main -o ./journal-app`. Confirm the version test is discovered, both binaries run and print their own name and matching version. Repeat the example checks from the root and run `git diff --check`.

**Stop** Leave two small executable entry points and one tested library function. No command parser, database, listener, generator, site or deployment changes.

## J01 Persist a Post and enforce one reader scope

- [x] Verified both reader lookups, validation, transitions and rollback in SQLite. See [journal operations](../framework/journal/README.md).

**Requires** F01

**Files** Under `framework/journal/` add `db/migrate/001_create_posts.blood`, `db/migrations.blood`, `app/models/post.blood`, `test/post_model_tests.blood`. Update its manifest, workspace grants and lock.

1. Inspect [SQL tables and migrations](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/README.md) and [SQLite providers](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/sqlite/README.md). Use `blood pkg add sql` and `blood pkg add sql.sqlite` from the member to obtain the matching dependency and grant lines. Put grants in the workspace, reconcile duplicates and lock. Check actual names with `blood show sql.Migration sql.sqlite.Memory sql.Db`.
2. Write a test helper that supplies a fixed UTC clock and fresh `sql.sqlite.Memory` per test, runs the app's ordered migration list and disposes both on return. Test migration twice. Expect one applied version then zero.
3. Define migration 1 with a unique Blood symbol in the numeric filename. Create `posts(id INTEGER PRIMARY KEY, title TEXT NOT NULL, body TEXT NOT NULL, published INTEGER NOT NULL DEFAULT 0 CHECK(published IN (0,1)))`. Keep SQL in the migration. The registry returns the ordered values for `sql.migrate`.
4. Define a typed Post row and a separate draft input containing only title and body. Reject trimmed empty title as a field error before writing. Save new rows as drafts. For editing, update title and body by bound ID and explicitly reset visibility on save as draft. Add separate publish and withdraw operations. Return missing for unknown IDs.
5. Implement one model query `visible_posts(optional_id)` with a permanent published predicate, optional bound ID and stable ID order. Both reader actions must call it. Never fetch an unrestricted row before filtering in the controller. Keep editor lookup separate.
6. Insert fixture 42 with title `First snow` and body `By morning`, then a second private row. Verify draft → publish → withdraw changes both query shapes, leaves the second hidden, and keeps unknown 999 missing. Exercise a title containing an apostrophe. Simulate a failed write transaction and verify no changes persist.

**Verify** From `framework/` run `blood check`, `blood test journal/test/post_model_tests.blood`, then `blood test`. Check that blank title inserts zero records and a direct insert omitting published is private. Repeat with reversed fixture order.

**Stop** Keep the publication rule in the journal. A new migration fixes a bad applied migration. Never silently replace its checksum or generate a general ORM here.

## J02 Render both reader URLs through the actual router

- [x] Verified reader HTML and the private direct-link regression. See [journal tests](../framework/journal/README.md) and [local styles](../framework/journal/STYLING.md).

**Requires** J01

**Files** `framework/web/{response,request_test}.blood`, `framework/journal/config/routes.blood`, `framework/journal/app/{controllers,views}/posts.blood`, `framework/journal/test/posts_tests.blood`, affected manifests and lock.

1. Add [HTTP](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md#http11-server) and [HTML](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/html/README.md) where directly used. Apply suggested grants at workspace root. Inspect `blood show http.App http.RouterBuilder http.call http.Response`. Use the supported request test path without a socket.
2. Write two failing request tests for hidden and published fixture 42. Each request must exercise routing, parameter parsing, data lookup, HTML rendering and response headers. Supply the J01 database and clock. Include method, path, expected and actual status in the assertion label.
3. In `config/routes.blood` implement the app's `http.App` layer with named handlers for `GET /posts` and `GET /posts/{id}`. Preserve Blood's unmatched and method handling. Parse positive decimal IDs with checked conversions. Return the same neutral 404 for bad IDs, missing rows and hidden rows.
4. In the controller call the single J01 query, passing no ID for index and a parsed ID for show. Convert storage failures to a generic 500. In the views accept typed rows and return HTML with escaped title, body and generated links. Centralize HTML content type and generic errors in web. Do not expose raw errors to readers.
5. Assert that the list is 200 in every state. Only while published should it contain the title and `href="/posts/42"`. The published detail is 200 with title and body. Compare the entire hidden detail body with unknown 999. Check the draft body never occurs on either page.
6. Exercise literal markup in the title and body, integer overflow in the ID, an unsupported method, a missing URL and a simulated DB failure. Temporarily bypass the shared scope in show and ensure the draft test fails, then restore it.

**Verify** `cd framework && blood check && blood test journal/test/posts_tests.blood && blood test`. Test list and detail before publishing, once published and once withdrawn. Check escaped output contains no active markup from the fixture.

**Stop** No network port, editor, custom template language or generated routes. Keep the test helper generic enough to reuse for Page.

## J03 Add the local editor and preserve rejected form input

- [x] Verified draft, publish and withdraw through the [local editor](../framework/journal/README.md#local-editor), including rejected edits and host, origin and form checks.

**Requires** J02

**Files** Under `framework/journal/` change `config/{app,routes}.blood`, `app/{controllers,views}/posts.blood`, `test/posts_tests.blood`. Put common form decoding and error rendering in `framework/web/forms.blood` with sibling tests.

1. Write failing tests with editor mode explicitly enabled. Use `GET /editor/posts/new` and `GET /editor/posts/{id}/edit` for forms, `POST /editor/posts` and `POST /editor/posts/{id}` for save-as-draft, and separate POST suffixes `/publish` and `/withdraw` for transitions. With the flag off none of these routes should match.
2. Supply a typed app config with editor disabled by default. Enable only for explicit development or test mode on loopback. Constrain host and same-origin writes, reject unexpected origins and missing form tokens. Use a test provider for the token and a per-run local form token for the demo. Keep this local even after tests pass.
3. Decode bounded URL-encoded bodies with Blood's form parser. Allow title, body and form token only on draft saves. Reject duplicates and forged fields including published and id. Bind ID from the path. Handle unsupported media, oversized input, malformed values and unknown IDs explicitly.
4. Use J01 validation. For blank title render status 422, escaped attempted body and associated title error with focus target, without saving. On success use 303 to the edit page, then read back the persisted values. Keep publish and withdraw separate from save.
5. Test a two-step rejected then corrected edit, unknown ID, forged publication, wrong origin, missing token and refreshing after redirect. Verify no failed write alters either reader URL. Check the full draft, publish and withdraw cycle using the router.

**Verify** `cd framework && blood check && blood test journal/test/posts_tests.blood && blood test`. Assert a rejected body like `<em>draft</em>` survives as text, a corrected save creates one record, and direct reader access remains 404 until the explicit publish.

**Stop** No accounts or public editor. A loopback demo token is insufficient for a deployed app. If a safe provider is unavailable keep writes test-only and report the gap.

## J04 Run Night Journal on a real socket and restart it

- [x] Verified [native startup and shutdown](../framework/README.md) with a temporary SQLite file, ephemeral port, restart and reader transitions.

**Requires** J03

**Files** `framework/journal/main.blood`, `framework/journal/config/app.blood`, `framework/journal/db/migrations.blood`, `framework/test/journal_smoke_tests.blood`, `framework/README.md`.

1. Split the program into typed configuration, boot and dispatch. Accept `server --port 0 --database PATH --editor` and `db migrate --database PATH` as internal arguments. Reject unknown options, invalid ports and missing paths before binding. Reuse the same application and migrations as in tests. No automatic destructive operations at boot.
2. Open a single file-backed SQLite provider for the app lifetime. Migrate only on the explicit command. Fail boot with an actionable message if schema versions are pending. Bind 127.0.0.1 only, support ephemeral ports, emit a flushed machine-readable readiness line with resolved port after successful bind. Use [BoundServer and signal handling](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md#http11-server). Do not assume a port is free.
3. In a native Blood test use a temporary directory, build `journal.main` in it, run the binary via an argument list, migrate twice, start it and wait for readiness with a finite deadline. Capture the editor token from the form, send a same-origin draft, follow the redirect, and record the assigned ID. Test the assigned ID instead of assuming 42.
4. Signal shutdown and wait with a deadline, then start again with the same file. Confirm the editor still shows the draft and both reader responses remain private. Publish, verify both responses, withdraw, verify both again. Stop children in a finally block and remove only the test directory.
5. Test boot before migration, bind collision and editor disabled. Note the exact startup line and shutdown behavior in the README. Keep a shared callable boot path for later runtime and CLI adapters.

**Verify** `cd framework && blood check && blood test && blood test --engine native test/journal_smoke_tests.blood`. Rerun the smoke test. Both runs must exit zero with no leftover process, port assumption or real app database.

**Stop** Single-process baseline only. Keep this test running unchanged when the server gains a worker pool.

## J05 Find the shared pieces with a second hand-built resource

- [x] Verified [two resource conventions](../framework/README.md#compare-the-two-hand-built-resources). Removing the Page predicate broke four tests while all Post request tests passed.

**Requires** J04

**Files** In `framework/journal/` add `app/models/page.blood`, `app/{controllers,views}/pages.blood`, `db/migrate/002_create_pages.blood`, `test/pages_tests.blood`, update the migration registry and routes. Extend `framework/README.md`.

1. Add Page with id, title, body and nullable `archived_at`. Require a title. A page is readable immediately until archived. Include no published field. Register migration 2 without touching migration 1.
2. Implement `GET /pages`, `GET /pages/{id}`, local create/edit and archive using the Post wiring as a reference. Reuse form decoding, defaults, typed errors, response helpers and test setup. Put the single visible page query in the Page model.
3. With two pages and a draft Post, assert the active page is visible, archived page is indistinguishable from missing and the draft stays private. Test invalid title, escaping and both route sets together. Check an existing journal file migrates without losing posts.
4. Compare the two implementations. In the README record identical wiring, parameters that vary with names and field types, and the two rules that must remain hand-written. Extract a shared helper only for duplicated behavior with passing tests. Record exact routes and model signatures for template tests.

**Verify** `cd framework && blood check && blood test journal/test/pages_tests.blood journal/test/posts_tests.blood && blood test`. Rebuild the journal and rerun J04's smoke test. Removing the Page predicate must fail a Page test independently of Post.

**Stop** Leave two readable app examples. Do not encode either publication or archive semantics in a generator or create a generic base model.
