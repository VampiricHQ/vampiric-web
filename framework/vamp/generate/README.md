# Generator contracts

Pass a resource name in PascalCase followed by ordered `field:type[=value]` arguments.
For example, `Post title:str body:str published:bool=false` yields a model at
`app/models/post.blood`, the reader path `/posts` and a false storage default.
Use `--plural people` for `Person`. App names and field names use lowercase
ASCII words joined by single underscores. The primary key `id` is implicit.

The type set is `str`, `i64` and `bool`. Quote strings with spaces as one shell
argument. The first equals sign separates the default. An empty string, zero,
false and an absent default are distinct. Use the typed literal renderer for
the target language. Keep request values in parameterized queries.

Implement a generator as a pure Blood function from `ResourceSpec` to
`Vec<Proposal>`. Register its function and one `CommandInfo` together.
The sample in [spec_tests.blood](spec_tests.blood) is test-only. Discovery
uses the same definition as dispatch. Use `vamp commands` to see installed
commands. No sample generator is shipped to apps.

Run `blood test vamp/generate/spec_tests.blood` from the framework workspace.

## Preview

Generator handlers accept `--dry-run --json`. The CLI reads a snapshot of the
named app files, migrations and receipts. It rejects symlinks, ambiguous path
spellings, non-UTF-8 source and files over 4 MiB. No subprocess runs and no
file is written. Missing files and files omitted from the snapshot are distinct.

A registration targets exactly one pair of comment lines in `config/routes.blood`
or `db/migrations.blood`. Keep the `// vamp:begin routes` and `// vamp:end routes`
lines intact. Migrations use the block name `migrations`. A key like `GET /posts`
is unique within that file. The CLI keeps surrounding hand-written code in place.

Read the ordered `data.changes` array for path, operation and reason. An exit
of 3 means at least one conflict. Inspect the path in `errors` before retrying.
The CLI keeps original and proposed bytes out of both renderings.

Run `blood test vamp/generate/plan_tests.blood` for the preview contract.
