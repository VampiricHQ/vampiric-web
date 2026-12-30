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

For a broad native framework test run, the [optional Blood launcher](tools/native_suite/README.md)
builds Night Journal once per invocation. Generated app tests use an installed
`vamp` on `PATH` or the executable specified by `VAMP_CLI`. From `tools/native_suite/`, run
`blood run -- --slowest 20`. For a single focused test, keep using
`blood test --engine native` with the test path from `framework/`.
