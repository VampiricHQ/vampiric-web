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
