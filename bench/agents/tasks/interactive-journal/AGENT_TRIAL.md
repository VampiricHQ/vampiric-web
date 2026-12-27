# Adding title feedback to a second editor

One agent used the H11 generated Journal with Post already wired and added
Page in a disposable copy. The run used Blood 0.0.24 and the development
`vamp` with H10 behavior generation and H11 server controls. Page starts
with its own scaffold and editor. The agent left its visibility policy
closed and reused Journal's existing title rule.

## What the agent needed

The three successful `context ... --explain --json` replies together used
3,522 bytes. They identified the Post rule and its owner, the new Page
editor and the final Page binding. The agent read two generated files
and used one focused search for the existing rule. It edited only the
new behavior and its focused test.

The run took **23 task actions**. This counts 18 `vamp` calls, two Blood
source lookups, two edits and one final file and output audit. It excludes
fixture setup, command polling, process diagnostics, reporting and cleanup.
The count includes one retry. The 16 JSON replies totaled **10,643 bytes**
of UTF-8 stdout with line endings, including diagnostics. The two plain
CLI replies totaled 1,073 bytes. The two source lookups produced another
2,405 bytes before display truncation. The harness did not expose token
usage. These are output sizes for one run, with no estimate of token savings.

## Replay

Start from a fresh copy of the working H11 Journal before Page exists.
Run commands from its root. During the
trial the initial plain and JSON Post queries overlapped. Both started
`blood --json check .`. The second reported `VAMP_TOOL_OUTPUT` with child
status 2. Retrying unchanged succeeded. A sequential replay can omit
the failed attempt and its 391 bytes.

| Step | Command or edit | Observed result | Bytes |
| --- | --- | --- | ---: |
| 1 | `vamp context Post --explain` | Existing title binding and focused test | 606 |
| 2 | `vamp context Post --json` | Incomplete during overlap | 391 |
| 3 | `vamp docs interactivity` | Generator and follow-up commands | 467 |
| 4 | `vamp context Post --json` | Post route summary | 1,271 |
| 5 | `vamp context Post --explain --json` | Binding, view, capabilities and rule | 1,231 |
| 6 | `vamp generate scaffold Page title:str body:str --json` | 11 paths | 1,282 |
| 7 | `vamp context Page --explain --json` | Page editor and request test | 1,088 |
| 8 | `vamp generate behavior PageTitleFeedback --resource Page --dry-run --json` | Four planned paths | 688 |
| 9 | `vamp generate behavior PageTitleFeedback --resource Page --json` | Four paths applied | 688 |
| 10 | `bbat --style=plain --color=never app/behaviors/page_title_feedback.blood test/page_title_feedback_tests.blood` | Generated rule and test | 2,054 |
| 11 | Run the focused search below | Existing blank-title rule and sample assertion | 351 |
| 12 | Repeat step 9 before editing | All four operations unchanged | 710 |
| 13 | Replace the generated sample loop with the two assertions below | Explicit expectations | — |
| 14 | `vamp test test/page_title_feedback_tests.blood --json` | Expected failure on the neutral rule | 438 |
| 15 | Replace the neutral hint with the rule below | Shared validation | — |
| 16 | Repeat step 14 | 1/1 passed | 122 |
| 17 | `vamp generate behavior PageReminder --resource Page --dry-run --json` | Exit 3, `VAMP_PLAN_CONFLICT` for the second Page owner | 338 |
| 18 | `vamp context Page --explain --json` | `page_editor` binds `title` to `feedback` | 1,203 |
| 19 | `vamp test test/pages_tests.blood --json` | 3/3 passed | 122 |
| 20 | `vamp check --json` | Both bindings present, 14,931 definitions checked | 828 |
| 21 | `vamp lint --json` | Zero findings | 121 |
| 22 | `vamp test test/title_feedback_tests.blood --json` | Existing Post behavior passed 1/1 | 122 |
| 23 | Compare the original and final copies with `git diff --no-index --stat` and count captured stdout using `wc -c` | 15 durable files plus a temporary inspection binary | — |

Step 11 inspects the two declarations identified by context and the plan.

```sh
bgrep -j1 -n 'hint\(|journal_rules' app/behaviors/title_feedback.blood test/page_title_feedback_tests.blood
```

Step 13 changes only the sample loop in
`test/page_title_feedback_tests.blood`. Keep the generated connection,
wrong-editor and disconnect checks.

```blood
assert page_title_feedback_input(mount, 1, " ") == .Some(true)
assert page_title_feedback_input(mount, 1, "Café") == .Some(false)
```

Step 15 changes the hint in `app/behaviors/page_title_feedback.blood`.

```blood
priv fn page_title_feedback_hint(value: str) -> bool { journal_rules.check_title(value) is .Blank }
```

## File audit

| Scope | Durable changes |
| --- | --- |
| Page scaffold | `.vamp/generators/scaffold-page.json`, `app/controllers/pages.blood`, `app/models/page.blood`, `app/views/pages.blood`, `config/routes.blood`, `config/routes/pages.blood`, `db/migrate/002_create_pages.blood`, `db/migrations.blood`, `test/fixtures/pages_tests.blood`, `test/fixtures/registry_tests.blood`, `test/pages_tests.blood` |
| Page behavior | `.vamp/generators/behavior-page_title_feedback.json`, `app/behaviors/page_title_feedback.blood`, `config/behaviors.blood`, `test/page_title_feedback_tests.blood` |

The final diff contained 444 added lines across those files. The audit
also found a disposable `tmp/bin/journal-inspect` binary. Post's declaration
and view stayed untouched. This trial covers generation, metadata, the
native rule and focused requests. It did not repackage the Wasm client
or exercise Page in a browser.

## December 27 follow-up on concurrent reads

On a disposable Journal, two of three simultaneous queries failed before
the fix. With a separate Blood compiler slot and a temporary inspector per
active query, all three succeeded with the application set read-only.
Introducing a controller type error made every reader return
`VAMP_COMPILER` and `type_mismatch` without old route metadata. Restoring
the controller restored all three original replies byte for byte.
The measurements above retain the original failed query and retry.

To repeat the [paired regression test](../../../../framework/test/context_smoke_tests.blood),
run `blood test --engine native test/context_smoke_tests.blood` from
`framework/`. It starts two overlapping queries before, during and after
the type error, and checks that inspection leaves no application `tmp/`.
