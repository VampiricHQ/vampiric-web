# Working in the framework

Use Blood 0.0.24 for code and tooling. Run commands here at the workspace root.
- `web/` owns reusable web code. Test a helper with `blood test web/<name>_tests.blood`.
- `vamp/` owns the CLI. Check output and exit status in tests before changing dispatch.
- `journal/` owns the example. Keep its reader rule in one model query.
- `test/` owns independent expected values and native integration tests. Never import the app from a fixture.
- `probes/` is for isolated runtime experiments. Keep these routes out of application builds.

Start with the smallest failing test. Use `blood show NAME` to verify a compiler API.
Use `blood test --list` to check discovery, then `blood check`, `blood lint` and `blood test`.
Exercise code that needs an OS or SQLite with `blood test --engine native PATH`.
Build in `tmp/bin/`. Run the new binary from an isolated app directory and remove test artifacts afterward.
For a CLI change, check both human and machine output, including an error path.
For a template change, generate a clean app twice and test the output and the no-op rerun.
Use the command catalog in the parent roadmap for design only. Verify availability in the current build.

Map a resource with the single naming function in `vamp/names.blood`.
Use ASCII PascalCase for models like BlogPost. Use lowercase snake case for fields.
Explicit plural overrides such as people for Person apply to the whole resource.
For BlogPost edit `app/models/blog_post.blood`, then `app/controllers/blog_posts.blood`.
Expect `app/views/blog_posts.blood`, `test/blog_posts_tests.blood` and `/blog_posts`.
Test naming changes with `blood test vamp/names_tests.blood` against the fixed examples.

Use `vamp docs TOPIC` or `vamp docs --search TERM` for local command examples.
The index is built from the registry and the recipes in `vamp/docs.blood`.
Change a command's help and example with its implementation. Run `blood test vamp/docs_tests.blood`.
Edit generated guidance under `vamp/templates/app/`. From the checkout root run
`blood run tools/templates/main.blood`, then run again with `-- --check`.

When generator output changes, review its receipt revision in `vamp/generate/receipts.blood`.
Keep the exact version examples in `vamp/expand_tests.blood` in sync, including composed scaffolds.
Run `blood test vamp/expand_tests.blood vamp/generate/` before committing the generator.
