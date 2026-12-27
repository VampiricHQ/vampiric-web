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

## Applying changes

Keep `.vamp/generators/*.json` in version control. Each receipt records the
template revision, normalized fields and defaults, reserved migration number
when applicable, paths, keys and output digests. Never put secrets into
generator defaults. A repeat request must match both the receipt and its
outputs. Manual edits around a registration survive.

Apply acquires an exclusive `.vamp-apply/` directory, rechecks the snapshot,
saves originals, writes the operation journal and publishes the receipt last.
New files use an exclusive hard link from the same filesystem so a late
writer keeps its file. Preview checks the 4 MiB read limit after all insertions.
Replacing registrations requires atomic
filesystem exchange. The operation fails on hosts without this support.
Other Vampiric writers use the same lock. Keep the app tree stable while a
generator runs, especially its parent directories.

If the command returns `VAMP_RECOVERY`, first check whether a generator is
still running. After it exits, compare `.vamp-apply/journal.json` in order
with the matching zero-based `original-N` and `next-N` entries and the
live tree. Save a copy outside the app. Reconcile edits and the receipt
before removing the stale transaction directory and rerunning preview.
Never commit the transaction directory. It can contain application source.

Run `blood test --engine native vamp/generate/apply_tests.blood` for competing
writers, rejected reruns and recovery after injected failures.

## Build one component at a time

Start in an empty app created by `vamp new`. Run each command with
`--dry-run --json` first to review the affected paths. These steps add a
private Post model, read-only routes and tests. The migration stays pending
until you explicitly run `vamp db migrate`.

```sh
vamp generate migration CreatePosts title:str rank:i64=0 published:bool=false
vamp db status
vamp generate model Post
vamp generate controller Post
vamp generate view Post
vamp generate route Post
vamp generate helper Post
vamp generate fixture Post
vamp generate test Post
vamp generate policy Post
vamp check
vamp lint
vamp test
vamp context Post --json
```

The model can read its field list from the migration receipt. Later commands
use the model receipt. Explicit fields must match. A standalone model without
a matching migration needs explicit fields. The route checks for the model,
controller and view before writing either registration. The test requires the
create-table migration. The helper and denial policy are optional. Generating
a policy leaves the reader query untouched. Edit `visible_posts` in
`app/models/post.blood` to specify your app's reader rule.

The [component tests](components_tests.blood) cover registration conflicts,
numbering and edited outputs. Run
`blood test --engine native test/component_smoke_tests.blood` from the
framework workspace to compile and exercise a fresh app.

## Choose a resource or a scaffold

Run `vamp generate resource Post title:str` in a fresh app for a private
model, typed operations, migration, fixture and tests. There are no routes.

Use the following commands in a **different** fresh app for a list, detail,
form and request tests as well. Each generator publishes one receipt. The
preview shows the editable reader function and focused test command.

```sh
vamp generate scaffold Post title:str body:str published:bool=false --dry-run --json
vamp generate scaffold Post title:str body:str published:bool=false
vamp db migrate
vamp test test/posts_tests.blood
vamp context Post --json
vamp server --editor --port 0
```

Open `/editor/posts/new` on the reported loopback address. Save a post
and confirm it stays off `/posts` and `/posts/1`. The form accepts only
required fields with no defaults. The app validates the host, origin and
form token. Unknown, extra and repeated inputs are rejected. Invalid field
values are escaped and redisplayed with a validation message.

To let readers see published posts, first test the desired policy. Edit
`visible_posts` in `app/models/post.blood` and give the editor explicit
publish and withdraw actions. Keep those actions out of general form binding.
See [the executable example](../../test/scaffold_smoke_tests.blood) and
[policy fixtures](../../test/fixtures/scaffold/) for both Post and Page.
A true Boolean value alone never opens a generated reader. Run the example
with `blood test --engine native test/scaffold_smoke_tests.blood`.

### Typed views and forms

The generated reader and editor share `vamp_web.page_layout`. Pass an
`html.Html` value for the body. A model value stays a string in a text or
attribute slot. `vamp_web.reader_row` accepts a local URL, a label and a stable
ID. A bad URL fails before any markup is returned.

Keep form changes in `app/views/posts.blood`. Each `vamp_web.form_control`
binds one declared name, keeps its label associated with the stable ID and
points the first invalid field at its error message. A numeric control uses
text input with a numeric keyboard so an invalid string survives a 422.
A writable Boolean uses a checkbox. Submitting no value for that checkbox
sets it to false. Missing text, repeated keys and undeclared array keys are
rejected. A model field named `token` submits as `field[token]`, separate
from the hidden editor token.

Run `blood test web/form_control_tests.blood vamp/generate/editor_tests.blood`
from the workspace for the shared helpers. The scaffold smoke test submits
the generated forms using a disposable database.

## Register a named task

