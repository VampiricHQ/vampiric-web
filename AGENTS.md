# Working on Vampiric Web

- Write all project code in Blood, including tools, generators, generated app code, tests, benchmarks and browser logic. Do not add a second programming language for glue or test runners.
- Use the pinned Blood 0.0.24 toolchain. Check unknown APIs with `blood show`. Run `blood check`, `blood lint` and `blood test` from the package or workspace being changed.
- Read the requested task in [ROADMAP.md](ROADMAP.md) and confirm its prerequisites exist. The optional `blood run tools/roadmap/main.blood -- F01` prints one brief from the checkout root.
- The CLI is `vamp`. Keep proposed commands separate from instructions that run today. Preserve the [application conventions](roadmap/CONVENTIONS.md).
