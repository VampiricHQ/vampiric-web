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
