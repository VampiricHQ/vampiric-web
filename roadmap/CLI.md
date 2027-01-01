# Web workflows in Vamp CLI

**Target interface.** This catalog maps Web commands and generators to framework roadmap tasks. The standalone [Vamp CLI](https://github.com/VampiricHQ/cli) project owns the executable, templates and [ecosystem roadmap](https://github.com/VampiricHQ/cli/blob/main/ROADMAP.md). See its [guide](https://github.com/VampiricHQ/cli/blob/main/README.md) for working commands.

## First ten minutes

Install [Vamp CLI](https://github.com/VampiricHQ/cli/releases/latest) and Blood separately. The CLI release bundles the Web runtime. To work on the framework locally, add `--local /absolute/path/to/web/framework/web` to the first command. Run the server after the checks.

```text
vamp new journal
cd journal
vamp generate scaffold Post title:str body:str published:bool=false --dry-run --json
vamp generate scaffold Post title:str body:str published:bool=false
vamp db prepare
vamp context Post
vamp test test/posts_tests.blood
vamp build
vamp server --editor
```

A new scaffold denies reader access by default. Use the returned model location to write the reader rule and explicit publish action. Confirm the behavior through both URLs. A default value is a storage choice, never permission to publish.

## New projects with 0.0.19 source builds

Use matching Web and CLI builds. `vamp new journal --yes` picks a static Hemocortex blog with daisyUI and automatic enhancement. `--static` and `--full-stack` also use automatic enhancement when no frontend flag is given. Add `--islands` to either mode for [working examples](../framework/web/ISLANDS.md), including with `--hemocortex`. Use `--wasm` for the previous standalone client. `--no-wasm`, `--preact` and the JSON API retain their original roles.

## Commands in 0.0.18

Use [Vamp CLI 0.0.18](https://github.com/VampiricHQ/cli/releases/tag/v0.0.18) with Blood 0.0.24. Its Linux x64 bundle includes Web and Server 0.0.18.

| Run from the indicated location | What it exercises |
| --- | --- |
| `vamp new soundings --static --islands` or `vamp new soundings --full-stack --islands` in an empty parent directory | Choose one [island starter](../framework/web/ISLANDS.md). Supply the pinned host through `VAMP_BLOOD_WEB` before building. |
| `vamp build --release` in a [mixed application](../framework/APPLICATIONS.md#keep-the-archive-static-and-add-a-private-preview) | Package the public directory and native server together. Use `vamp preview` for the static subset. |
| `vamp dev --port 3000` in a full-stack app | The opt-in [ChromeDriver adapter](../framework/browser/DEVELOPMENT.md) can restore a compatible filter after a development restart. |

Static and server apps do not need a browser dependency to use ordinary HTML. The [encoding guide](../framework/server/ENCODING.md) explains compressed asset delivery.

## Discovery and operation

Every item below starts with `vamp`. Commands are grouped here for lookup. The implementation uses one registry.

| Commands | Owner |
| --- | --- |
| `version`, `help [COMMAND]`, `commands`, `--help`, `--version` | C01 |
| `doctor`, `check`, `lint`, `test [PATH] [-k TEXT]`, `test --list`, `test --failed`, `build` | C02 |
| `server [--port N] [--database PATH] [--editor]`, `dev` | C03 |
| `server --workers N --max-in-flight N --drain-ms N --realtime sse` | S08 |
| `db create`, `db prepare`, `db migrate`, `db status`, `db seed` | C04 |
| `db verify`, `db schema dump`, `db schema load`, `db status --db NAME`, `db rollback VERSION --dry-run`, `db fixtures load` | D04–D05, D08–D09 |
| `routes [--resource NAME]`, `context NAME`, `context --route 'GET /posts/42'`, `about`, `stats` | C05 |
| `tasks`, `runner NAME [ARGS]`, `console`, `dbconsole` | C06 |
| `docs TOPIC`, `docs --search TERM` | C07 |
| `new NAME [--local PATH]`, `generate [GENERATOR]`, `destroy GENERATOR NAME`, `expand SYMBOL` | G01–G08 |
| `context NAME --field FIELD`, `context --command 'generate scaffold'`, `context NAME --explain`, `check --changed`, `test --changed`, `test --route 'GET /posts/42'` | L02–L04 |
| `assets build`, `assets clean`, `new NAME --api`, `api schema`, `middleware`, `initializers`, `locales check` | W02–W04, W06 |
| [`doctor --browser --json`](https://github.com/VampiricHQ/cli/blob/main/README.md#check-the-browser-toolchain) | H05 toolchain check |
| [`assets build --wasm`](https://github.com/VampiricHQ/cli/blob/main/README.md#package-the-blood-client) | H05 optional client packaging |
| [`docs interactivity`](https://github.com/VampiricHQ/cli/blob/main/README.md#find-and-check-an-editor-behavior) | H10 behavior generation, focused checks and HTML fallback |
| `credentials check`, `credentials edit` | A03 |
| `jobs work [--once]`, `jobs list`, `jobs retry ID`, `jobs tick`, `mail preview NAME ACTION`, `cache clear` | B02–B05, B10 |
| `jobs status`, `jobs pause`, `jobs resume`, `jobs retry ID`, `jobs cancel ID` | [B13 queue controls](../framework/web/JOBS.md#queue-control) in matching development builds. The app authorizes and audits changes. |
| `extension upgrade image`, `extension remove image` | [X01 Image maintenance](../extensions/README.md#upgrade-or-remove-image) in development builds. Use `--dry-run` to preview changes and `--offline` to use cached packages. |
| `build --release`, `plugin SLUG COMMAND`, `app update` | P02–P05 |
| `ci`, `test --parallel N`, `test system` | T01, T05 |

## Generation

`vamp generate` lists installed generators. `vamp generate NAME --help` shows arguments, examples and likely files. The planner handles validation, collisions, deterministic dry runs, receipts, reruns and safe reversal for all generators. Prefer the full command in guides.

| After `vamp generate` | Output | Task |
| --- | --- | --- |
| `migration CreatePosts title:str` | Numbered migration and registration | G05 |
| `model Post title:str`, `controller Posts`, `view Posts`, `route`, `helper Posts` | Individual MVC components with explicit prerequisites | G05 |
| `test Posts`, `fixture Post`, `policy Post` | Request suite, typed fixture or default-deny access rule | G05 |
| `resource Post title:str` | Model, migration, typed operations, fixture and tests. Routes remain private | G06 |
| `scaffold Post title:str body:str published:bool=false` | Resource plus typed views, local form, routes and request tests | G06, W05 |
| `field Post summary:str=Pending` | Additive migration and list of application edits | L05 |
| `resource Comment post:references body:str` | Bound relationship and foreign key | D02 |
| `task CountPosts`, `api Post`, `authentication`, `channel Posts` | Registered task, service, access flow or experimental channel | C06, W03, A02, S11 |
| `stream Post` | After-commit SSE refresh, typed Blood client and focused stream tests | S12 |
| `behavior TitleFeedback --resource Post` | Local Blood behavior, typed bindings, view guidance and lifecycle tests | [H10](11-interactivity.md#h10-generate-a-behavior-and-expose-its-wiring-to-agents) |
| `job PublishPost`, `mailer Digest`, `mailbox Replies` | Typed handler, registration, related views and tests | B01, B05, B07 |
| `schedule PublishPost` | Extend an existing job with a UTC schedule and a transactional cursor | B03 |
| `workflow PublishPost` | Extend a job with versioned steps and a shared checkpoint migration | B04 |
| `storage`, `rich_text Post body` | Optional feature setup and migrations | B06, B09 |
| `plugin Reports`, `reports/report Sales`, `engine Reports` | Extension, namespaced generator or isolated mount | P03, P07 |

## Output contract

Use concise text by default. All finite commands support `--json` with exactly one object, stable ordering and app-relative paths. A long-running command emits progress on stderr and a final machine summary on stdout. Never prompt on a machine path. Keep the output useful without parsing a stack trace.

```json
{
  "v": 1,
  "ok": false,
  "command": "test",
  "data": {"failed": 1},
  "errors": [{
    "code": "VAMP_REQUEST_STATUS",
    "message": "GET /posts/42 expected 404, got 200",
    "path": "test/posts_tests.blood",
    "line": 31
  }],
  "next": ["vamp context --route 'GET /posts/42'"]
}
```

Example only. Exit 0 means success, 1 means failed check or operation, 2 means invalid usage, 3 means a conflict or refused mutation. `--dry-run` on planners writes nothing and never connects to a database. Keep unknown live preconditions visible. A separate apply rechecks the original files. `destroy` cannot remove edited files or run SQL. `db rollback` proposes a new explicit compensation. See [generator safety](03-generation.md) and [database operations](05-data.md).
