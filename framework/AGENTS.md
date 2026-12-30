# Working in the framework

Use Blood 0.0.24 for code and tooling. Run commands here at the workspace root.
- `web/` owns reusable web code. Test a helper with `blood test web/<name>_tests.blood`.
- [Vamp CLI](https://github.com/VampiricHQ/cli) is a separate toolkit. Integration tests use `vamp` on PATH or the executable named by `VAMP_CLI`.
- `journal/` owns the example. Keep its reader rule in one model query.
- `test/` owns independent expected values and native integration tests. Never import the app from a fixture.
- `probes/` is for isolated runtime experiments. Keep these routes out of application builds.

Start with the smallest failing test. Use `blood show NAME` to verify a compiler API.
Use `blood test --list` to check discovery, then `blood check`, `blood lint` and `blood test`.
Exercise code that needs an OS or SQLite with `blood test --engine native PATH`.
Build in `tmp/bin/`. Run the new binary from an isolated app directory and remove test artifacts afterward.

Use ASCII PascalCase for models like BlogPost and lowercase snake case for fields.
Explicit plural overrides such as people for Person apply to the whole resource.
For BlogPost edit `app/models/blog_post.blood`, then `app/controllers/blog_posts.blood`.
Expect `app/views/blog_posts.blood`, `test/blog_posts_tests.blood` and `/blog_posts`.
Use `vamp docs TOPIC` or `vamp docs --search TERM` for local command examples.
Keep CLI commands, generators, templates and release packaging in the CLI repository.