In a generated app, preview `vamp generate task CountPosts --dry-run --json`
after creating Post. Omit `--dry-run` to write a typed handler under
`app/tasks/`, a focused test under `test/tasks/` and two keyed registrations
in `config/tasks.blood`. Run `vamp test test/tasks/count_posts_tests.blood`.

`CountPosts` calls `visible_posts` with an optional positive ID. The same
convention applies to regular plurals such as `CountBlogPosts`. Other names
such as `InspectEnvironment` start with a read-only environment example.
When changing a task, keep its strict argument type, public signature and
registration test in sync. Read-only tasks run under `sql.ReadOnly`.

## Change a generated app

Run `blood test --engine native vamp/generate/acceptance_tests.blood` from
the framework workspace. This builds the CLI once and repeats the change
in two independent apps. Each run deliberately renames only the model
field `title` to `headline`, checks that the compiler rejects stale callers
and then repairs the views, form binding, fixture and tests.

Use a [forward migration](../../test/fixtures/acceptance/rename.blood.in)
for the stored column. Retain the original migration and its checksum.
The test migrates the existing database, adds a second resource with its own
visibility rule and compares both apps' plans, paths, context and routes.
The original scaffold command must refuse to overwrite the revised app.

## Reader scopes and transactional writes

Generated models start with a single closed predicate in `visible_posts_scope`.
Edit that predicate deliberately. Counts, ordered pages and single-row lookups
use it. `vamp_web.reader_window("title", "title", 25)` validates the sort
and caps the size at 100. Use the first text field as the allowed label or
an empty label for a model without text fields. A leading minus reverses the
sort. Equal labels use the row ID as a stable tie-breaker.

`validate_post(id, input)` runs without a database. `save_post(id, input)`
validates first, then writes in one transaction with delivery disabled. To observe
reader changes, provide a `vamp_web.Events` layer and call
`save_post_with_events(id, input)`. It sends one refresh after commit if
the public projection changed. Override `resource_changed` to handle other
topics. Delivery misses do not roll back committed data.

Check generated cases with `vamp test test/posts_tests.blood` in the app.
The reader test asserts default denial. Update it when changing that policy.

## Associations

Generate the parent first. The child resolves its table through the parent
receipt and checks that the migration and model both use a single integer ID.

```sh
vamp generate resource Post title:str
vamp generate resource Comment post:references body:str --dry-run --json
vamp generate resource Comment post:references body:str
vamp db migrate
vamp test test/comments_tests.blood
```

`post:references` reserves `post_id`, indexes it and restricts deletion
of referenced posts. Use `post:references:unique` for one-to-one records.
A join model uses two marked keys, for example
`vamp generate resource Tagging post:references:join tag:references:join`
after generating Post and Tag. The pair is unique. A chain of references
uses the parent fixture in generated tests.

A foreign key never enters `CommentInput`. Use `create_comment` with the
parent ID and an explicit application predicate. Updates through
`save_comment` preserve the link. Use `comment_post` for a lookup or
`posts_with_comments` to group children in parent order. Each side needs
an authorized SQL predicate without a leading WHERE. Keep request text out
of the SQL source. A page contains at most 100 parents and one child query
per 64 distinct IDs. An empty page skips the child query.

Generate a resource for a reference, then wire its authorized creation to
the editor explicitly. The ordinary scaffold cannot choose a parent policy.
The generated tests demonstrate permitted, hidden and missing links.

## Read-only JSON service

Start with a generated resource, scaffold or model. A separate model and
migration work when both have the same fields. For example, from an app root
with an empty database, run

```sh
vamp generate migration CreatePosts title:str body:str staff_note:str published:bool=false
vamp generate model Post
vamp generate api Post --dry-run --json
vamp generate api Post
vamp routes --json
vamp api schema
vamp check
vamp test test/posts_api_tests.blood
vamp db prepare
```

The API generator reads the recorded model shape and creates
`app/api/posts.blood` and `test/posts_api_tests.blood`. It registers two
GET routes under `/api/v1/posts` and records ownership in
`.vamp/generators/api-post.json`. A repeat preserves identical files and
refuses edits. The model query still denies access by default. Change the
reader policy only with a test and review the explicit `PublicPost` projection.
The generated representation contains the ID and any required text fields
named `title` and `body`. Other fields, references and storage defaults stay
private. Extend the public type and its mapper together. Check `vamp api schema`
before shipping. A model without a migration can generate and check the service.
Add matching storage before querying it.

The generated `PostsApi.Http.Client` uses the same service as the mounted
handler. The test sends invalid and foreign requests through the app, and
uses a typed loopback read when the migration is registered. Run
`vamp context --route 'GET /api/v1/posts/42' --json` to locate the policy,
handler and test. The resource is `Post` in API-only applications and
`PostApi` in a full-stack application so the existing HTML reader can coexist.
Use `vamp destroy api Post --dry-run` to inspect removal of the API alone.

