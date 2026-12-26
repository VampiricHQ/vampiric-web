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

For tooling, add `--json` before or after the command. Read one versioned document on stdout, including on usage errors. `next` contains suggested commands for review. An exit status of 0 means success, 1 means runtime failure and 2 means incorrect usage. Human-readable errors go to stderr.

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

Use a Blood 0.0.24 app with one quoted `name` and an `entry` of `NAME.main`, each on its own line in `package.blood`. Keep the quoted `toolchain` pin there for standalone apps or in the enclosing `workspace.blood` with an explicit one-line `members` list. The CLI accepts this limited layout and asks Blood to resolve dependencies. Each tool invocation has a two-minute deadline and a 4 MiB output limit.

## Run a local app

Use `vamp server --port 0 --database PATH` with a migrated database. The app binds loopback and reports its assigned port. The default port is 3000. Add `--editor` only for the local editing demo.

`vamp dev` accepts the same arguments. It watches Blood, CSS and HTML files, keeps the previous build serving on compiler errors and restarts after a successful build. Stop with Ctrl-C. With `--json`, readiness and progress go to stderr and one final result goes to stdout.

## Manage a local database

From the journal app, run `vamp db status --json` for the ordered migration list. A missing database has pending migrations and stays absent. Run `vamp db prepare` to create the database and apply pending versions. Use `db create` for an empty database, `db migrate` for pending migrations and `db seed` for a fictional draft in a prepared database. Repeating these commands preserves existing data.

The default database is `tmp/development.sqlite3`. Use `--environment test` for `tmp/test.sqlite3`. Each environment reserves its default file. `--database PATH` accepts a custom file relative to the app root or an absolute path. Use separate custom files for each environment. Writes announce the target on stderr before launching the app. If another prepare holds the database lock, retry when it finishes.

## Find the code behind a request

Use `vamp context Post --json` or `vamp context --route 'GET /posts/42' --json` to find the reader rule, view, migrations and one focused test. Follow the suggested test command in `next`. The route selector uses the app router and returns the pattern without concrete parameters. The app reports all declared routes, including optional local editor routes marked with `editor`.

Use `vamp routes --resource Page --limit 5` to narrow a list, `vamp stats` for counts and `vamp about` for versions. The default route limit is 25. Choose 1 through 100. `truncated` counts omitted routes. A failed build returns its diagnostic and marks the result incomplete. The CLI includes only conventional paths it can find and skips the old binary.
