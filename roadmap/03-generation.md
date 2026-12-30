# Generators and metaprogramming

Build one planner for `vamp new`, `vamp generate` and `vamp destroy`. It writes ordinary Blood that belongs to the application. Compile-time derives handle repetitive code inside a declaration. An agent should be able to change a working feature without rerunning its generator.

These are future checks. Run framework tests from `framework/`. Build the CLI there with `mkdir -p tmp/bin && blood build vamp.main -o tmp/bin/vamp` and expose that binary as `vamp` on the test harness PATH. Run app commands in a disposable generated app unless a step specifies its parent.

## G01 Define generator names and field syntax

- [x] Verified app and resource names, typed defaults, quoting, diagnostics and test-only registration. See [generator contracts](https://github.com/VampiricHQ/cli/blob/main/generate/README.md).

**Requires** C01 L01

**Files** `framework/vamp/commands.blood`, `framework/vamp/generate/spec.blood`, `framework/vamp/generate/spec_tests.blood`

1. Add a generator table to the C01 registry. Each entry supplies a name, summary, typed arguments, examples and a planning function. Derive help and machine discovery from the same table. Register a test-only sample until real generators pass their checks.
2. Parse arguments with [Blood's CLI pattern](https://github.com/anomalyco/blood/blob/v0.0.24/skills/blood/examples/cli/main.blood). Convert `Post` to a record holding `Post`, `post`, `posts` and `/posts`. Test `BlogPost` → `blog_post` → `blog_posts`. Reuse L01’s inflector, an explicit override such as `Person --plural people` and one validated snake_case name for a new app.
3. Parse `name:type[=default]` into ordered fields. Start with `str`, `i64` and `bool`. Parse literal defaults once, check bounds and quote data separately for Blood and SQL. Keep omitted defaults distinct from empty strings, zero and false. Reserve the primary key.
4. Reject unknown types, duplicate or reserved names, invalid paths and ambiguous spellings before reading the app. Include the offending argument, allowed values and one correction in the C01 diagnostic.

**Verify** Run `blood test vamp/generate/spec_tests.blood`. Round-trip `Post title:str body:str published:bool=false`. Check a quoted string, a repeated field, a malformed default and a path separator. Errors identify the exact token and produce no files.

**Stop** Keep command grammar independent of templates. Defer associations and custom field types until their persistence semantics exist.

## G02 Plan every change before writing

- [x] Verified repeatable [previews](https://github.com/VampiricHQ/cli/blob/main/generate/README.md#preview) through the test generator. Covered registration conflicts, unsafe paths and zero writes.

**Requires** G01

**Files** `framework/vamp/generate/plan.blood`, `framework/vamp/generate/plan_tests.blood`, `framework/vamp/commands.blood`

1. Separate a read-only snapshot of the app from a pure planner. Collect target paths, existing registrations, migration IDs and prior generator receipts. Normalize relative paths, refuse escapes and symlinks, and detect collisions including case-only differences.
2. Have each component return proposed file bytes or a keyed insertion inside a known registration block. Merge matching proposals once. Reject divergent ones. A missing or ambiguous insertion point must name the file and block an agent should inspect.
3. Sort the result by path and operation. Report `create`, `insert`, `unchanged`, `conflict` or `remove` with a concise reason. Keep expected original bytes in memory for apply. Never dump application source or credentials in normal output.
4. Wire `--dry-run --json` to the C01 envelope. Return the plan in `data`, conflicts in `errors` and a focused next command. Render human output from the same result. Skip locks, temp files, compiler invocations, network calls and database access during preview.

**Verify** Run `blood test vamp/generate/plan_tests.blood` with [MemFs and captured output](https://github.com/anomalyco/blood/blob/v0.0.24/docs/guide/testing.md). Repeat the same preview twice. Assert identical JSON, zero writes and a nonzero exit on any conflict, including two proposed routes with the same method and path.

**Stop** No app mutation in this card. Never infer an edit location by searching for the last brace.

## G03 Apply a plan safely and recognize reruns

- [x] Verified [apply and recovery](https://github.com/VampiricHQ/cli/blob/main/generate/README.md#applying-changes) under competing native writers, interrupted work, injected failures, hand edits and repeated requests. A follow-up passed 35 focused tests covering late writers, failure to publish and the 4 MiB preview limit.

**Requires** G02

**Files** `framework/vamp/generate/apply.blood`, `framework/vamp/generate/receipts.blood`, `framework/vamp/generate/apply_tests.blood`

1. Acquire an exclusive project generation lock for apply. Recheck the snapshot, destination types and parent paths under the lock. Refuse an existing target on first use, including an identical unowned file. Abort the whole plan if any item conflicts.
2. Stage changes on the destination filesystem. For a new app, publish a complete staged directory to an absent destination. For existing apps, save originals for touched registration files, journal the intended operations, use exclusive creates or guarded replacements and undo completed operations in reverse on failure. Never overwrite a concurrent user edit during recovery.
3. Track one small versioned receipt per invocation in `.vamp/generators/`. Record the normalized request, template version, migration ID, owned paths, registration keys and digests of created files or inserted fragments. Include receipt paths in previews. Keep locks, backups and recovery state transient.
4. A matching receipt and matching outputs give an unchanged rerun. Preserve edits outside owned fragments. Changed inputs, missing outputs, an edited generated file or a stale interrupted transaction must yield a focused diagnostic. Offer a review path for recovery.

**Verify** Run `blood test vamp/generate/apply_tests.blood`. Inject failure on the second write and on receipt creation. Compare original bytes and directory contents after rollback. Race two invocations, simulate an interrupted apply, then check that a successful repeat changes no bytes or migration IDs.

**Stop** Never add a blanket overwrite option. Report any failed restoration and keep the recovery files for inspection.

## G04 Bootstrap an independent application

- [x] Verified [local app generation](https://github.com/VampiricHQ/cli/blob/main/README.md#create-an-independent-app) outside the checkout. The root member and vendored web and server members work. Release fetching remains gated on publication.

**Requires** G03 C02 C03 C04 C05 J05

**Files** `framework/vamp/generate/new.blood`, `framework/vamp/templates/app/`, `framework/vamp/generate/new_tests.blood`

1. Compare the two hand-built resources in `framework/journal/`. Extract the empty boot path and configuration into versioned templates bundled with the CLI. Ship no example posts, example policy or copied development database.
2. Render `package.blood`, `main.blood`, `config/app.blood`, `config/routes.blood`, `db/migrations.blood`, `test/boot_tests.blood`, `.gitignore` and `AGENTS.md`. For `journal` set the entry to `journal.main`. Use the same server, database command and metadata dispatch as the hand-built app. Give routes and migrations explicit empty registration blocks.
3. Follow [Blood's package rules](https://github.com/anomalyco/blood/blob/v0.0.24/docs/guide/packages.md). Pin `0.0.24`, the released web library Git revision and `framework/web` subdirectory, and the smallest proven dependency grants. Plan `package.lock` as a staging output. Run `blood pkg lock` and a boot check in the stage before publishing. Until a revision exists, direct users to `--local PATH`.
4. For `--local PATH` accept the web package directory. First prove an isolated fixture with workspace members `.` and `vendor/vamp_web`. If Blood rejects a root member, have the test harness prepare an enclosing workspace with sibling app and web members. Require this layout for local mode and diagnose a missing workspace before applying. Pin the compiler and grants at workspace scope. Never write outside the target, modify the source checkout or depend on an unpublished Git tag.
5. Give `AGENTS.md` a short path map, focused commands, the policy location, registration rules and how to check a change. Keep runtime state, secrets and build outputs out of version control. List the lockfile and receipts as tracked files.

**Verify** In the chosen scratch layout run `vamp new journal --local "$WEB" --dry-run --json` with `WEB` set to the absolute web package path. The directory stays unchanged. Apply without preview, enter `journal`, then run `vamp check`, `vamp test` and `vamp build`. Test missing dependencies and a pre-existing nonempty destination. Neither case should leave a partial app.

**Stop** Require a passing local fixture before advertising local generation. Gate the standalone release recipe on an actual pinned fetch and a clean build outside this repository.

## G05 Generate individual components and registrations

- [x] Verified all nine [component generators](https://github.com/VampiricHQ/cli/blob/main/generate/README.md) with [a disposable app](../framework/test/component_smoke_tests.blood), pending migration, independent check, lint, tests, scoped context, repeat runs and an edited view.

**Requires** G04

**Files** `framework/vamp/generate/components.blood`, `framework/vamp/generate/register.blood`, `framework/vamp/templates/components/`, `framework/vamp/generate/components_tests.blood`

1. Implement one planner at a time in the order below. Add its help, success fixture and conflict fixture before exposing it. Paths are relative to the generated app.

   | Generator | Example target | Responsibility |
   | --- | --- | --- |
   | `migration` | `db/migrate/001_create_posts.blood` | Schema change and entry in `db/migrations.blood` |
   | `model` | `app/models/post.blood` | Typed fields, validation and reader query |
   | `controller` | `app/controllers/posts.blood` | Typed operations calling the model |
   | `view` | `app/views/posts.blood` | Escaped HTML functions |
   | `route` | `config/routes.blood` | Unique method, path and handler registrations |
   | `helper` | `app/helpers/posts.blood` | Pure presentation helper |
   | `test` | `test/posts_tests.blood` | Discoverable focused tests |
   | `fixture` | `test/fixtures/posts_tests.blood` | Deterministic test-only builders |
   | `policy` | `app/policies/post.blood` | Explicit opt-in authorization rule with denial tests |

2. Allocate the next migration number from the highest existing ID, starting at `001`. Check both files and registry. Reuse the recorded ID on rerun, preserve history and fail on gaps between a file and its registration. A generator never executes a migration.
3. Insert a registration by stable key only inside its designated block. Preserve hand-written lines and ordering elsewhere. Reject missing required symbols with the prerequisite command. Keep the standalone policy separate from the reader query unless the developer explicitly delegates to it.
4. Add a test generator through the same table to prove extension requires no edits to planning, apply or output code. Keep its entry test-only.

**Verify** Run `blood test vamp/generate/components_tests.blood`. In a fresh app try `vamp generate migration CreatePosts title:str`, then `vamp db status`. Expect one pending migration. Generate each remaining component against its prerequisites and run `vamp check` and `vamp test`. Duplicate registrations and a manual edit must survive a refused rerun.

**Stop** Leave unrelated files untouched. Keep custom extension execution out of discovery and preview.

## G06 Compose resource and scaffold generators

- [x] Verified [independent app acceptance](../framework/test/scaffold_smoke_tests.blood). A stored true flag stayed private. Opt-in publish and withdraw, forbidden fields, escaped validation errors and a different Page policy passed in a generated app.

**Requires** G05

**Files** `framework/vamp/generate/resource.blood`, `framework/vamp/generate/scaffold.blood`, `framework/vamp/generate/scaffold_tests.blood`, `framework/vamp/templates/components/`

1. Build `resource` as one plan for the migration, model, typed controller operations, fixture and tests. Keep it private until the app registers routes. Test the same fields against a second resource. Share the parsed spec and planning functions across components.
2. Build `scaffold` by adding typed forms and views, reader route registration, local editor wiring and request tests to that plan. Merge the test contributions into one `test/posts_tests.blood` before conflict checking. Apply once. Never shell out to nested generators.
3. Bind only declared writable fields. Start with required user-supplied inputs. Exclude IDs and defaulted fields unless explicitly allowed by the app. Preserve invalid input, escape output, display validation errors beside fields and redirect after a successful save. Match the hand-built journal's local editor boundary. Keep reader lookups inside one model query that initially returns no rows, including for an existing ID.
4. Print the exact editable model function and focused test command in the result. A Boolean default affects storage only. In a separate acceptance fixture, explicitly edit `app/models/post.blood` to allow published rows in `visible_posts(optional_id)`. Add separate publish and withdraw actions and tests as in J03. Keep a second fixture with a different rule.

**Verify** In separate clean apps compare `vamp generate resource Post title:str` with `vamp generate scaffold Post title:str body:str published:bool=false --dry-run --json`. Only the scaffold plans views and route changes. Apply the scaffold, run `vamp db migrate` and `vamp test test/posts_tests.blood`. Before the policy edit, even a true flag yields an empty list and a missing detail response. After the edit, test draft, publish and withdraw on both URLs. Assert hidden text never reaches the reader.

**Stop** No special case for `Post`, `title` or `published`. Domain rules and changes to assertions belong in the app.

## G07 Reverse an untouched generation

- [x] Verified [a disposable scaffold lifecycle](../framework/test/destroy_smoke_tests.blood). The CLI refused edited, referenced and applied outputs and preserved the pre-generation app on successful reversal.

**Requires** G06

**Files** `framework/vamp/generate/destroy.blood`, `framework/vamp/generate/destroy_tests.blood`, `framework/vamp/commands.blood`

1. Resolve `vamp destroy scaffold Post` by exact receipt. Validate its schema, paths and ownership against the registered generator. Refuse app-wide deletion, unknown receipts, overlaps and references from later generators.
2. Build an inverse plan from unchanged owned files and exact keyed fragments. Leave shared directories and unrelated registrations intact. Refuse the whole operation on an edited file or fragment. A preview reports migration status as requiring verification at apply time.
3. Before removing a migration, use C04 to prove it is pending in the target development database. Reject applied, shared, historical or unknown migrations. Stage and check the remaining app to catch references from hand-written code. On success apply the inverse through G03 and remove the receipt last.

**Verify** Run `vamp destroy scaffold Post --dry-run --json` on an untouched pending scaffold, then apply. Compare with the pre-generation tree and run `vamp check`. In separate runs edit a view, add a dependent resource or migrate first. Each must fail without deleting anything.

**Stop** Never drop a table, roll back a database, delete an application or rewrite migration history through `destroy`.

## G08 Make compile-time generation inspectable

- [x] Verified [FormFields](../framework/web/derive_tests.blood) and [real compiler expansion](../framework/test/expand_smoke_tests.blood) for a generated input, including missing symbols and malformed derives.

**Requires** G06 C02

**Files** `framework/web/derive.blood`, `framework/web/derive_tests.blood`, `framework/vamp/expand.blood`, `framework/vamp/commands.blood`

1. Compare the two resources for repetitive field mapping. Reuse existing [Blood derives](https://github.com/anomalyco/blood/blob/v0.0.24/README.md#sql) such as `sql.Row` and `std.Json` on explicit storage or transport types. Keep editable validation, policy and presentation logic in named app functions.
2. Prototype one small custom derive for shared field metadata only if both resources need it. Follow [std.meta](https://github.com/anomalyco/blood/blob/v0.0.24/std/meta.blood#L1-L8). Attach a pure, budgeted `@deriver` to a trait, read the target schema, build a typed `DerivePlan` and refuse unsupported shapes via `std.meta.Refused`. Exercise mismatched field types and duplicate names.
3. Register `vamp expand SYMBOL` around [`blood show NAME --expanded`](https://github.com/anomalyco/blood/blob/v0.0.24/docs/compiler-workflow.md#look-things-up). Pass the symbol as a single argument. Default to a compact declaration location and generated member list. Offer the complete expansion with `--full`. Report unknown symbols and unsupported compiler output through C01.
4. Compare derived output with the hand-written implementation on the same fixtures. Remove the custom derive if the two resources need different behavior or diagnostics cannot identify the declaration.

**Verify** Run `blood test web/derive_tests.blood`, then `vamp expand SYMBOL --json` using a concrete derived symbol from a generated app. Assert valid source locations, deterministic output, a useful unknown-symbol error and no generated source changes. A malformed derive must fail during checking.

**Stop** No filesystem scans, database reads, hidden registration or application policy inside a derive. Leave HTTP client generation to W03.

## G09 Prove a generated app can be changed

- [x] Verified [two generated projects](https://github.com/VampiricHQ/cli/blob/main/generate/acceptance_tests.blood) with matching plans and route discovery. Both rejected the stale title field, migrated forward, passed their repaired tests and preserved edited sources on rerun.

**Requires** G06 G07 G08 C05

**Files** `framework/vamp/generate/acceptance_tests.blood`, `framework/vamp/templates/app/`, `framework/vamp/templates/components/`

1. Build the CLI once. Use a clean temporary directory and the same executable outside the framework checkout. Create a journal, scaffold Post, migrate and inspect `vamp routes`. Check that the route, editable model, view and focused test paths match actual files.
2. Rename `title` to `headline` in the model alone. Run `vamp check --json` and `vamp build`. Require failure before serving requests. Assert a diagnostic points to an outdated reference with a path, location, offending name and a focused next command. Preserve underlying Blood diagnostics.
3. Complete the rename in ordinary application code, add a forward migration and rerun the focused tests. Keep previous migrations unchanged. Add Page with a different reader rule. Repeat the original scaffold command and prove it refuses edited files without undoing the rename.
4. Save a small expected path list and selected diagnostic fields as fixtures. Run the whole scenario twice in independent directories. Normalize only temporary roots. Compare plans, names, order, discovery results and exit codes.

**Verify** Run `blood test vamp/generate/acceptance_tests.blood`. Require a green fresh build, the intended failing rename, a green repaired `vamp check`, `vamp test` and `vamp build`, and no changes outside the temporary project. Repeat in CI with the released dependency pin when available.

**Stop** Never regenerate over a failing application to make the test pass. Keep independent acceptance assertions outside generated templates.
