# Native framework suite

Use this optional Blood 0.0.24 launcher for a broad integration run in
a stable checkout. Run the following command from this directory.

    blood run -- --slowest 20

To limit a run, pass targets relative to `framework/` and the usual
`blood test` filters after `--`. The launcher supplies `--engine native`
and private Blood slots. Run both examples with the following command.

    blood run -- test/build_tests.blood test/journal_smoke_tests.blood test/target_smoke_tests.blood --slowest 5

The target smoke case requires `llvm-readobj`. Keep optional test gates
such as `VAMP_TEST_PG` and their tools on `PATH` as in a direct run.
`BLOOD_JOBS` controls the compiler worker budget. Use `BLOOD_TEST_PROFILE=1`
to inspect runner phases or `BLOOD_NO_VERDICT_CACHE=1` to force test execution.
The launcher forwards the caller's environment and streams the native
runner's output. Prebuild durations go to stderr. A failed build stops
the run. A failing runner returns its exit status.

## Scope

The launcher builds `vamp.main` and `journal.main` from the framework
workspace with the frozen lockfile. Both fresh executables live in a
private temporary directory owned by this invocation. After both builds
succeed, the launcher records the canonical workspace and sets
`VAMP_TEST_EXAMPLES` only for its test process. Leave this internal variable
unset when invoking Blood yourself. Each requesting test copies a fixed
executable into its own temporary directory and keeps separate working
files, databases, listeners and shutdown checks. The launcher cleans
its directory after the runner exits. Re-run after changing framework
sources. An active run keeps its initial two executables.

Generated apps still compile from their own source. Source changes,
broken-fixture tests, lockfile gates, package installation, independent
probes, release targets and browser checks keep their normal paths.
Direct `blood test` from `framework/` still builds each requested example
individually. Prefer that path for a single test or when investigating
the build itself. The launcher always pays for two builds, including
when a filter matches no integration tests.

## Verify the launcher

Run `blood check`, `blood lint` and `blood test --engine native` here.
From `framework/` run `blood test --engine native test/build_tests.blood`
to exercise copy isolation and rejection of foreign or incomplete runs.
