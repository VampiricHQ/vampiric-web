# vamp

Run from `framework/` with Blood 0.0.24. These commands work without a generated app.

```sh
mkdir -p tmp/bin
blood build vamp.main -o tmp/bin/vamp
tmp/bin/vamp --version
tmp/bin/vamp help version
tmp/bin/vamp commands --json
```

The executable is named `vamp`. This checkout builds it under `tmp/bin/`. Run it without arguments for help. Use `vamp COMMAND --help` for one command.

In an interactive terminal, a lilac bat with a pink drop flaps while longer steps run. For example, `vamp add permissions` shows when it resolves the extension and checks the staged app. Fast steps finish without a flash. Set `NO_COLOR=1` to disable color and motion. JSON, CI, dumb terminals and redirected output stay plain.

For tooling, add `--json` before or after the command. Read one versioned document on stdout, including on usage errors. `next` contains suggested commands for review. An exit status of 0 means success, 1 means runtime failure, 2 means incorrect usage and 3 means a conflict. Human-readable errors go to stderr.

```sh
blood test vamp/
blood test --engine native test/cli_smoke_tests.blood
```

## Work inside an application

From `framework/journal/`, run the binary built above. These commands also work from an app subdirectory. Test paths start at the app root.

```sh
../tmp/bin/vamp doctor
../tmp/bin/vamp check --json
../tmp/bin/vamp lint
../tmp/bin/vamp test --list
../tmp/bin/vamp test -k draft
../tmp/bin/vamp build
```

`vamp test PATH` selects a file or directory. `vamp test --failed` intersects the last saved Blood test failures with this app. An empty selection exits 1. The compiler's suggested replay appears in `next` when available. The build publishes `tmp/bin/APP` inside the app only after compilation succeeds.

### Edit, test and debug

Run `vamp docs toolkit`, `vamp docs testing` or `vamp docs debugging` for the
offline guide. The CLI uses the app's Blood workspace and test providers for
every run. No separate test package, Node installation or watcher is required.

```sh
vamp dev
# In another terminal, from the same project
vamp test test/posts_tests.blood --watch
vamp test --watch --changed
vamp test --watch --route 'GET /posts/42'
vamp test --list -k draft
vamp test -k draft --fail-fast
vamp test --failed
vamp check --lint
vamp ci
```

Pick one watcher. It runs immediately, then repeats the same selection after
a quiet poll. Edits during a test run trigger another run. A failed test or
compiler error keeps the watcher alive. It watches the same inputs as
`vamp dev`, including application and test sources, templates and asset
inputs. Restart after changing vendored code, a lockfile or another workspace
member. The watcher ignores build output, local databases and hidden files.

Press Ctrl-C between runs to return the last result. Interrupting a running
tool cancels that run and returns a failure. Progress goes to stderr. With
`--json`, stdout contains one final document. Use `--list` and `--failed`
as one-shot commands. To select one test, copy its complete name from the
list and pass it to `-k` with `--exact`. A failure in a named app test points
to its declaration when the CLI can match the source. Use
`vamp context --route 'GET /posts/42'` to follow a request back to its reader.

`vamp check --lint` checks types, ownership, engine mounts and behavior
bindings before running the linter. It stops on failure and never applies
fixes. Plain `vamp check` retains its existing scope. `vamp ci` also runs
the binding checks, full tests and build against frozen dependencies.
See [the toolkit comparison](../../extensions/TOOLKIT.md) for the design.

## Add an extension

Run these from a generated app using Blood 0.0.24.

```sh
vamp docs extensions
vamp add permissions --dry-run --json
vamp add permissions
vamp docs permissions
vamp check --lint
```

Both `permissions` and `vamp_permissions` resolve to the same reviewed tag. Preview works offline. Installation asks Blood to resolve the dependency and type-checks a temporary copy before applying the manifest, lock and starter together. An existing starter without the corresponding package blocks setup. Once installed, rerunning preserves your edits. Conflicting pins or grants require review. The installer accepts only names in its local catalog. A site listing alone grants no access to an app.

The [catalog](../../extensions/README.md) explains the setup for each package. `auth` and `sqlite` require explicit native dependencies. `daisyui` adjusts the generated CSS recipe and leaves compilation to your Tailwind workflow. No initializer loads external services automatically. See [the staff example](../../examples/staff/README.md) for sign-in, MFA and a permission-scoped admin area.

### Try Hemocortex

For a new full-stack application, opt in when generating it. The pinned
adapter needs access to its Git packages. Use the same target for prepare,
status, seed, jobs, named tasks and the server. Omitting `--database` keeps
the environment's SQLite database.

```sh
vamp new garden --full-stack --hemocortex --no-wasm --local "$WEB"
cd garden
vamp generate scaffold Post title:str body:str published:bool
vamp db prepare --database tmp/trial.hcx
vamp db status --database tmp/trial.hcx
vamp db seed --database tmp/trial.hcx
vamp server --database tmp/trial.hcx --workers 2 --port 0
```

Edit `config/database.blood` to review the selected provider. Add sample
rows to `db/seeds.blood` before running `db seed`. An embedded process
owns its `.hcx` file until shutdown. Stop the app before running another
command on that file. For standalone mode, start a compatible server on
trusted loopback with a separate data file. Use its exact address, for
example `--database hc://127.0.0.1:4949`, on each command. The app reuses
one connection per worker. Only CLI migration commands apply schema
changes. Generated Hemocortex HTTP, job and task sessions accept individual
`SELECT`, `INSERT`, `UPDATE` and `DELETE` statements. Scripts and exclusive
transactions are reserved for the CLI. This application rule cannot restrict
other clients of the unauthenticated development server.

