# Agent-first development

These work items make [the conventions](CONVENTIONS.md) executable. Treat the two budgets below as initial fixture targets. Measure actual tokens separately with the chosen model. A local checkout and a terminal must be sufficient.

## L01 Freeze the naming examples before building templates

- [x] Five naming tests pass, including case-only collisions. See the [framework guide](../framework/AGENTS.md).

**Requires** F01

**Files** `framework/AGENTS.md`, `framework/vamp/{names,names_tests}.blood`, `framework/test/fixtures/conventions.json`. Read [the path table](CONVENTIONS.md#predict-the-file-from-the-name).

1. Make a small test fixture with three inputs. Expect Post → post → posts, BlogPost → blog_post → blog_posts and Person with explicit plural people. Include model, controller, view, request test, path and ordered action names in each expected result. Store example expectations only, never a registry of app resources.
2. Implement one pure naming function returning that result. Use one ASCII identifier grammar with a typed override. Reject blank, reserved, ambiguous and path-like input. Check collisions after normalization. Resolve joins against an app root outside this function.
3. Test that adding a resource changes no existing name. Test two equal plurals, case-folded path collisions and plural overrides. Point G01 at this function. Keep derivable names out of handwritten configuration.
4. Write a short framework contributor guide mapping `web/`, `vamp/`, `journal/`, tests and their commands. Distinguish future cards from available commands. Explain which checks to run after changing a helper, a template or command output. Keep this guide below 40 lines.

**Verify** `cd framework && blood test vamp/names_tests.blood && blood check`. Review the three expected file lists without running the formatter. Post must resolve to `app/models/post.blood`, `app/controllers/posts.blood`, `app/views/posts.blood` and `test/posts_tests.blood`.

**Stop** No language model, runtime directory walk, extra app schema, new pluralization dependency or automatic rewrite of guide files.

## L02 Return the minimum useful context for a change

- [x] Verified [source locations and expiring cursors](https://github.com/VampiricHQ/cli/blob/main/context_tests.blood), [100 unrelated routes](https://github.com/VampiricHQ/cli/blob/main/inspect_tests.blood) and [a split route file](../framework/test/cases/agent/README.md). Route lookup resolves the current handler after a rename.

**Requires** C05 G09 L01

**Files** `framework/vamp/{inspect,context,context_tests}.blood`, `framework/web/metadata.blood`, `framework/test/fixtures/context/`, `framework/journal/test/posts_tests.blood`.

1. Snapshot C05 lookup for Post and Page. Attach stable names like `posts.show` to method, route, action and focused test. Include the controlling reader query and its sibling callers. Obtain positions from declaration metadata or compiler navigation. Validate the symbol against current source. Omit an unknown line instead of guessing.
2. Render a terse default capped at 12 lines on the fixture. For JSON, put structured locations, symbols, test argv and source validity in `data`. Keep the C05 2 KiB single-resource target. Never include raw app text, database contents, environment values or irrelevant resources by default.
3. Add `--field NAME` for one field's migration, typed declarations, input allowlist, forms and tests. Classify compiler-confirmed references and possible text matches separately. Add `--explain` to show direct dependencies and effects. Limit results with an explicit cursor and a remaining count. If stale, refuse the cursor and offer a fresh lookup.
4. Invalidate cached facts on changed sources, registration, app version or compiler pin. Test an empty cache, stale receipt, broken build, deleted view and hand-renamed handler. For incomplete information identify what was unavailable and suggest a safe broader check.
5. Make the same command work inside the framework for a command or generator, such as `vamp context --command 'generate scaffold'`. Return registry entry, planner, template and focused tests. Never boot a generated app to locate framework code.

**Verify** `blood test vamp/context_tests.blood`. Compare `vamp context Post`, `vamp context --route 'GET /posts/42' --json` and `vamp context Post --field title`. Test with 100 unrelated resources, edited line numbers and a sentinel secret. The first answer stays bounded and points at real files. No secret or unrelated source appears.

**Stop** Avoid generating a second map that maintainers must update. Treat indexes as rebuildable hints. Never truncate a diagnostic without identifying what was omitted.

## L03 Explain one failure with one reproducible command

- [x] Verified [diagnostic tests](https://github.com/VampiricHQ/cli/blob/main/diagnostics_tests.blood) and a real broken then repaired detail request. The CLI reports expected 404 and observed 200, preserves stale-field names and suggests a validated local command.

**Requires** C02 J03 L01

**Files** `framework/web/request_test.blood`, `framework/vamp/{output,diagnostics,diagnostics_tests}.blood`, `framework/test/fixtures/diagnostics/`.

1. Define codes for route status mismatch, validation, conflicting registration, stale field, compiler failure, missing provider, empty selection and generator conflict. Map each to originating test, editable location, concise expectation, observed value and a focused next command where known.
2. Exercise the real J03 request assertions. Capture failures without response bodies. Include method and normalized path, expected and actual status, test name and lookup location. Show a safe fixture ID only in tests. For a type error keep Blood's primary span and diagnostic code.
3. Normalize failures once. Emit the first distinct failure and a count by default. Add `--limit N` and `--verbose` for more detail. Group exact duplicates by code, location and test. Do not merge distinct failures on the same line. Preserve exit status and failed test identities.
4. Test with a missing compiler, invalid JSON from a child, repeated failures, multiline output, a huge body and secrets in fixtures. Strip terminal control sequences. Never evaluate a suggested command, raw message or app-supplied text as instructions.

**Verify** Run `blood test vamp/diagnostics_tests.blood`. In a throwaway journal copy break only the detail lookup. Require `vamp test test/posts_tests.blood --json` to exit 1 with `VAMP_REQUEST_STATUS`, 404 versus 200 and an executable check. Restore the copy and require exit 0. Test the same output without colors through a pipe.

**Stop** Keep original compiler evidence available via verbose mode with redaction. No auto-fix that weakens an assertion or discards a failing test.

## L04 Select tests from the actual diff and explain coverage

- [x] Verified [selection rules](https://github.com/VampiricHQ/cli/blob/main/impact_tests.blood) and a [disposable Git application](../framework/test/impact_smoke_tests.blood). Both focused and full tests rejected the same reader regression. Type checking stays app-wide.

**Requires** L02 L03

**Files** `framework/vamp/{commands,impact,impact_tests,toolchain}.blood`, `framework/test/impact_smoke_tests.blood`, `framework/test/fixtures/impact/`.

1. Register `vamp check --changed`, `vamp test --changed` and `vamp test --route 'GET /posts/42'`. Default to tracked staged and unstaged changes against HEAD plus untracked app source and tests. Allow an explicit verified base revision. Include both sides of renames and deletions. Read Git output as path records, never shell code.
2. Map changed models, actions, views and tests to focused suites using the current C05 metadata and Blood test discovery. Include every reader of a shared rule, including an API or channel if installed. A new test always selects itself. For a route select its entire resource suite.
3. For uncertain dependency edges, shared framework/config changes, migrations, deleted files, an invalid cache, missing Git or a dirty index mismatch, widen to the full applicable suite and state why. Zero matches never counts as success. Keep a full check in CI regardless of the local choice.
4. Support `vamp test --changed --list --json` with sorted paths and reason per suite. Include changed paths and fallback reason, avoid full diffs. Use the same selected set for list and execution. Compare selection against deliberate failures in an independent fixture.
5. Build a temporary repository with Post, Page, a shared layout and a new untracked test. Exercise staged, unstaged and untracked changes together, filenames with spaces, a deleted model and a changed compiler pin. Keep the test independent of the developer's own Git index.

**Verify** `blood test vamp/impact_tests.blood && blood test --engine native test/impact_smoke_tests.blood`. A Post-only edit runs the Post suite and skips independent Page tests. A shared layout change widens selection. Each seeded regression caught by the full suite must also fail the focused run.

**Stop** If selective compilation cannot be proven complete, use a full `blood check` and preserve the narrower test selection. Never describe focused success as full CI.

## L05 Plan a field change without rewriting the app

- [x] [Repeat the editable summary trial](https://github.com/VampiricHQ/cli/blob/main/generate/README.md#repeat-the-handoff). The [populated fixture](../framework/test/field_change_tests.blood) passed. A fresh agent changed five app files from the edit list, preserved the reader predicate and passed all 12 tests on independent rerun.

**Requires** L02 G07 D04

**Files** `framework/vamp/generate/{field,field_tests}.blood`, `framework/vamp/{commands,context}.blood`, `framework/test/field_change_tests.blood`.

1. Register `vamp generate field MODEL FIELD:TYPE[=DEFAULT]`. Resolve the model, table and existing column names through declarations. Reuse G01 field parsing and G02 conflict detection. Reject existing names, unknown targets and unsupported types before writing.
2. For a compatible additive column create one new migration and its keyed registration. Require an explicit safe default or staged nullable design for a required field on existing data. Preview cannot inspect live rows. Assume rows can exist. Return a diagnostic explaining the necessary input.
3. Return a separate, ordered list of application edits with path, symbol and reason for model, input, validation, view and tests. Modify none of these hand-written files. For a rename use `vamp context Post --field title` to identify references, then require an explicit data-preserving migration. Never infer rename from add plus delete.
4. Apply in a populated fixture with `vamp generate field Post 'summary:str=Pending'`. Check plan/apply agreement, migrate twice, read the original row and verify the explicit default. Have a second agent wire the field using only the returned edit list and tests. Check the existing published predicate is unchanged.

**Verify** `blood test vamp/generate/field_tests.blood && blood test --engine native test/field_change_tests.blood`. Preview the unsafe no-default request and expect refusal with zero writes. Preview the supported request twice and compare output. Require one new migration, registration and receipt, unchanged existing source and passing tests after the app edits.

**Stop** Never overwrite a model to synchronize it with storage. Defer destructive column changes to explicit reviewed migrations.

## L06 Keep generated projects small as the app grows

- [x] [One local run](../bench/agents/README.md#how-much-context-does-a-growing-application-return) held the guide at 26 lines and returned an identical 1,215-byte Post response with one and 100 resources. Seven native scale and inspection checks passed, including missing guides, custom additions and registration repair.

**Requires** C07 L04 L05

**Files** `framework/vamp/templates/app/AGENTS.md`, `framework/vamp/{docs,inspect}.blood`, `framework/test/generated_guide_tests.blood`, `framework/test/fixtures/conventions.json`.

1. Adapt the [sample guide](CONVENTIONS.md#example-of-the-generated-app-guide) to installed commands only. Keep boot, rules, preview, tests and help under 40 lines. Make it useful before a resource exists. Put changing resource facts behind `context`, outside the guide.
2. Generate an empty app, one with Post, and one with 100 resources. Verify the guide is the same size in each, no empty helper modules are created, and a fresh app can boot with generated docs, caches and receipts temporarily removed. Restore tracked receipts before further generations.
3. Add `vamp docs change-field`, `vamp docs visibility` and `vamp docs test-selection` as short recipes. Each needs one invocation, the files involved, a success condition and a recovery step. Index by the same error codes returned by L03.
4. Break a registration in the disposable fixture. Require `vamp doctor --json` to report both source paths and repair instructions without mutating the app. Check custom guide additions survive subsequent generator runs and upgrades.

**Verify** Run `blood test --engine native test/generated_guide_tests.blood` from `framework/`. Check the normal Post lookup size, number of generated files and guide line count across all three fixtures. Record the results for T03.

**Stop** No hidden instructions in source comments, model-specific project formats, compulsory network calls or permanent transcript storage.
