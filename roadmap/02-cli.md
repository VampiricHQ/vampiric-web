# One command line for builders and agents

These completed tasks record how the Web commands began. [Vamp CLI](https://github.com/VampiricHQ/cli) now owns the executable and generators. The historical `framework/vamp/` paths below are relative to the CLI repository root. Keep app logic in the compiled app so a global tool never has to interpret a model.

## C01 Build the command registry and response contract

- [x] Verified help, discovery, version, exit codes and machine output outside an app. See [CLI usage](https://github.com/VampiricHQ/cli/blob/main/README.md).

**Requires** F01

**Files** `framework/vamp/{main,commands,output,commands_tests,output_tests}.blood`, package manifest and lock, `framework/test/cli_smoke_tests.blood`.

1. Make one typed registry with command path, usage, description, argument spec, app requirement, mutating flag, examples and handler. Use a sorted projection for discovery and reject duplicate keys during tests. Register only `version`, `help [COMMAND]` and `commands`. Map `--version`, `--help` and per-command help to those handlers.
2. Verify [cli.Command](https://github.com/anomalyco/blood/blob/v0.0.24/skills/blood/examples/cli/main.blood) with the pinned compiler. Add its dependency via `blood pkg add cli` if required. Pass an argv vector to a pure dispatch function. Resolve the longest registered path, handle global flags once, then parse typed leaf arguments. Do not require app boot for help.
3. Define one result type and two renderers. In JSON mode print exactly one UTF-8 JSON document plus newline on stdout. No colors, banners, timestamps or prompts. Example successful result follows.

   ```json
   {"v":1,"ok":true,"command":"version","data":{"version":"0.0.1"},"errors":[],"next":[]}
   ```

4. Use stable error codes with message and optional app-relative path, one-based line, column and hint. `next` holds suggested command strings, never evaluated automatically. Exit 0 on success, 1 on failed checks or runtime errors, 2 on usage errors, 3 on a refused change or conflict. Keep raw subprocess logs off stdout. Long-running commands emit a single terminal summary in JSON mode, with readiness and progress on stderr.
5. Test a typo, extra option, missing value, no arguments, nested help and unknown command with `--json`. Include one nearby suggestion. In a native Blood test build `vamp.main` into a temporary directory as `vamp`, prepend it to that child's PATH and run from a second empty directory. Parse JSON with the standard library, assert exit status and no writes.

**Verify** `cd framework && blood check && blood test vamp/ && blood test --engine native test/cli_smoke_tests.blood`. Two `vamp commands --json` runs match byte-for-byte. `vamp help version` succeeds outside a project and `vamp versoin --json` exits 2 with a correction.

**Stop** Keep the registry descriptive. No plugins, implicit network calls, or unimplemented commands returning success.

## C02 Make check, test and native build predictable

- [x] Verified app resolution, filtered tests, redacted diagnostics and atomic builds in [native CLI tests](../framework/test/cli_smoke_tests.blood).

**Requires** C01

**Files** `framework/vamp/{commands,project,toolchain,toolchain_tests}.blood`, `framework/test/cli_smoke_tests.blood`, `framework/journal/package.blood`.

1. Register `doctor`, `check`, `lint`, `test [PATH] [-k TEXT]`, `test --list`, `test --failed` and `build`. Starting at the working directory find the nearest app package, resolve its declared entry and the enclosing workspace when present. Require an unambiguous app. Use a supported manifest reader where available. If unavailable accept a constrained generated manifest and reject unsupported shapes with the offending path.
2. Write a process runner behind a test provider. Pass executable, individual argv values, explicit working directory and a limited environment. Keep output bounded and handle cancellation. Create a disposable journal copy under a path containing spaces. Add a passing and a deliberately failing test in its own `test/posts_tests.blood` if J02 is absent. Never break the checked-in journal. `doctor` reports active Blood pin, compiler presence, native linker, lockfile and project root without dumping environment values.
3. Record the pinned compiler's exit codes and sample diagnostics. Delegate to `blood check`, `blood lint`, `blood test` or `blood build ENTRY -o OUTPUT`. In the framework workspace scope targeted checks to the app member. Explicitly target `test/posts_tests.blood` when requested. Never turn an empty selection into a passing result. Preserve replay tokens and provide a command for the failing test.
4. Adapt supported machine output such as `blood --json check` to the C01 envelope. Test the actual shape before depending on it. For unsupported formats return the child status and a bounded, redacted diagnostic. Keep the compiler's original file and line. Summarize passing checks with counts.
5. Build the app to a temporary sibling of `tmp/bin/APP`. Replace the last good executable only after a successful build. Ignore generated binaries. On failed build return failure and never launch an old binary as the new build.

**Verify** `cd framework && blood test vamp/toolchain_tests.blood && blood test --engine native test/cli_smoke_tests.blood`. Run the built CLI inside journal. Check doctor, list, focused test, zero matches, syntax error, missing compiler and failed build preserving the previous executable. Exercise both human and JSON modes.

**Stop** Avoid shell interpolation and a second compiler cache. Leave app startup and watch mode for later cards.

## C03 Start the compiled app and restart on edits

- [x] Verified [server commands](https://github.com/VampiricHQ/cli/blob/main/README.md), cancellation and rebuilding through real child processes. A failed rebuild keeps the serving child alive.

**Requires** C02 J04

**Files** `framework/vamp/{commands,server,server_tests}.blood`, `framework/test/journal_smoke_tests.blood`, `framework/journal/{main,config/app}.blood`.

1. Register `server [--port N] [--database PATH] [--editor]` with defaults 127.0.0.1, port 3000 and app-local `tmp/development.sqlite3`. Resolve paths from app root. Reject invalid ports, unknown flags and a missing database with a focused migration hint. Keep editor opt-in.
2. Build via C02 and forward J04's internal arguments. Pass through the resolved readiness port, bind failure, logs, exit code and shutdown signal. Bound startup and graceful shutdown. Reap the child on every exit path.
3. Implement `dev` by reusing server and a small watcher over source, views, config and manifest inputs. Coalesce quick edits. Skip output, lock state, databases and temporary files. Build before stopping the old process. On compilation failure leave the old process running with a clear stale-build warning. On success drain, restart, then signal readiness again.
4. Extend the J04 driver to run the same requests through a CLI process. Exercise a compile failure, repair, repeated saves and shutdown during rebuild.

**Verify** Run `cd framework && blood test vamp/server_tests.blood && blood test --engine native test/cli_smoke_tests.blood` after adding a server case to the harness. Run `vamp server --port 0` with a migrated temporary database, stop and rebind. Assert one child serves the new code after reload.

**Stop** Keep rebuild and restart explicit. S08 owns worker and live transport flags.

## C04 Give schema operations one entry point

- [x] Verified [database commands](https://github.com/VampiricHQ/cli/blob/main/README.md) through a compiled app, including idempotent seed and history mismatch detection.

**Requires** C02 J04

**Files** `framework/vamp/{commands,db,db_tests}.blood`, `framework/web/migrate.blood`, `framework/journal/{main,db/migrations,db/seeds}.blood`, `framework/test/cli_smoke_tests.blood`.

1. Implement `db create`, `db status`, `db migrate`, `db prepare` and `db seed`. Resolve environment and database once as in J04. Normalize project-relative paths and keep test files separate. Use app dispatch to read the real migration registry. Report the effective environment before a write.
2. Status must not create a missing database. Return the ordered migration ID, name and state for each registration. Detect missing, duplicate, reordered or changed applied entries before any write. Inspect [sql.migrate](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/README.md#migrations) and preserve its mismatch errors.
3. Make create idempotent and prepare mean create if absent then apply pending versions. Run seed only by explicit command with idempotent fictional rows. For concurrent prepare attempts serialize on the database and recheck state, or fail one cleanly with a retry hint.
4. Exercise a failing second migration, verify the first is still applied, then correct only the unapplied version. Support status checks against a fresh disposable target for safe generator reversal.

**Verify** `cd framework && blood test vamp/db_tests.blood && blood test --engine native test/cli_smoke_tests.blood`. In the temporary app run `vamp db status --json`, `vamp db prepare` twice and `vamp db seed` twice. Verify the second runs create no duplicates. Tamper with a copied applied migration and confirm an explicit failure.

**Stop** No rollback command without an explicit inverse. Never infer destructive SQL, silently recreate a database or run seeds when a web process boots.

## C05 Answer a focused question about the app

- [x] Verified [context and inspection](https://github.com/VampiricHQ/cli/blob/main/README.md#find-the-code-behind-a-request) against the app router. Post context stays within 2 KiB and suggests its focused test.

**Requires** C02 J05

**Files** `framework/web/metadata.blood`, `framework/journal/{main,config/routes,db/migrations}.blood`, `framework/vamp/{commands,inspect,inspect_tests}.blood`, `framework/test/cli_smoke_tests.blood`.

1. Have each route declaration contribute its method, pattern, name, handler and editable origin at registration time. Associate a resource with its model function, view, migrations and focused tests. Reuse the declarations that build the real router. Validate collisions. No second hand-maintained route map.
2. Add a side-effect-free app metadata mode. It must skip listeners, migrations, initializers with side effects, jobs and database queries. Index the result by normalized resource and method/path. Exclude runtime values, credentials, cookies, full source and records.
3. Register `routes [--resource NAME]`, `context RESOURCE`, `context --route 'GET /posts/42'`, `about` and `stats`. Resolve the concrete path through the same router. Return only the matched pattern, relevant symbols, paths, test and suggested next command. Order keys and lists deterministically. Implement `--limit` with explicit truncation counts.
4. When an app will not compile, use naming conventions and existing paths to provide a small fallback clearly marked incomplete. Never present a stale route as verified. Supply the compiler location and a focused check. Unknown names must suggest a nearby resource without printing the whole app.
5. Test with a Post, Page and 100 unrelated fixture routes. Assert that the Post result stays stable and excludes other models. Include a sentinel secret in the test environment and assert it is absent from both output streams.

**Verify** Run `cd framework && blood test vamp/inspect_tests.blood && blood test --engine native test/cli_smoke_tests.blood`. In journal compare `vamp context Post --json` with `vamp context --route 'GET /posts/42' --json`. Both must point to the same editable reader rule and `test/posts_tests.blood`. Require the normal single-resource result to fit 2 KiB for this fixture.

**Stop** No LLM or online index is needed. Keep the fixture budget measurable and report overflow instead of dropping the error or test path.

## C06 Add typed tasks, a runner and an inspection console

- [x] Verified [task invocation](../framework/test/runner_smoke_tests.blood) on a fresh app with strict JSON and independent policies. CountPosts returned zero before publication and one after opt-in. The interactive console and local SQLite shell were exercised in a terminal.

**Requires** G06 C05

**Files** `framework/vamp/{commands,runner,runner_tests}.blood`, `framework/vamp/generate/components.blood`, `framework/vamp/templates/app/`, generated `app/tasks/` and `config/tasks.blood`.

1. Register `generate task NAME` using G05, with a typed argument structure, named function, registry entry and test. Require effects explicitly. Add `tasks` to list names and signatures without executing them.
2. Dispatch `runner NAME [ARGS]` into the built application with the selected environment and the same provider setup as an app command. Parse validated structured arguments, reject extra fields and return C01 errors. Add a read-only sample that counts visible posts.
3. Implement `console` as an interactive shell for named tasks and metadata, including help and exit. Require an explicit invocation for writes. Make noninteractive use go through runner. Provide `dbconsole` by handing the selected local development database to an installed client without putting credentials in argv.

**Verify** Generate `CountPosts`, run `vamp tasks --json` and `vamp runner CountPosts` against G06's fixture of two drafts and one published post. Expect zero before opting into the publishing rule and one after. Test unknown task, malformed input, EOF, missing database client and failure cleanup with `blood test vamp/runner_tests.blood`.

**Stop** No arbitrary source evaluation or hidden startup scripts. Document the console's supported commands.

## C07 Make local documentation and agent guidance searchable

- [x] Verified [the fresh maintainer trial](../framework/test/cases/agent/README.md) and [structured HTTP regression output](../framework/test/scaffold_smoke_tests.blood). Measured briefing bytes only. T03 verified the offline synthetic harness; matched live-model rankings and token savings stay outside the verified claims.

**Requires** G09 C05

**Files** `framework/vamp/{commands,docs,docs_tests}.blood`, `framework/vamp/templates/app/AGENTS.md`, `framework/AGENTS.md`, `framework/vamp/docs/`.

1. Generate a versioned index of small topics from command specs, generator specs and curated recipes. Store topic, summary, example, version and links to related symbols. Fail the docs build on an unknown registered command or duplicate topic.
2. Add `docs TOPIC` and `docs --search TERM`. Prefer exact names, then deterministic prefix matches, returning at most five suggestions. Return one short answer for a direct hit with optional deeper links. No source dump, background network access or external model.
3. Keep the framework guide and generated app guide separate. Reuse L01's contributor guide. The first maps web, CLI, templates and tests. The second explains where to edit a rule, find a route, preview generation and run focused checks. Cap each default guide at 40 lines. Never overwrite a user-edited guide.
4. Feed the output of `vamp context Post`, `vamp docs scaffold` and the generated guide to an agent without this roadmap. Give it the draft bug and record missing information for the evaluation suite.

**Verify** `cd framework && blood test vamp/docs_tests.blood`. Check topic ordering and stable JSON for exact, partial and absent topics offline. Generate a fresh app, execute every applicable guide command and assert the guide has no nonexistent paths or commands.

**Stop** Keep the default CLI usable offline. A coding skill and MCP server are optional experiments under T03.