The generator accepts `.hcx`, a canonical loopback URL and SQLite paths
ending in `.sqlite3`, `.sqlite` or `.db`. Use new files for each provider.
Schema dumps, rollback, cache clearing and `dbconsole` still require SQLite.
Check the generated migration SQL against the
[Hemocortex subset](https://github.com/maplepreneur/hemocortex/blob/main/spec/sql.md)
before relying on additional generators.

To run the native two-worker acceptance test, build `demo_db.main` at the
adapter revision below with `blood build demo_db.main --frozen -o demo_db`.
From `framework/`, run the following with your own executable path.

```sh
VAMP_TEST_HEMOCORTEX_SERVER=/path/to/demo_db blood test --engine native test/provider_smoke_tests.blood
```

#### Generate one of the three database examples

Use a development CLI built from this checkout with Blood 0.0.24, GitHub access,
`curl` and `tar`. Previewing the files works offline. Installing downloads
the specified app’s pinned source archive and checks its digest before extracting
it. The first argument is the destination. The application keeps its original
package name and vendored framework.

```sh
vamp new paper --example nightwire --database hemocortex --dry-run --json
vamp new paper --example nightwire --database hemocortex
vamp new circle --example coven --database hemocortex
vamp new dates --example fangmates --database hemocortex
cd paper
vamp db prepare
vamp server --port 3000 --workers 2
```

The example uses `tmp/development.hcx` with a separate `tmp/test.hcx`.
Each installation has a source receipt in `.vamp/example.json`. Repeating
the same install with unchanged files is safe. If files have changed, choose
a fresh destination and review your edits.

To run the same application against a standalone server, stop the app first.
Start the server in the generated directory and keep the terminal open.

```sh
blood build demo_db.main --release --frozen -o tmp/demo_db
tmp/demo_db tmp/server.hcx 4949
```

Set `development` in `config/example_database.json` to `hc://127.0.0.1:4949`.
Keep the testing target separate. From a second terminal in the same directory,
run `vamp db prepare` and `vamp server --port 3000 --workers 2` again.
This starts with a new database. Keep each unauthenticated endpoint on
trusted loopback. The independent app guides cover other comparison providers.

To run the installation and conflict tests from `framework/`, set
`VAMP_TEST_EXAMPLES_CLI` to the absolute path of your development binary
and run `blood test --engine native vamp/generate/examples_live_tests.blood`.

#### Install a starter into an existing app

The experimental [Hemocortex adapter](https://github.com/maplepreneur/vamp_hemocortex/tree/80f44d0c6e953e8eaf6f032cc5328f6141d9adb7)
uses Blood’s `sql.Db` interface. Install it from an app root with the development CLI.

```sh
vamp docs hemocortex
vamp add hemocortex --dry-run --json
vamp add hemocortex
vamp check --lint
```

Review the exact Git revision in `package.blood` and `package.lock`. The two
grants in `workspace.blood` give the embedded engine Clock and Fs access and
the client Clock and Net access. The editable starter in
`app/services/vamp_hemocortex.blood` reads the latest migration version or
returns zero for an empty database. Calling it with a new `.hcx` path
creates a file. Installation leaves SQLite, existing data, and migrations
unchanged.

Use a trusted setting such as `tmp/trial.hcx` for the embedded engine or
`hc://127.0.0.1:22122` for a running server. Keep the unauthenticated
server on trusted loopback. When wiring `vamp_hemocortex.Open(path)` into
your own boot code, share one embedded owner across workers. For standalone
mode, open one session per database worker.

To verify installation with a locally built CLI, run this from `framework/`
with access to the pinned Git packages.

```sh
blood build vamp.main -o tmp/bin/vamp
VAMP_TEST_HEMOCORTEX_CLI=tmp/bin/vamp blood test --engine native vamp/add_hemocortex_tests.blood
```

### Choose a focused test

```sh
vamp test --changed --list --json
vamp test --changed
vamp test --changed --base main
vamp test --route 'GET /posts/42'
vamp check --changed
```

The first two commands use the same selection. The default baseline is
HEAD. The CLI includes staged, unstaged and untracked app paths. It asks
the current app for resource ownership and passes the registered suite
and changed source to Blood. New tests select themselves. The route
selector runs its resource's entire request suite.

Read `data.impact.paths`, `suites` and `fallback` to see what changed and
why. Shared files, missing files, unknown consumers and unavailable Git
history widen the run. Review the baseline spelling if an explicit
`--base` fails. Type checking always covers the full app. Run `vamp ci`
before relying on a focused green result.

### Verify the application

```sh
vamp test --parallel 2
vamp ci --parallel 2 --json
```

CI verifies the compiler and lock, then runs the full app check, lint, tests
and build with frozen dependencies. It stops at the first failed stage.
Read `data.ci` for versions, stages, selected cases and counts. Review
`errors` and `next` to locate and replay failures. Missing locks, zero
matches and runs with no passing cases cannot satisfy CI. The build writes
only after every earlier stage succeeds.

Choose one through eight test workers. CI defaults to two. The CLI supplies
Blood's worker limit, strips ambient database settings and disables
cached test verdicts for CI and explicit parallel runs. Blood handles case
isolation and private temp directories. Generated request tests open fresh
in-memory SQLite databases. Keep application-specific tests on temporary
providers too. The runner cannot prevent handwritten code from opening a
hard-coded file.

Use a Blood 0.0.24 app with one quoted `name` and an `entry` of `NAME.main`, each on its own line in `package.blood`. Keep the quoted `toolchain` pin there for standalone apps or in the enclosing `workspace.blood` with an explicit one-line `members` list. The CLI accepts this limited layout and asks Blood to resolve dependencies. Each tool invocation has a two-minute deadline and a 4 MiB output limit.

### Run an isolated browser check

Install matching `chromium` and `chromedriver` executables on the Linux host.
Run either command from a generated app.

```sh
vamp test system --json
vamp ci --system --json
```

The first command builds a temporary executable with frozen dependencies.
The second runs the normal CI checks and exercises the resulting executable.
Both prepare a private database, launch the app on loopback, open Chromium,
restart the server and require it to become ready again. The default
scenario navigates the health routes. An explicit request fails if the
browser or driver is missing. Ordinary `vamp test` and `vamp ci` remain
independent of Chromium.

To exercise the full [Post workflow](../test/browser/README.md#generated-app-system-checks),
use an HTML app with the local editor, these generators and a
`visible_posts` reader scoped to `sql"published = 1"`.

```sh
vamp generate scaffold Post title:str body:str published:bool
vamp generate stream Post
```

The generated `stream Post` registration selects the full scenario.
To use `/articles`, append `--plural articles` to both generators and set
the `visible_articles` reader policy. The suite checks
`.vamp/generators/stream-post.json` against `config/routes.blood` and uses
that plural for forms, reader links, events and measurements. Missing or
inconsistent stream ownership reports `VAMP_SYSTEM_STREAM`.
The suite leaves the reader policy under application control. A closed
policy or incompatible form fails the scenario. After opening the reader
scope, keep privacy tests meaningful by using `published: false` on hidden
rows and omitting the checkbox from draft requests. Check `data.system.scenario`
for `post`, `data.system.pages` for cold and warm observations and
`errors[].evidence` for the last completed phases of a failed journey.

## Focus on a failure

`vamp test`, `check`, `lint` and `build` show the first distinct failure by default. Use `--verbose` for up to 20 issues and compiler stage details, or `--limit N` for 1 through 100. In JSON, `data.failed` counts failures, `distinct` counts unique ones and `truncated` counts additional unique issues when the list is shortened. Start with the focused replay in `next`.

A stale field reports `VAMP_STALE_FIELD` with the field name and compiler code. For original source excerpts and full compiler messages, run `blood check PATH` locally from the app root with the reported file path. Review that output before sharing it. Even verbose CLI reports omit raw compiler messages and request bodies.

Use `vamp explain type_mismatch` or the code shown in a diagnostic to read an offline explanation. For known errors, `vamp check --json` includes a repair prompt in `errors[].agent_prompt`. It contains a validated relative location when available, specific advice and a verification command. Review it before passing it to an agent.

On a generated HTML app's development 500 or 503 page, follow **Prepare agent handoff** to review the registered route, handler, model, view and suggested checks. Use **Copy prompt** to paste into your coding agent or **Share prompt** to choose a destination on supported devices. APIs, health checks and release responses omit the handoff.

## Check a build target

Run these commands inside an app. `vamp targets` lists the [known targets](targets.blood) and checks for local tools without compiling or installing anything. An `unchecked` row needs the second command.

```sh
vamp targets --json
vamp doctor --target linux-x64 --json
vamp doctor --target linux-arm64
```

The target check builds a small Blood program in a disposable package, using separate build slots for the host and requested target. It uses `llvm-readobj` to verify the artifact format and architecture. Only a compatible host executable runs. `executed` means the probe returned its expected exit status. `built` means the artifact passed inspection and its runtime remains untested. A complete app still needs platform-specific tests.

An unavailable target exits 1 with a reason and one suggested command. Unknown spellings exit 2. The unqualified `vamp doctor` retains its normal app checks. From `framework/`, run `blood test vamp/targets_tests.blood` and `blood test --engine native test/target_smoke_tests.blood`. The native smoke test skips when `llvm-readobj` is absent.

### Check the browser toolchain

Run `vamp doctor --browser --json` in an app. Use `vamp targets --json`
for discovery without compilation. The browser check builds an isolated
`wasm32-unknown` probe with the local tools and inspects its format and
architecture. It never launches a browser, downloads tools or publishes
an asset. Use `--browser` and `--target NAME` in separate invocations.

| Field | Meaning |
| --- | --- |
| `data.targets[0].state` | Build result or the reason the probe could not run |
| `data.browser.linker` | Whether the configured `BLOOD_WASM_LD` or default `wasm-ld` was found |
| `data.browser.validator` | Whether `wasm-validate` was found on PATH |
| `data.browser.probe_module` | `inspected`, `invalid` or `not_built` for the disposable module |
| `data.browser.local_browser` | `unknown` because this command does no browser testing |
| `data.browser.reference` | The dated [Chromium observation](../probes/wasm/README.md#chromium-host-probe) on one Linux host |
| `data.browser.opt_in_host` | The dated [dedicated WebKitGTK test](../../tools/webkit/README.md) with a native Blood extension on Linux x86-64 |

Exit 0 means the compiler probe passed. Check `enhancement_enabled`
before planning client work. The browser binding remains disabled. Keep
ordinary forms and refresh links. To test the actual loader, run the
separate host probe linked above. From `framework/`, use
`VAMP_TEST_WASM=1 blood test --engine native vamp/wasm_tests.blood test/target_smoke_tests.blood`
with [the Wasm tools](../probes/wasm/README.md) active.

## Run a local app

Use `vamp server --port 0 --database PATH` with a migrated database. The app binds loopback and reports its assigned port. The default port is 3000. Add `--editor` only for the local editing demo.

Try the worker pool and [public post stream](../journal/README.md) in the journal app.

```sh
vamp db prepare
vamp server --editor --workers 2 --max-in-flight 8 --drain-ms 5000 --realtime sse
```

Journal defaults to one worker, four slots, a five-second drain and `--realtime off`. Choose 1–256 slots, 1–60000 milliseconds and at most one worker per slot. The host scheduler may allow fewer workers. Read the effective settings and bound port from the readiness line. With multiple workers, eligible reads of file-backed SQLite posts and pages can use [independent readers](../../bench/http/README.md#sqlite-read-isolation-on-2026-12-27) alongside the writer.

Generated HTML and API servers support the same worker and drain settings. Each HTTP worker hands a complete request to a task with its own SQLite connection. The scheduler reserves capacity for both tasks. An unavailable queue returns 503. A timed-out write may have committed, so check stored state before retrying. API-only apps serve with realtime off. The CLI forwards only requested flags and rejects a child that fails to confirm its settings.

In a generated HTML app with a Post scaffold, inspect `visible_posts_scope` in `app/models/post.blood`. Empty reader results remain private. The generator never opens a model's reader policy.

```sh
vamp generate stream Post --dry-run --json
vamp generate stream Post
vamp db prepare
vamp assets build
vamp test test/posts_stream_tests.blood
vamp server --editor --workers 2 --realtime sse
```

Each registered resource gets a local stream. The native `post_stream()` client connects to `/posts/events`, fetches `/posts` and refetches on a `posts_changed` hint. Use `post_stream(.Some(7))` for one detail. The editor signals only after a successful visible change. Browsers use the ordinary Refresh link. Restart with `--realtime off` to disable streams. This SQLite adapter has no cross-process delivery.

`vamp dev` accepts the same arguments. It watches Blood, CSS and HTML files, keeps the previous build serving on compiler errors and restarts after a successful build. Stop with Ctrl-C. With `--json`, readiness and progress go to stderr and one final result goes to stdout.

### Generate a private channel for a local native fixture

Start in a new full-stack app. Skip the first command if authentication is
already installed. Use the channel's name directly, including the final s.

```sh
vamp generate authentication
vamp generate channel Posts --dry-run --json
vamp generate channel Posts
vamp test test/posts_channel_tests.blood
```

The generator adds one keyed registration in `config/routes.blood`, an
owner policy in `app/channels/posts.blood` and native helpers in
`app/clients/posts_channel.blood`. Access starts denied. The local test
must pass the experimental flag explicitly. Grant only an authenticated
owner the required subscribe, deliver and command operations. Rerun the
focused test after editing the policy. Use `vamp destroy channel Posts --dry-run`
to preview removal of an untouched channel.

Share a `vamp_web.ChannelClient` across topics. Allocate increasing IDs,
discard stale callbacks, and GET the authorized HTTP resource after each
reconnection before showing any data. Use the [loopback example](../journal/app/channels/README.md)
for backoff, message formats and a two-topic exercise. The generator opens
no socket and installs no public route. Browsers keep the HTML refresh link.

## Manage a local database

From the journal app, run `vamp db status --json` for the ordered migration list. A missing database has pending migrations and stays absent. Run `vamp db prepare` to create the database and apply pending versions. Use `db create` for an empty database, `db migrate` for pending migrations and `db seed` for a fictional draft in a prepared database. Repeating these commands preserves existing data.

The default database is `tmp/development.sqlite3`. Use `--environment test` for `tmp/test.sqlite3`. Each environment reserves its default file. `--database PATH` accepts a custom file relative to the app root or an absolute path. Use separate custom files for each environment. Writes announce the target on stderr before launching the app. If another prepare holds the database lock, retry when it finishes.

## Validate fixtures in a generated app

Run these commands from a fresh generated app. Each resource registers a typed builder and a dependency list under `test/fixtures/`.

```sh
vamp generate resource Post title:str
vamp generate resource Comment post:references body:str
vamp db fixtures load --json
```

Expect `data.labels` to contain `post` then `comment` and `data.count` to be 2. Running the last command again produces the same result. The comment uses the inserted post's ID. Edit sample inputs in `posts_tests.blood` and `comments_tests.blood`. Keep fixture payloads fictional. Leave the generator markers in `registry_tests.blood` intact.

The command validates labels and dependencies before opening a new disposable SQLite database under `tmp/`. It applies migrations, then inserts every fixture in one transaction using the app's validations. Fixture effects record events without delivering anything. A failed child rolls back the parent. Follow the reported source path to repair a missing dependency, cycle or invalid input. The output omits fixture contents and process logs.

The command removes its database on exit. It takes no database or environment overrides. It leaves both development and ordinary test data alone. Use `vamp db seed` for persistent sample rows in a prepared database.

## Cache public HTML fragments

Night Journal caches only the HTML it can show an anonymous reader. Each request repeats the visibility query first. The cache key covers the application, environment, generation, locale, full page or frame, template revision, target, page offset, selected records and stylesheet URL. The public list and detail page never share entries with the editor. Forms, editor links, cookies and tokens stay out of the cache.

Run these commands from `framework/journal/` with the local `vamp` binary on PATH.

```sh
vamp db prepare
vamp cache clear --json
vamp db prepare --environment test
vamp cache clear --environment test
```

The SQLite command switches the app and environment to a new generation in one statement. Its first result is generation 2. Requests in another namespace keep their keys. A clear leaves previous entries unreachable until bounded cleanup removes them. The command refuses unknown environments and custom database paths. Install the [migration](../journal/db/migrate/004_create_fragment_cache.blood) before using it. A missing database stays absent.

For another public projection, start with [the Journal reader](../journal/app/controllers/public_cache.blood) and [its database operations](../journal/config/cache.blood). Capture a key after permission and publication checks. Include every contributing version and bump the template revision when the view changes. Pass the next scheduled visibility change as `FragmentLifetime.transition_ms` in Unix milliseconds. Supply a shorter TTL when needed. Skip caching when a dependency is unknown. Use the original lookup slot for a late fill. Render normally when a read or write fails.

Journal advances list and detail revisions in the same transaction as a public change. After commit it sends the event and evicts older revisions. An interrupted eviction leaves stale keys inaccessible. The SQLite owner serves worker requests through its bounded queue. PostgreSQL uses the same migration. Each fill stores at most 256 KiB and reclaims at most 16 expired rows.

Use `MemoryFragments` with explicit clock ticks for deterministic tests. See [the cache contract](../web/cache_tests.blood) for get, put, fetch, delete and expiry and [the integration tests](../journal/test/cache_tests.blood) for visibility, rollback and shared workers.

## Verify and reproduce a SQLite schema

From a migrated app, run `vamp db verify --json` and `vamp db schema dump`.
The CLI compares ordered migration identities and the live catalog against
a clean replay by your compiled app. Dump writes `db/schema.json` atomically.
A second dump of the same schema has identical bytes. Add that file and the
original migrations to source control.

Use `vamp db schema load` in a clean copy with no target database. The CLI
checks the file against a fresh replay before publishing a database. The
snapshot never supplies executable SQL. Existing targets, PostgreSQL, views,
triggers, generated columns, expression or partial indexes and migrations
that leave rows in the replay are refused. Keep fixture data in seeds.

## Plan a compensating migration

On the primary development writer, `vamp db rollback VERSION` writes a new forward migration. It requires a reviewed declaration at `db/compensations/NNN.json`. For version 2 named `index_posts` that created `CREATE INDEX posts_title ON posts (title)`, add this declaration at `db/compensations/002.json`.

```json
{"version":2,"migration":"index_posts","inverse":"drop_posts_title_index","check":"exact_index","index":"posts_title","table":"posts","columns":["title"]}
```

```sh
vamp db rollback 2 --dry-run --json
vamp db rollback 2
vamp db status
```

Preview reads source only and reports `live_verified` as false. Applying the plan checks the latest applied entry, registry, pending work and exact index definition under the migration lock. It writes `db/migrate/003_drop_posts_title_index.blood` and registers it. Review both edits before `vamp db migrate`, then run `vamp db verify`. The new migration rechecks the index inside its transaction before dropping it. The original migration and its history remain intact.

Only ordinary non-unique SQLite indexes on named columns are supported. Use the exact spelling shown above, or consistently double-quote each identifier. List multiple columns in order with a comma and space. Changed definitions, unsupported inverse operations, later registrations and repeated compensation requests are refused.

## Select a database

`vamp db prepare --db primary` uses the same writer as `vamp db prepare`.
The Journal example also registers an archive in `config/databases.blood`.
Run `vamp db status --db archive --json` to see its name and pending versions.
Selecting `--environment test` keeps both writers out of the development files.
Use either `--db NAME` or `--database PATH` in a command. A path override
always uses the primary registry.

| Journal writer | Development file | Registry | Snapshot |
| --- | --- | --- | --- |
| primary | `tmp/development.sqlite3` | `db/migrations.blood` | `db/schema.json` |
| archive | `tmp/archive_development.sqlite3` | `db/archive_migrations.blood` | `db/archive_schema.json` |

Each writer has an independent lock and applied history. Archives in the
Journal example support schema operations on SQLite. The server and seed
commands use the primary writer. Leave PostgreSQL settings in private files.
The CLI never routes a migration to a replica.

Select a group once per request or job. Pass the selection through related
operations. Writes and transactions pin later reads to the writer for that
operation. Authorization and schema checks always use the writer. Only a
named stale-tolerant read can choose a replica. Configure a read-only
database identity before using that endpoint. The live PostgreSQL test
checks read privileges and proves an insert fails at the database. A grouped
query or transaction spanning writers or shards must fail before issuing SQL.

For another app, return the declarations as JSON from the internal
`metadata databases` command. Register the selected migrations before opening
the writer. The app receives the resolved path with `--database` and, for
a secondary registry, the validated name with `--db`. Start with the Journal
files above and `journal/config/boot.blood`. New apps use `primary` without
extra declarations.

From the framework root, run `blood test vamp/databases_tests.blood` and
`blood test --engine native journal/test/databases_tests.blood`. With the
[PostgreSQL test tools](../README.md#database-adapter-checks), run
`VAMP_TEST_PG=1 blood test --engine native web/databases_tests.blood`.

## Run a task in a generated app

With a Post model in a new app, register and run a reader count.

```sh
vamp generate task CountPosts
vamp tasks --json
vamp db prepare --environment test
vamp runner CountPosts --environment test --json
vamp runner CountPosts '{"id":1}' --environment test --json
```

`tasks` lists signatures without opening a database. `runner` accepts one JSON object up to 4 KiB and defaults to `{}`. Omit secrets from command arguments and public results. Use the same `--environment` and `--database` options as `db prepare`. An undeclared key, duplicate key, wrong type or invalid ID fails validation. A task declared with `writes: true` in `config/tasks.blood` requires `--write`. Keep the generated test and signature in sync with any changes.

In a terminal, `vamp console` builds the app once. Type `help`, `tasks`, `routes`, `run NAME [JSON]`, `write NAME [JSON]` or `exit`. Enter a JSON object directly without shell quotes. End of input exits. The console accepts only named operations. For automation use `vamp runner`.

`vamp dbconsole [--database PATH]` opens an existing local development database in the installed SQLite client. It requires a terminal and a client supporting `-noinit`, `-safe`, `-readonly` and `-nofollow`. Use `.quit` to exit. From `framework/` run `blood test vamp/runner_tests.blood` and `blood test --engine native test/runner_smoke_tests.blood`.

## Find the code behind a request

Run `vamp middleware` to see the request entry order and `vamp initializers` for startup order. Each row lists a name and source file. The CLI reads app metadata without running the startup steps. Add `--json` for the ordered `data.hooks` list. The journal applies the response steps in reverse order even after a handled failure.

Use `vamp context Post --json` or `vamp context --route 'GET /posts/42' --json` to find the reader rule, view, migrations and one focused test. Follow the suggested test command in `next`. The route selector uses the app router and returns the pattern without concrete parameters. The app reports all declared routes, including optional local editor routes marked with `editor`.

Use `vamp context Post --field title --explain --json` before a field edit.
Read `data.focus` for the test argument vector, action names, effects and
source positions. A declaration matches a field reported by Blood. A
`possible` hit is a whole-word match to review. The first page favors one
location in each file. Repeat the query with `--cursor VALUE` while
`remaining` is positive. Start again if a source or registration changes.

The default Post answer fits in 12 lines and its JSON fits in 2 KiB on the
two-resource fixture. Missing files or a failed build mark the map incomplete
and suggest a full check. The CLI reads files afresh and omits source text.
From the framework root, use `vamp context --command 'generate scaffold'`
to locate the command registration, planner, templates and tests without
starting an app.

Use `vamp routes --resource Page --limit 5` to narrow a list, `vamp stats` for counts and `vamp about` for versions. The default route limit is 25. Choose 1 through 100. `truncated` counts omitted routes. A failed build returns its diagnostic and marks the result incomplete. The CLI includes only conventional paths it can find and skips the old binary.

## Find and check an editor behavior

In a new full-stack app, start with an editable text field and preview the
binding before applying it. Skip scaffold generation if Post already exists.

```sh
vamp generate scaffold Post title:str
vamp generate behavior TitleFeedback --resource Post --dry-run --json
vamp generate behavior TitleFeedback --resource Post
vamp check
vamp test test/title_feedback_tests.blood
vamp context Post --explain --json
vamp docs interactivity
```

Inspect `data.behaviors` for the selected resource. Each entry names the
frame, owner view, declaration, input, output, hint rule, focused test and
required host capabilities. The default context omits these details.
The generated hint starts neutral. Bind the app's own rule in
`app/behaviors/title_feedback.blood` and add its cases to the focused test.
Keep the HTML form usable without a browser host. Server validation decides
whether to persist a write.

Both `vamp check` and `vamp check --changed` verify registered bindings after
the Blood check. They read the generated registration and declaration
without executing application code. For `VAMP_BEHAVIOR_BINDING`, follow the
reported path. Keep one keyed entry per editor in `config/behaviors.blood`.
In `app/views/posts.blood`, restore `let binding = editor_behavior("Post")`.
Pass `local` as the fifth argument of the matching text control. Keep
`$attrs` on the form and `$feedback` inside it. Both local target names
come from the registered binding. If the generator
reports `app_edits`, review the change in that view. Run the checks again.

Scaffold text fields default to a required textarea. When the server
should handle blank values, keep `local` in the fifth position and pass
an explicit presentation as the sixth argument. For example, the
generated Journal uses a single-line title and a multiline body.

```blood
let fields = [
    vamp_web.form_control("title", .Text, values[0], invalid == "title", local, .ServerLine("Enter a title.")) ?? return http.Response.status(500),
    vamp_web.form_control("body", .Text, values[1], invalid == "body", local, .ServerArea("Enter the body.")) ?? return http.Response.status(500),
]
```

Both controls keep their label and local binding. A rejected field
gets focus and references its escaped error message. Supply a literal
message in a generated view so the binding checker can read the call.

Generate one behavior per scaffold editor. Existing apps without a
`config/behaviors.blood` registry still generate ordinary forms. To opt
in, copy that file from a new full-stack app with the same namespace.
Preview generation and apply the returned view guidance by hand. Run
`vamp destroy behavior TitleFeedback --dry-run` before reversing the
change. The generator leaves edited files in place.

## Create an independent app

Run `vamp new garden` in a terminal to choose a project and a browser
target. Like `vamp update`, the wizard uses `--local WEB`, then `VAMP_WEB`,
then the checkout containing the Linux CLI built at `framework/tmp/bin/vamp`.
If none is available, the wizard also checks `framework/web` and `web` in
the current directory.

| Choice | Command for CI and agents | Output |
| --- | --- | --- |
| Full stack (default) | `vamp new garden --full-stack` | Server, SQLite and a Blood WebAssembly package |
| Full stack with Hemocortex | `vamp new garden --full-stack --hemocortex` | The same application with explicit SQLite, embedded and standalone provider selection |
| [Static site](STATIC.md) | `vamp new coast --static` | Typed views, routes and a static exporter for `dist/` |
| JSON API | `vamp new catalog --api` | A service for independently managed clients |

Use `--no-wasm` with full stack to keep just HTML and CSS, or `--wasm`
with a static project to include the browser package. HTML projects ship
precompiled Tailwind and daisyUI styles. The optional `vamp add daisyui`
extension adds typed components. An explicit mode, redirected input or
output, `--dry-run` and `--json` all skip the prompts. Legacy unattended
commands without a mode retain the HTML-only server starter. Always pass
the desired mode in scripts so a preview matches your next command.

Build `vamp` as above. From the parent of a new app directory, use the
absolute paths to the executable and the web package. For example, with
`vamp` on PATH and `WEB` pointing to this checkout's `framework/web`, run

```sh
vamp new garden --full-stack --no-wasm --local "$WEB" --dry-run --json
vamp new garden --full-stack --no-wasm --local "$WEB"
cd garden
vamp check
vamp test
vamp build
vamp db prepare
vamp server --port 0
```

The starter has an empty route registry plus `/assets/vamp.css`. It includes
Tailwind and daisyUI, a short AGENTS.md and a project-local Vampiric skill.
The CLI copies the web and sibling server packages into `vendor/` as independent
Blood workspace members. It locks dependencies, checks the staged project and
runs the boot tests before publishing. Track package.lock and generator receipts.
No database is created by the generator.

Use a new destination. Preview never invokes Blood or creates the directory.
Generation requires a local source checkout until a release dependency is pinned.
For template maintenance, edit `templates/app/*.in` or its subdirectories and
run `blood run tools/templates/main.blood` from the repository root. Add
`-- --check` to detect a stale bundle. The packer takes both stylesheets
from the journal so generated applications work without an asset build.

## Upgrade a generated application

On Linux x64, run `vamp update` to install the
[latest published release](https://github.com/maplepreneur/vampiric-web/releases/latest).
Inside a generated app this also updates its runtime and template. Commit
or back up your app first, including `vendor/`, `package.lock` and
`.vamp/generators/new.json`.

```sh
vamp update --dry-run
vamp update
vamp doctor
```

| Command | What changes |
| --- | --- |
| `vamp update --dry-run --json` | Checks GitHub and previews the proposed installation and app changes. Downloads and runs a verified candidate in a temporary directory when needed. |
| `vamp update --cli-only` | Installs the CLI and its bundled libraries. Use this anywhere to leave app files alone. |
| `vamp update --offline` | Updates just the app from the installed distribution or `VAMP_WEB`. The older `vamp app update` command also uses this local path. |
| `vamp update --local /path/to/framework/web` | Uses a matching local checkout for the app and skips the GitHub check. |

**What gets installed.** The updater uses `curl` over HTTPS and requires a
writable directory containing the `vamp` launcher. It checks the asset size
and SHA-256 against GitHub’s release metadata, verifies every archive member
against the bundled manifest, and checks the executable’s version. This
trusts the project’s GitHub release and the local toolchain. A source build
without a bundled runtime installs the distribution even at the same version.
An up-to-date distribution skips the download and still checks the app.

New versions go under `.vamp-releases/` beside the launcher. Vampiric switches
the launcher atomically and prints the path of its saved predecessor. If an
app upgrade fails, the updater restores the previous launcher. To roll back
manually, move the saved file or link back over the launcher and restore your
app backup. Keep the corresponding version directories while you need them.
No shell configuration changes are required. Use `vamp docs upgrade` for help.

**Review the plan.** `vamp update --dry-run --json` lists paths, operations
and conflicts without invoking the compiler. Both runtime packages must match
the CLI. A runtime refresh can add, replace or retire Blood files owned by the
generator under `vendor/vamp_web` and `vendor/vamp_server`. An edited or
untracked file there stops the upgrade. Move custom code into the app or an
extension, restore the original, and preview again. Downgrades, major-version
jumps and unknown templates are refused.

**Apply and verify.** When changes are needed, Vampiric stages a copy, checks
the frozen dependencies, runs tests and builds a release for the app’s target.
Keep Blood 0.0.24, Clang and the locked dependencies available locally.
HTML apps need their compiled
CSS and WebAssembly apps need the tools listed by `vamp doctor --browser`.
The CLI rechecks inputs before publishing and writes the receipt last. Your
extension pins, editable starters, data and existing build outputs stay in
place. Run a repeat preview to confirm the update and rebuild for deployment.

Template 1 apps also receive the template 2 boot fix for padded database
paths, a regression test and a guide link in an unmodified `AGENTS.md`.
Reconcile boot edits first. Database preparation remains separate. Review
`vamp db status` and use `vamp db prepare` only when required. To revert,
restore the saved app tree, including the lockfile and receipt, and use its
matching CLI.

### Shipping the next version

Keep the CLI, web and server package versions in sync. Build and verify the
[release archive](../../tools/package_cli/README.md) from a clean checkout.
Publish the matching `vamp-X.Y.Z-linux-x64.tar` asset on the `vX.Y.Z`
GitHub release before marking it latest. Use a new version for each build.
A runtime-only
release can use the existing update path. If generated boot code must
change, add a reviewed transition in `update.blood` and a previous-version
fixture before raising `APP_TEMPLATE`. Keep the receipt format version
separate. From `framework/`, run the following checks before release.

```sh
blood test --engine native vamp/update_tests.blood vamp/update_runtime_tests.blood vamp/update_verification_tests.blood
blood test --engine native test/update_smoke_tests.blood
```

## Generate a resource with a composite key

```sh
vamp generate resource Membership tenant_id:i64 user_id:i64 --key tenant_id,user_id
vamp generate resource Assignment tenant_id:i64 user_id:i64 job_id:i64 title:str --key tenant_id,user_id,job_id --parent membership
vamp generate scaffold Enrollment tenant_id:i64 user_id:i64 title:str --key tenant_id,user_id
vamp db migrate
vamp test
```

`--key` takes two to four distinct required `i64` fields in identity order. The generated model replaces the synthetic ID with a typed key and a primary key over all parts. Only positive decimal values are accepted. Pass the entire key and an explicit access predicate to scoped model operations. Public readers deny access until you change the policy. A linked resource requires the registered parent's complete key as its ordered prefix. Its generated joins check both scopes and its migration declares one multi-column foreign key.

An Enrollment at `/enrollments/4/7` has the same identity in its links, fixture, `/editor/enrollments/4/7/new` and `/editor/enrollments/4/7/edit`. The local editor reads identity only from the path and rejects identity fields in the body. Its fixed local access policy is for development. Restrict both creation and existing-row access to the authorized tenant before exposing any editor elsewhere.

Composite support is limited to generated resources and standalone HTML scaffolds. Keep `--parent` on a resource, use one immediate parent and avoid ordinary references, generated tasks, API or field generators on this model. With no `--key`, the existing single-ID convention applies.

## Reverse a generation

Use `vamp destroy scaffold Post --dry-run --json` in an app before applying the same command without `--dry-run`. The CLI reconstructs the original generator output from its receipt, checks ownership and refuses changed files or shared registrations. It checks the remaining app in a temporary workspace before making any deletion. Only the newest migration can be removed and only while pending in the default development database. A preview leaves that database check for apply time. No rollback or SQL deletion occurs.

## Inspect a derive

Run `vamp expand PostInput --json` inside an app to see the declaration and derived members. Add `--full` to include the implementation source. `vamp_web.FormFields` reads the required string, integer and Boolean fields on the input type. It leaves authorization, storage defaults and validation to the named application functions.

## Publish a local asset bundle

From the app root, list browser-ready files in `app/assets/manifest.json`.
Use an array of exact, relative names, for example
`["vamp.css","art/cover.png","fonts/reader.woff2"]`. Copy the image and font
to those paths under `app/assets/`. Names are case sensitive. Regular CSS,
PNG, JPEG, WebP, GIF, AVIF, WOFF, WOFF2, TTF and OTF files are supported.
Do not add scripts, SVG, source maps, or credentials. The source is private
until named in the declaration.

`vamp.css` names the precompiled Tailwind and daisyUI stylesheet shipped in
`public/assets/vamp.css`. The corresponding `app/assets/vamp.css` is its
build recipe. Vamp copies ready-to-serve bytes and does not run CSS plugins.
An app without a declaration uses only the shipped stylesheet.

```sh
vamp assets build --json
vamp assets build
vamp assets clean --json
```

Build computes a SHA-256 filename for each distinct file and extension.
Names in `public/assets/manifest.json` sort by logical name, independent
of declaration order. A failed build leaves the previous manifest active.
A successful rebuild records replaced files as expired. Clean checks
ownership and content before removing expired files. It leaves current
assets, unrelated files and the original stylesheet alone. Run clean
after older application instances and cached documents are retired.

### Package the Blood client

`vamp assets build --wasm --json` publishes the [portable v1 client](../client/README.md)
with the ordinary assets in one manifest. Journal already declares the
required workspace members. The flag needs Blood 0.0.24, Clang with wasm32
support, `wasm-ld` (or `BLOOD_WASM_LD`) and `wasm-validate` on PATH.
`vamp doctor --browser --json` checks the compiler and linker separately.
Apps with a generated `clients/browser/main.blood` and its
`// vamp:browser v1` marker use this toolchain for `vamp build`,
`vamp assets build` and `vamp ci`. Their sample module exposes a title
hint through the v1 ABI. A browser host must instantiate the module and
connect DOM events. The server remains authoritative. HTML-only builds
work without the Wasm tools.

When an app [registers a behavior](#find-and-check-an-editor-behavior),
`vamp` stages the checked registry and registered declarations in an
isolated Blood workspace. This path needs no application-owned client
package. The server, views and unregistered files stay out of the build.
All registered definitions must pass `blood check` without platform
capabilities. The v1 host dispatches only `title_feedback`. Other bindings
are checked and included in the registry, pending a host interface that
can select a behavior.

To opt into Journal's blank-title decision, copy
`framework/journal_rules/{package,title}.blood` into `journal_rules/`
in your app. Add `"journal_rules"` to the workspace members and
`Dep { name: "journal_rules", caps: [] }` to the application dependencies.
Run `blood pkg lock`. In `app/behaviors/title_feedback.blood`, replace
the neutral hint with the shared rule.

```blood
priv fn title_feedback_hint(value: str) -> bool {
    journal_rules.check_title(value) is .Blank
}
```

Use the same rule for server validation and add blank and valid cases to
`test/title_feedback_tests.blood`. Run `vamp test test/title_feedback_tests.blood`
before publishing the client.

For an app without registrations using Journal's standalone example,
copy `client/{package,main}.blood`
and `journal_rules/{package,title}.blood` from `framework/` to those same
paths under the app root. Add `"client"` and `"journal_rules"` to the
existing `members` list in `workspace.blood` and run `blood pkg lock`.
Keep the package files as distributed. The two source files implement
the example's title validation. Only those four inputs are staged.
Never put credentials or privileged providers there.

Run the following inside Journal or the prepared app.

```sh
vamp assets build --wasm --json
vamp assets build --json
vamp assets clean --json
```

The first command builds in a private workspace without the application
or server. It runs `wasm-validate`, then checks the seven typed exports,
the unshared memory and the absence of imports and a start function.
It does not execute application code. The integration test separately
calls the version export in Wasmtime. An unavailable linker reports
`VAMP_WASM_LINKER`. A rejected interface reports `VAMP_WASM_ABI`.
Failure leaves the previous manifest active.

The optional file takes one of the 256 entries and shares the 16 MiB
bundle limit. Keep `vamp.wasm` out of `app/assets/manifest.json`. Only
the fingerprinted URL serves the module. Pages still request zero Wasm
bytes by default. The [dedicated WebKitGTK test host](../../tools/webkit/README.md#test-the-packaged-client)
recognizes Journal's opted-in Post forms. A missing or incompatible module
leaves ordinary submission in place.
The second command retires the module. The third removes unchanged
retired files, so wait for old readers to finish before cleaning.

To verify publication from `framework/`, run
`VAMP_TEST_WASM=1 blood test --engine native test/wasm_assets_tests.blood test/behavior_wasm_tests.blood`
with the build tools and Wasmtime installed.

## Read-only API applications

From the framework workspace, run `vamp new catalog --api` to vendor
the local `web` and `server` packages. In another working directory, supply
`--local /path/to/framework/web`. Add `--dry-run --json` to preview the files.

An API app keeps the migrations, tasks, health probes, agent instructions
and boot tests. It omits the direct HTML dependency, CSS, view directories
and editor startup. Its declaration lives in `config/api_only.blood`.
The framework still uses HTML internally for shared full-stack utilities.
Use `vamp routes --json` for runtime routes and `vamp api schema` for the
version 1 wire contract. The latter exports only declared API endpoints.
Use `vamp api schema --json` to read the same object under `data.api`
in a CLI envelope. Neither command needs a running app or a database.

## Generate a desktop reader

In a full-stack application with a `Post` scaffold that declares `title:str` and
`body:str`, run `vamp generate api Post`, then `vamp generate client desktop --dry-run --json`.
Review the proposal, apply without `--dry-run` and run `blood pkg lock`.
The [native reader guide](NATIVE.md) covers platform libraries, local testing,
public fields, keyboard navigation and cancellation.

## Package a native release

From a generated Linux x64 application run `vamp doctor` and `vamp build --release --json`.
Use the relative `data.binary` path to find the bundle in `tmp/releases/`.
Move that entire version directory. Keep the executable, `release.json`
and fingerprinted assets together. Launch from the moved directory with a writable,
absolute database path outside the bundle. For an application named garden run

```sh
bin/garden db migrate --database /data/garden.sqlite3
bin/garden server --port 3000 --database /data/garden.sqlite3
```

Run migration once as an explicit operation before bringing up the loopback
listener. Check `/up` and `/ready`. The server refuses `--editor` and ignores
the development asset switch. The release directory includes neither the
database nor the compiler. Keep credentials out of source and public assets.

Packaging stages the pinned workspace in a private directory, validates vendored
versions, builds with the frozen lock, checks migration order and hashes the
payload before promotion. Inspect `release.json` for target, schema, package
versions, byte sizes and SHA-256 digests. Failed builds leave earlier directories
intact. The image plan records a pinned runtime, UID, library and volume
requirements. Container rehearsal belongs to P06. Only native Linux x64 has
passed the moved-bundle exercise. The image plan does not deploy anything.

## Check translations

Run `vamp locales check` inside the journal app. The command reads the
compiled app metadata without opening the database. It checks declared
view keys, duplicates and placeholders in the English and French catalogs.
A failure reports `VAMP_LOCALE`, the source view, stable key, language and
issue. Use `vamp locales check --json` for the same result and a key count.
An application with no registered catalogs reports that explicitly.

Declare the view keys in `config/locales/catalog.blood`, translate each key
in the language files and return `vamp_web.check_locales(keys, catalogs)`
as the optional `locales` field of `vamp_web.Metadata`. Read
[locales and civil time](../web/LOCALES.md) for placeholder and timezone
handling.

## Find a change without reading every resource

Use `vamp docs change-field`, `vamp docs visibility` or `vamp docs test-selection`.
Search an exact diagnostic with `vamp docs --search VAMP_STALE_FIELD`.
For broken generated route bindings `vamp doctor --json` names the registry,
declaration and repair. It leaves application files unchanged.

New applications provide `config/inspector.blood`. Inspection checks current
sources before building the small metadata entry. `vamp context` runs its
own temporary inspector, including from a read-only app, and removes it
when the query returns. Other inspection commands such as `vamp routes`
still use `tmp/bin/APP-inspect`.

The first reader reuses Blood's `vamp-inspect` slot. Overlapping readers
take the first idle numbered slot so one command cannot cancel another.
Blood releases the file lock on exit. Empty lock files stay in
`$XDG_CACHE_HOME/vamp` or `$HOME/.cache/vamp`, one per simultaneous reader
at peak use. A compile error returns incomplete context without stale routes.
Older workspaces use the ordinary entry for metadata. The
[scale exercise](../../bench/agents/README.md#how-much-context-does-a-growing-application-return)
shows how to compare one resource with 100 using native Blood tests.

## Process background jobs

After generating a job and migrating, run `vamp jobs work --once` to
try one delivery. Use `vamp jobs work` in a separate process to poll.
Stop that process with Ctrl-C or SIGTERM. Inspect the latest 50 jobs
using `vamp jobs list --json`. Select a non-default queue with
`--queue NAME` on work and list. After correcting the cause, return a
parked job to the queue with `vamp jobs retry ID`. See
[leases and replay](../web/JOBS.md#run-work-separately-from-http)
for the transaction boundary and duplicate delivery precautions.

Run `vamp generate schedule PublishPost` for a registered job, then
`vamp db migrate`. Review `app/jobs/publish_post_schedule.blood` and
run `vamp jobs tick --json` once per external timer invocation. See
[UTC schedule semantics](../web/JOBS.md#schedule-recurring-work) before
starting the separate `scheduled` queue.

For multi-step local work, run `vamp generate workflow PublishPost`,
then `vamp db migrate`. The generated
[workflow](../web/JOBS.md#resume-a-job-in-bounded-batches) shares the
original handler and resumes from the last committed cursor.

## Preview a weekly email

Run `vamp generate mailer Digest`, `vamp db migrate` and
`vamp mail preview Digest weekly`. See the [mail guide](../web/MAIL.md)
for the recording provider, consent checks and queue examples.

## Mount a reader engine

From a generated HTML app with the engine-aware route table, run
`vamp generate engine Reports --dry-run --json`. Apply without the preview
flag. The registry gains an isolated reader called `ReportsEngine`.
A host model called `Reports` can coexist. Check the route table with
`vamp check` and look up `vamp context --route 'GET /reports' --json`.
Use `vamp test app/engines/reports/engine_tests.blood` for its HTML,
typed client, missing detail and origin policy.

Change only the prefix in `app/engines/reports/routes.blood` to move the page
and both `/api/v1/items` endpoints. The handler and API sit in the adjacent
`controller.blood`. The fixture uses a constant public record. Replace its
reader in `model.blood` with an authorized projection before using real data.
Do not edit the route helper namespace when moving the prefix. A reserved
path, duplicate helper or duplicate resource must fail `vamp check`.
The host owns the listener, request limits and deployment.

Both `vamp check` and `vamp check --changed` read the generated declarations
without compiling or launching the application inspector. Keep the mount as
a literal `vamp_web.EngineMount { prefix: "/weekly", scope: "reports_engine" }`
in its generated route function. Keep the namespace tied to the directory.
The static check composes host readers, editor routes, stream paths, typed
API routes and engine mounts in registration order. Computed mounts or routes
that do not follow those declarations require a manual route review.
`vamp routes` and `vamp context` still use the application inspector.