Current full-stack apps place the public record in `shared/posts.blood`.
The capability-free `vamp_public` package lets a [desktop reader](../NATIVE.md)
decode the same type without importing the server. For a public Post with
title and body, preview `vamp generate client desktop Post --dry-run --json`.
After applying, refresh `blood pkg lock`. The receipt names the HTTP route,
editable view and a focused state test. Remove the generated client before
removing its API. API-only apps keep their public record in the service file.

## Add one column without replacing app code

Start with a registered Post model and a migration. Use an explicit storage
default so that rows created before the change still load.

```sh
vamp generate field Post 'summary:str=Pending' --dry-run --json
vamp generate field Post 'summary:str=Pending' --json
vamp db migrate
vamp test test/posts_tests.blood
```

The preview reads declarations and receipts, never live rows. The three
changes are one numbered migration, its registry entry and a field-specific
receipt. Review the separate ordered `data.app_edits` for the model, input
type, validation, editor, form, fixtures and request tests. Wire only the
features the application exposes. The CLI leaves all those files untouched.
Keep the old reader predicate. Render new fields explicitly and escape them.
The editor and view steps apply to full scaffolds. Skip those steps in a
model-only project.

Text, integer and boolean defaults use the generator's normal typed parser.
An exact repeat checks ownership. An edited migration, existing column or
changed default needs review. Use an explicit staged migration for a required
field with no safe default. To rename a field start with
`vamp context Post --field title`, then write a data-preserving migration.
Adding a column never renames another.

### Repeat the handoff

Create a fresh tiny_journal app. Generate a Post scaffold with `title:str`,
`body:str` and `published:bool=false`. Opt into `published = 1` in the
shared reader scope and run the field command above. Copy the
[populated](../../test/cases/field/existing.blood.in) and
[editable](../../test/cases/field/editable.blood.in) cases to
`test/existing_tests.blood` and `test/summary_tests.blood`. The editor
case should fail first. Give the maintainer the app and the field plan.
Require a green suite without changing the two independent cases.

A fresh maintainer used this procedure to wire summary in the five source
and test files named by the plan. All 12 tests passed again independently.
The guide now points out the inline input literals in generated tests.
This is one correctness trial with no recorded token counts.

## Register a local plugin

In a new generated app, create a plugin and inspect its contract.

```sh
vamp generate plugin Reports --dry-run --json
vamp generate plugin Reports
vamp plugin --json
vamp plugin reports --help
vamp docs reports/report
vamp plugin reports summary --json
vamp generate reports/report Sales --dry-run --json
vamp generate reports/report Sales
vamp check
vamp lint
vamp test
```

Edit the pure `reports_summary() -> str` function in `app/plugins/reports.blood`
and its test in `test/plugins/reports_tests.blood`. The generated binding in
`config/plugins.blood` contains a versioned descriptor and the typed function.
Discovery and previews read that binding as data. Only an explicit command
invocation builds the app and calls its registered handler.

Version 1 supports one pure summary and one built-in `typed-report-v1` recipe
per plugin. The recipe writes `app/reports/sales.blood`, its focused test and
a receipt. It accepts exactly two local identifiers such as `reports/report`.
Core names, unknown effects, mounts, different versions, duplicate bindings
and undeclared operations fail validation. Editors can inspect the output of
a recipe even when the handler has a compile error. An identical second apply
reports unchanged files.

Preview removal with `vamp destroy reports/report Sales --dry-run`. Remove
the report before its plugin. Use `vamp destroy reports/report Sales`, then
`vamp destroy plugin Reports`. Modified files require review. Run the full
app suite after removal.

## Override the reader list heading

Use `vamp docs templates` for the offline recipe. Before generating a view or a
single-ID scaffold, create `lib/templates/vamp/reader.index.json` in that app.

```json
{"version":1,"heading":"Latest {{plural}}"}
```

The bundled heading is `{{plural}}`. Version 1 accepts up to 160 bytes of
letters and digits in ASCII, spaces, periods, hyphens, exclamation marks and
the placeholders `{{app}}`, `{{record}}`, `{{singular}}` and `{{plural}}`.
The entire JSON file must fit in 2 KiB. The generator reads one exact path.
It rejects symlinks, unknown keys, malformed placeholders and source syntax.
The model, routes, form and other components keep their bundled renderers.

Run `vamp generate scaffold Post title:str --dry-run --json`. Inspect
`data.reader_template` for the key, origin, format version and SHA-256 of
the input bytes. Apply the same command without `--dry-run`. Commit the
override with the generated files and the receipt. Changes to the override
affect future generation. A repeat of an existing generation with a changed
template stops for review. Restore the exact original bytes to replay or
remove the old generation. The override remains an app-owned file.
