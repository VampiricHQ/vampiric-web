# One development workflow

[Vamp CLI](https://github.com/VampiricHQ/cli) aims to be the [Vite+](https://viteplus.dev/guide/)
of the Blood ecosystem. Its [roadmap](https://github.com/VampiricHQ/cli/blob/main/ROADMAP.md)
includes managing Blood versions and deploying to Vampiric Cloud. This guide
covers the Web workflows available in the separate CLI today.

Blood handles execution, assertions, providers and compiler caching. Vamp CLI
discovers Web apps, selects routes and tests, and helps isolate test environments.
An extension can supply fixtures or adapters without registering another runner.

## What works in a Web app

| Task | Vampiric command | Behavior |
| --- | --- | --- |
| Start developing | `vamp dev` | Compiles and restarts on changes. A broken build leaves the last good server running. |
| Watch tests | `vamp test --watch` | Runs on startup and repeats on saves. Use an explicit watch flag so one-shot scripts continue to terminate. |
| Focus on a failure | `vamp test --list -k draft`, `vamp test --failed` | Select by file or name, use `--exact` with a qualified name, or rerun saved failures. `--fail-fast` stops the current run early. |
| Trace a request | `vamp context --route 'GET /posts/42'` | Locates the resource, controller, model and tests. Inspect the relevant changes before expanding scope. |
| Publish assets | `vamp assets build` | Fingerprints declared files. The optional `--wasm` path builds the Blood client when its prerequisites are installed. |
| Check affected tests | `vamp test --changed --list --json` | Explains selected suites and fallbacks. Omit `--list` to execute. Shared code can require the whole suite. |
| Check static rules | `vamp check --lint` | Runs Blood checks, app binding verification and lint. Does not rewrite source. |
| Install a package | `vamp add permissions --dry-run` | Preview setup offline. Remove the flag to resolve and check the package in an isolated copy. |
| Explain an error | `vamp explain type_mismatch` | Read repair guidance. For a concrete failure, `vamp check --json` provides a bounded agent prompt for recognized errors. |
| Verify a change | `vamp ci` | Checks toolchain, lock, types, bindings, lint, tests and build. `--system` adds the configured browser run. |
| Package an app | `vamp build --release` | Produces the framework's release bundle. Test its runtime profile separately. |

## Decisions and limits

* [Vitest's CLI](https://vitest.dev/guide/cli) distinguishes watching from
  single runs and supports file and name selection. Vampiric uses Blood's
  name matching and explicit app-relative paths. Watch reruns that selection.
  Use the existing route or changed-file selectors to narrow it. This does
  not implement Vitest's JavaScript import graph, snapshots or coverage UI.
* [Vite+ checks](https://viteplus.dev/guide/check) include formatting, lint
  and type checks. Blood 0.0.30 reports that formatting is unimplemented.
  Keep formatting out of the check until the pinned toolchain provides it.
* Keep assets on the existing Blood manifest. The development server can
  restart after edits. It cannot hot-swap a browser component while retaining
  the page's state. Asset publication expects ready-to-serve files, so
  plan application stylesheets and interactive widgets separately.
  A future refresh feature should use the existing browser client and
  preserve unsaved forms across rebuild failures.
* Keep debugging in the same workflow. Start with a reported file and line.
  Use `vamp context`, `vamp doctor` and `vamp test --failed`. For a pure
  test, Blood's local `blood test --trace TEST` can show VM execution.
  Inspect trace data locally because arguments may contain sensitive values.
  The task console does not offer native breakpoints or an arbitrary evaluator.
* Keep browser tests opt-in. Generated application tests run as Blood tests.
  The framework's `vamp_test` package is an independent acceptance harness,
  with its own fixtures. Apps can test HTTP and SQLite without depending on
  this repository's internal fixtures.

See the [CLI guide](https://github.com/VampiricHQ/cli/blob/main/README.md#edit-test-and-debug) for
exact commands and the [membership example](../examples/memberships/README.md)
for a working project.
