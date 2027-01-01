# Native framework suite

Use this optional Blood 0.0.24 launcher for a broad integration run in
a stable checkout. For cases that create apps, put the separately installed
[Vamp CLI](https://vampiric.dev/cli/#install) on `PATH` or
export `VAMP_CLI=/absolute/path/to/vamp`. Run the following command from this directory.

    blood run -- --slowest 20

To limit a run, pass targets relative to `framework/` and the usual
`blood test` filters after `--`. The launcher supplies `--engine native`
and private Blood slots. Run both examples with the following command.

    blood run -- test/build_tests.blood test/journal_smoke_tests.blood test/target_smoke_tests.blood --slowest 5

The target smoke case requires `llvm-readobj`. Keep optional test gates
such as `VAMP_TEST_PG` and their tools on `PATH` as in a direct run.
`BLOOD_JOBS` controls the compiler worker budget. Use `BLOOD_TEST_PROFILE=1`
to inspect runner phases or `BLOOD_NO_VERDICT_CACHE=1` to force test execution.
The launcher pins both child processes to Blood 0.0.24 with automatic
installation disabled. It runs the build and tests with `--frozen`. It
preserves optional test gates and streams the native runner's output.
Prebuild durations go to stderr. A failed build stops
the run. A failing runner returns its exit status.

## Scope

The launcher builds `journal.main` from the framework workspace with the
frozen lockfile. The binary lives in a private temporary directory owned
by this invocation. The launcher records the canonical workspace and sets
`VAMP_TEST_EXAMPLES` only for its test process. Leave this internal variable
unset when invoking Blood yourself. Each requesting test copies the
journal or external CLI into its own temporary directory and keeps separate working
files, databases, listeners and shutdown checks. The launcher cleans
its directory after the runner exits. Re-run after changing framework
sources.

Generated apps still compile from their own source. Source changes,
broken-fixture tests, lockfile gates, package installation, independent
probes, release targets and browser checks keep their normal paths.
Prefer direct `blood test` from `framework/` for a single test or when
investigating the build itself. The launcher always builds the journal,
even when a filter matches no integration tests.

## Recheck a browser failure in a generated app

Use the same launcher when a nested temporary directory or an installed
CLI might affect the result. Start at the checkout root with Chromium,
matching ChromeDriver and the [Wasm build tools](../../framework/probes/wasm/README.md)
on PATH. Export the offline report once, then select the affected suites.

```sh
(cd bench/report && blood run)
cd tools/native_suite
VAMP_TEST_BROWSER=1 VAMP_TEST_REPORT=1 VAMP_TEST_WASM_BROWSER=1 \
BLOOD_NO_VERDICT_CACHE=1 blood run -- \
  test/browser/keyboard_tests.blood test/browser/report_tests.blood \
  test/browser/wasm_host_tests.blood \
  test/cli_smoke_tests.blood --slowest 8
```

The keyboard and report checks need a working browser. A recognized Wasm
loader rejection counts as a skip only after both ordinary form checks
pass. A browser startup failure is an error. Chromium profiles use short
temporary paths under `/tmp` so the profile sockets fit when the app root
is deeply nested. The packaged CLI and generated applications still use
their own isolated directories.

For the [generated Post journey](../../framework/test/browser/README.md#generated-app-system-checks)
use `VAMP_TEST_SYSTEM=1 VAMP_TEST_SYSTEM_CI=1 blood run -- test/browser/browser_tests.blood`
from this directory. These flags enable both the direct CLI command and
the generated application's CI profile.

## Verify the launcher

Run `blood check`, `blood lint` and `blood test --engine native` here.
From `framework/` run `blood test --engine native test/build_tests.blood`
to exercise copy isolation and rejection of foreign or incomplete runs.
