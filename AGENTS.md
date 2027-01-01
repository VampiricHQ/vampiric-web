# Working on Vampiric Web

- Write all project code in Blood, including tools, generators, generated app code, tests, benchmarks and browser logic. Do not add a second programming language for glue or test runners.
- Use the pinned Blood 0.0.24 toolchain. Check unknown APIs with `blood show`. Run `blood check`, `blood lint` and `blood test` from the package or workspace being changed.
- Read the requested task in [ROADMAP.md](ROADMAP.md) and confirm its prerequisites exist. The optional `blood run tools/roadmap/main.blood -- F01` prints one brief from the checkout root.
- When a feature or checkpoint is complete, update [ROADMAP.md](ROADMAP.md) and record its checks and remaining work in [the progress log](roadmap/PROGRESS.md). Distinguish local verification from a public release.
- The CLI is `vamp`. Keep proposed commands separate from instructions that run today. Preserve the [application conventions](roadmap/CONVENTIONS.md).
- Keep private application names, dependency inventories and migration plans in the private Obsidian vault, outside this checkout. Use fictional examples and reproducible public fixtures in code, benchmarks, documentation and Git history.

## Find code with Blood tools

Use Blood tooling for this project. Skip RubyMine and JetBrains integrations here.
Work from `framework/` for compiler queries. Ask one focused question first.

- Find a path with `bfd -e blood '^post' journal`. Read a range with `bbat --style=plain --color=never --line-range 18:25 journal/app/data/post.blood`.
- Locate a definition with `bgrep -j1 -nF 'fn visible_posts(' journal/app`. Drop the `fn ` prefix when you actually need every occurrence. Limit the path before expanding scope.
- Check semantics with `blood show journal.visible_posts --sig` or `blood show journal.visible_posts --callers`. Use `blood map 'journal.*' --sig` for unfamiliar modules.
- Filter a machine response with `bjq`. Prefer a precise file, symbol and focused test over pasting entire listings or logs.
- If these standalone tools are absent, use `blood map` and `blood show`. See the [lookup experiment](https://github.com/VampiricHQ/vampiric.dev/blob/main/benchmarks/search/README.md) for setup and comparisons. Reserve GNU grep for the controlled comparison.
