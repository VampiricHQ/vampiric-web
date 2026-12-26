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
