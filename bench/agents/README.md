# What does an accepted change cost?

Use Blood 0.0.24 here. The default runner is offline. It replays identical invented counts in both conditions so a scoring regression is obvious. It never contacts a provider, installs a skill or uploads an app.

```sh
blood check
blood lint
blood test
blood run
blood run -- --task resource
```

Choose [draft](tasks/draft.md), [form](tasks/form.md), [rename](tasks/rename.md) or [resource](tasks/resource.md). The last compares hand assembly with a scaffold. The [noon scheduling handoff](../../roadmap/10-proof.md#t02-show-that-another-maintainer-can-extend-the-rule) is a separate follow-up on a different starting point. Keep it out of these paired totals.

The [generated Journal trial](tasks/interactive-journal/AGENT_TRIAL.md)
records a separate run in which one agent added feedback to a second
editor. It includes a failed overlapping context query and a successful
retry. Keep its byte counts separate from paired token measurements.

## Recreate the four tasks

1. From the repository root extract `git archive 4ff852e8123bdfc3f1c08018b017695c576762cd framework` into a new private directory. This pins the compiler, CLI, web package and templates. Copy [the evaluator](../../framework/test/agent_cases_tests.blood) and [independent assertions](../../framework/test/cases/agents/) into its matching framework/test paths for the evaluator only. Run `blood test --engine native test/agent_cases_tests.blood` from that framework. This creates and removes its own native fixture. It must fail each mutated app for the expected reason, accept each repair and pass the complete repaired app suite.
2. For a live trial, repeat the setup through the chosen mutation in a separate disposable app. Use the starter's CLI to create tiny_journal and scaffold Post with title:str, body:str and published:bool=false. Set the model predicate to published = 1. Give draft the editor lookup on the reader detail path. Give form an empty value for the rejected body. For resource start before Page generation. For rename begin with the original title and a populated database. Keep the evaluator, other tasks, reference changes and test results outside the trial directory.
3. Hand the runner just the app and corresponding brief. Use an authorized local runner under your own control. Freeze its exact reported model revision, agent version, reasoning settings, cache policy, machine, tool access, token and time limits. Use an independent fresh app and cache for each run. A smaller model is an ordinary row with its own exact identifier. No model has a measured result here.
4. Ordinary trials use repository search and the full suite. Focused trials get the app guide, `vamp context Post` and selected tests. Only the resource pair varies hand assembly versus `vamp generate scaffold`. Run A B B A, then repeat complete blocks. Count setup specific to a condition, including guide and tool output. Run the identical full suite and independent checks after each attempt in a clean copy. Reject evaluator changes, leaked drafts, a lost pre-migration row or passing generated checks alone. Record a timeout or failed attempt even when the next attempt succeeds.
5. Remove every disposable app and database. Review counts locally. Do not save credentials, prompts, transcripts, provider responses, private paths or private code in the report. The importer checks structure and labels. Its input is a claim that needs human review.

## Import counts

Use `blood run -- --record PATH` for one object or `blood run -- --records PATH` for a JSON array of repetitions. A pair must share every job field except policy and follow A B B A order. Keep one task, machine and model per file. Policy names are `ordinary` and `focused`, or `manual` and `scaffold`. Use plain identifier labels up to 80 ASCII letters, digits, dots, hyphens or underscores. Replace the illustrative values below before recording a run.

```json
{
  "job": {
    "task": "draft", "policy": "ordinary", "synthetic": false,
    "starter": "4ff852e8123bdfc3f1c08018b017695c576762cd",
    "model": "example-version", "machine": "example-host", "effort": "fixed",
    "budget": 10000, "timeout_ms": 60000
  },
  "attempts": [{
    "checks": {"generated": true, "independent": false, "private": false, "rename": true, "untouched": true},
    "usage": {"input": 120, "output": 30, "cached": 40, "cached_in_input": true},
    "reads": 3, "calls": 5, "bytes": 1024, "elapsed_ms": 5000
  }]
}
```

Each attempt contains incremental counts. Set checks irrelevant to the task to true. Use `usage: null` when unavailable. The denominator is the number of accepted runs. The numerator sums input and output from **all** attempts, adding cached input only when the provider excludes it from input. Unknown usage, invalid runs or zero accepted solutions suppress the ratio. Discovery bytes stay separate from tokens. A run ends on acceptance, timeout, exhaustion or invalidation. Group order follows first appearance. Preserve the reported traces and per-run categories when reviewing differences and spread.

For measured command latency and response size see the [Blood search experiment](https://github.com/VampiricHQ/vampiric.dev/blob/main/benchmarks/search/README.md). A fast search alone says nothing about whether an agent fixed the bug.

## Measure optional instructions and documentation

Run `blood run -- --study draft` for a **synthetic** exercise. The same fixed
attempts play forward and backward across four conditions. The paired groups
use `none`, `skill`, `mcp` and `both`, in that order. The study holds the
focused CLI policy constant. Form and rename also work. Resource generation
has its own independent comparison.

For real runs use the same checkout of the [skill](../../integrations/skill/SKILL.md)
and the same build of [the local docs server](../../integrations/docs-mcp/README.md)
throughout a block. Record the integration revision with the runner settings,
separate from the pinned starter. Keep the brief, model, baseline CLI, tool
limits and application identical. For each round run none, skill, MCP, both
and repeat in reverse order in new apps. Repeat whole rounds and include
conditions that increased time or token use.

Add `job.integration` to each imported record. Include `retrieval_calls` and
`retrieval_ms` in each attempt as subsets of all calls and time. Report prompt
and retrieval usage as `usage.skill` and `usage.retrieval`, included in input
tokens. Supply zero for an unused feature, null when a count is unavailable.
The scorer never adds those counts a second time. Import repetitions for
each condition in a separate `--records` file. A mixed integration batch
fails. Compare the four condition totals only with matching controls and
sample sizes. These synthetic totals do not measure agent productivity.

## How much context does a growing application return?

The [native scale test](../../framework/test/generated_guide_tests.blood) uses
[Vamp CLI](https://github.com/VampiricHQ/cli/releases/latest) to create garden,
boots it without the guide, skill or receipts, restores them,
then scaffolds Post and 99 more resources. It also breaks an HTML registration,
checks the two repair paths, restores it and confirms a maintainer's local guide
addition survives the next generation.

| Scaffolds | App files | Guide lines | Guide bytes | Post JSON bytes |
| ---: | ---: | ---: | ---: | ---: |
| 0 | 21 | 26 | 1,588 | Unavailable |
| 1 | 29 | 26 | 1,588 | 1,215 |
| 100 | 821 | 26 | 1,588 | 1,215 |

[Raw measurements](observations/guide-scale.json) from one local Linux x64 run
with Blood 0.0.24, the 1ae0273 app templates and the new L06 inspection entry.
Files include app-owned source, tests, assets, manifests, guides and receipts.
The count excludes vendor, compiler state and tmp. The normal Post response
including its trailing newline was byte-identical between one and 100 resources.
The guide was byte-identical throughout. Subsequent template changes can alter
the baseline. These counts describe context size only. No model ran in the test.

Reproduce on the current templates from `framework/` with
`VAMP_GUIDE_REPORT=1 blood test --engine native test/generated_guide_tests.blood`.
Read `tmp/guide-report.json` and remove the local report afterward.
