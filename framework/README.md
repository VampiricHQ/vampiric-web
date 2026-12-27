# Vampiric Web for Blood

Use Blood 0.0.24 and Clang 16 or later. Work from this directory. The workspace pin and package lock travel with the checkout.

- `web/` provides the framework library `vamp_web`. Its version is shared by the executables.
- `test/` provides `vamp_test`, an independent harness with fictional Night Journal fixtures. It never imports the application.

Run `blood check`, `blood lint`, `blood test --list` and `blood test`. Use `blood test --engine native` for native coverage.

## Run the executables

```sh
mkdir -p tmp/bin
blood build vamp.main -o tmp/bin/vamp
blood build journal.main -o ./journal-app
./tmp/bin/vamp
./journal-app
```

The [CLI](vamp/README.md) shows help. With no arguments the journal prints its name and framework version. Both binary paths are ignored.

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
