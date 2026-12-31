# Contributing to Vampiric Web

A small, reproducible example is the most useful contribution at this stage.

Use this repository for the Web framework, runtime and examples. Send changes to `vamp` commands, generators, templates and Blood toolchain management to [VampiricHQ/cli](https://github.com/VampiricHQ/cli). For a change that affects both projects, link the two contributions and document how to test them together.

Use Blood for all project code, including tools, tests, benchmarks and generated application code. Choose a task from the [roadmap](ROADMAP.md). Read its Markdown section directly or print a brief with `blood run tools/roadmap/main.blood -- F01` from the checkout root. Check the prerequisites in the checkout. Include the task ID, failing case, changed paths, checks and outstanding limits in the handoff.

For roadmap edits, keep each ID stable and declare direct prerequisites. Give each task files, ordered steps, a verification command with expected outcomes and a stopping point. Run `blood run tools/roadmap/main.blood -- --check` from the root and `blood check && blood lint && blood test` in `tools/roadmap/`.

- For a design suggestion, describe one action you expected to take, what you tried and where you got stuck. Include the generated file or error message you would like to see.
- For a Blood change, record your compiler version and platform. Run `blood check`, `blood lint`, `blood test` and `blood run` in `examples/visibility`. Include the failing case and the fixed output.
- For a demo change, open [the demo](https://github.com/VampiricHQ/vampiric.dev/tree/main/demo) offline. Try a blank title, publish, return to draft, break the rule, run the checks and reset. Check keyboard navigation and a narrow window.
- For artwork, follow the [brand guide](https://github.com/VampiricHQ/vampiric.dev/blob/main/brand/README.md). Keep the demo self-contained and leave font binaries out of commits.

Use fictional posts. Keep [proposed Web workflows](roadmap/CLI.md) separate from [commands people can run today](https://github.com/VampiricHQ/cli#readme).

## Extension setup

Every extension repository declares its local development needs in a root `setup.blood`. For a package with no local work, use this layout with the package’s namespace. Leave the summary empty and omit `run()`. Vamp finishes installation without asking a question.

```blood
namespace vamp_events.setup

pub const SUMMARY: str = ""
```

For an extension that needs local work, give `SUMMARY` a single line describing the changes. Implement `pub fn run() needs { std.sys.Fs } fails { std.sys.IoError }` below it. Keep the file self-contained. The CLI supplies the entry point and runs the reviewed copy from the generated app’s root. See [Image setup](https://github.com/VampiricHQ/vamp_image/blob/main/setup.blood) and [its tests](https://github.com/VampiricHQ/vamp_image/blob/main/setup_tests.blood).

- Use app-relative paths. Check parents, symlinks and conflicting files before the first write. Preserve existing contents and use owner-only permissions for private data.
- For generated code or configuration, recognize the exact input you support, write atomically and preserve unrelated edits. A second run should leave a configured app alone. Fail with the affected path when a safe edit is impossible.
- Keep dependency grants and required starter files in the CLI’s staged install. Explain how to handle credentials, migrations, system packages and optional services separately. Document the manual steps for users who skip setup or use `blood pkg add`.
- Test a fresh app, a second run after a user edit, a conflicting path and interrupted setup. Run `blood check`, `blood lint` and `blood test` in the extension with Blood 0.0.24.

Submit setup changes for [CLI review](https://github.com/VampiricHQ/cli#maintain-extension-setup) alongside the extension change. Include the reviewed source revision. Maintainers regenerate the bundled scripts and check the diff. Test the [prompt, explicit flags and saved setting](extensions/README.md#local-setup) with that build. Publishing a package alone never authorizes code to run. Update the extension’s README and [Vampiric.dev listing](https://github.com/VampiricHQ/vampiric.dev/blob/main/site/ecosystem/README.md#extension-setup) with what runs and how to verify it.

## Document an extension

Add a tested package to the [extension directory](https://vampiric.dev/ecosystem/#contribute) with a catalog entry in [vampiric.dev](https://github.com/VampiricHQ/vampiric.dev/tree/main/site/ecosystem). To include a usage guide, write `GUIDE.md` in the root of your public `vamp_NAME` repository. Show what the extension adds, a working example and how to verify it. The site supplies the title and install commands.

Push the guide and copy its full commit ID with `git rev-parse HEAD`. In the **vampiric.dev** checkout, add the catalog entry first, then run `blood run tools/extension_guide.blood -- NAME COMMIT` from the repository root. Use the short name without `vamp_`. Paste the printed `guide` field into the entry and include the downloaded Markdown in the same website pull request. Repeat the import to publish changes.

See the [format and review instructions](https://github.com/VampiricHQ/vampiric.dev/blob/main/site/ecosystem/README.md#import-a-markdown-guide) and compare [Vampiric Image’s source](https://github.com/VampiricHQ/vamp_image/blob/main/GUIDE.md) with its [published guide](https://vampiric.dev/ecosystem/image/#guide).

## Run framework tests

For a broad native framework test run, the [optional Blood launcher](tools/native_suite/README.md)
builds Night Journal once per invocation. Generated app tests use an installed
`vamp` on `PATH` or the executable specified by `VAMP_CLI`. From `tools/native_suite/`, run
`blood run -- --slowest 20`. For a single focused test, keep using
`blood test --engine native` with the test path from `framework/`.
