# Where a change belongs

Start at the behavior that needs to change. A command may preview, start
or inspect an app. A production process must still be able to make the
same decision when the command has exited.

For example, to change who can see a published Journal post, start with
[`visible_posts_scope`](../framework/journal/app/data/post.blood). Exercise
the HTML reader, JSON endpoint, subscriber and static export with the same
published post and private draft. A filter added only to the export command
would leave the other readers with a different rule.

## Ownership and checks

Paths below start in [framework](../framework/) unless linked elsewhere.
The [CLI](https://github.com/VampiricHQ/cli) owns command parsing, generation,
toolchain selection and artifact assembly. Each row names the entry point
to inspect and a check to run. See [progress](PROGRESS.md) for past results
and [the roadmap](../ROADMAP.md) for remaining work. A listed check can
require additional tools, services or explicit environment settings.

| Tasks | Owner and entry point | Check to run |
| --- | --- | --- |
| F01 | [Workspace](../framework/workspace.blood) sets Blood 0.0.24 and capability grants. Web exports portable helpers, Server supplies native adapters. | Frozen check and lint, then `test/build_tests.blood` for build isolation. |
| L01 L02 L03 L04 L05 L06 | CLI resolves names, explains origins, selects tests and plans migrations. Web exposes route metadata and action failures. | `test/context_smoke_tests.blood`, `test/impact_smoke_tests.blood`, `test/field_change_tests.blood` and `web/action_error_tests.blood`. |
| C01 C02 C03 C04 C05 C06 C07 | CLI handles versioned output, development, inspection and docs. App entry points own migrations, seeds, tasks and route descriptions. | `test/cli_smoke_tests.blood`, `test/runner_smoke_tests.blood` and the [stdio client](../integrations/docs-mcp/). Check missing input and exact JSON as well as success. |
| G01 G02 G03 G04 G05 G06 G07 G08 G09 | CLI registry and receipts control generators, previews, removal and renames. Web provides typed fields and form derivation. App code owns model rules and writes. | `test/new_smoke_tests.blood`, `test/scaffold_smoke_tests.blood`, `test/expand_smoke_tests.blood`, `test/destroy_smoke_tests.blood` and `test/field_change_tests.blood`. |
| J01 J02 J03 J04 J05 | [Journal](../framework/journal/README.md) owns the example database, editor, reader, Page policy and command entry point. | `journal/test/`, `test/journal_smoke_tests.blood` and an isolated restart against the same database. |
| S01 S02 S03 S04 S08 P01 | Server owns admission, worker execution, tracing, readiness and shutdown. CLI passes limits. | `probes/server/parallel_tests.blood`, `server/reactors_tests.blood`, `test/parallel_http_tests.blood` and [loopback HTTP](../bench/http/). |
| S05 S06 S07 S09 S10 S11 S12 | Web owns revisions, events and channel contracts. Server manages streams. App transactions decide what becomes public. Live handles reader retries. | `server/streams_tests.blood`, `test/generated_stream_tests.blood`, `test/channel_smoke_tests.blood` and `journal/test/events_pg_tests.blood` with PostgreSQL enabled. WebSocket refresh remains experimental. |
| D01 D02 D03 D04 D05 D06 D07 D08 D09 | Web owns models, query bounds, associations, keys, protected fields, migrations and fixture contracts. Apps choose connections, providers and concrete schema changes. | Web unit tests, `test/relationship_smoke_tests.blood`, `test/encrypted_provider_tests.blood`, `test/journal_pg_tests.blood` and `test/hemocortex_tests.blood` with the chosen adapter. |
| W01 W02 W03 W04 W05 W06 | Web owns layouts, typed routes, navigation, middleware, mutations and locale selection. Server adapts HTTP. App actions apply the same policy to HTML and JSON. | `web/routing_tests.blood`, `server/api_tests.blood`, `test/api_smoke_tests.blood` and `journal/test/locale_tests.blood`. |
| A01 A02 A03 | Web defines sessions, CSRF, identity and config. Server checks profiles. Apps provide credentials and authorization. | `test/authentication_smoke_tests.blood`, `test/provider_smoke_tests.blood` and `server/profiles_tests.blood`. A loopback fixture establishes no hosted identity. |
| B01 B02 B03 B04 B05 B06 B07 B08 B09 | Web defines jobs, schedules, checkpoints, mail, storage, variants and rich text. Server owns transactions and adapters. An external tick supplies time. | `test/jobs_smoke_tests.blood`, `test/schedule_tests.blood`, `test/storage_smoke_tests.blood` and Server adapter tests. The optional Linux image worker needs the [variant tool](../tools/variants/). |
| B10 B11 | Web selects cache keys and validators. Server checks reader visibility and encoding before reuse. | `web/conditional_tests.blood` and `test/encoding_tests.blood`. Repeat after withdrawal and with a different representation. |
| H01 H02 H03 H04 H05 H06 H07 H08 H09 H10 H11 | Journal rules and Client own validation, visits, form handling and reconciliation. Browser and the [WebKitGTK host](../tools/webkit/) are test and development adapters. | `test/client_boundary_tests.blood`, `test/wasm_parity_tests.blood` and [browser journeys](../framework/test/browser/README.md). Keep dedicated-host results separate from ordinary browsers. |
| P02 P04 P05 P06 | CLI assembles, upgrades and verifies packages. The executable and its assets must survive relocation and restart. | `test/release_smoke_tests.blood`, `test/update_smoke_tests.blood`, `test/container_smoke_tests.blood` and the CLI distribution tests. |
| P03 P07 P08 | CLI registers plugins, templates and reviewed [extension setup](../extensions/README.md). Web mounts engine routes and schemas. Apps retain template changes. | `test/plugin_smoke_tests.blood`, `test/engine_smoke_tests.blood`, `web/engine_tests.blood` and `test/template_smoke_tests.blood`. Declare fixed routes before matching parameters. Renaming a parameter cannot resolve a collision. |
| T01 T02 T03 T04 T05 T06 | Independent fixtures and [agent exercises](../bench/agents/) verify the app from outside. CLI hosts the optional skill, CI commands and read-only docs server. | `test/acceptance_tests.blood`, `test/ci_smoke_tests.blood`, `test/agent_cases_tests.blood`, `test/generated_guide_tests.blood` and the docs client. |
| V01 V02 V03 V04 V05 V06 V07 | Web plans public routes, mixed delivery and reuse. Server handles streaming and encoding. App exporters render. CLI stages output and selects delivery mode. | `test/static_publish_tests.blood`, `test/static_rebuild_tests.blood`, `test/mixed_release_tests.blood`, `test/stream_page_tests.blood` and `test/delivery_tests.blood`. Compare bytes before and after a failed build. |
| I01 I02 I03 I04 I05 I06 I07 | Web owns [island inputs, schedules and host contracts](../framework/web/ISLANDS.md). App views choose controls. CLI discovers sources and packages assets. | `web/island_tests.blood` and `test/browser/` for ordinary Chromium visits, actions, reload and transfer counts. Verify plain HTML with scripting disabled. |
| R01 R02 R03 | [Connected reader](../framework/probes/connected/README.md) owns authorized windows and shared projection validation. Replica supplies SQLite storage and replay. | `test/connected_tests.blood`, `probes/connected/browser/reader_tests.blood` and `probes/replica/`. On a malformed batch, hide that source and retain the committed cursor for recovery. |
| R04 | [Mobile experiments](../framework/probes/connected/MOBILE.md) share the reader contract. Platform lifecycle and installed clients remain open. | Prove launch, reconnect and recovery on both installed targets before marking complete. |

## Exercise a change across repositories

1. Pick the [pinned compiler](../CONTRIBUTING.md#run-framework-tests), check
   the workspace lock and select an explicit `VAMP_CLI` for integration
   tests. Use a matching CLI checkout for features still in development.
   In particular the 0.0.18 installer predates the 0.0.19 automatic starter.
2. Pass an absolute Web source path to `vamp new --local` when working
   across checkouts. Check the generated lock, vendored runtime and CLI
   factory tests. A changed runtime must fall back to compilation until
   the CLI recognizes the exact verified sources again.
3. Run the built program from a separate directory with the intended
   assets and database. Remove developer tools from its search path. For
   Journal, check route metadata, API schema, migration and export. For a
   generated persistent server, supply `--database PATH` and check
   `/up`, `/ready`, a public read and a denied editor request. For static
   output, serve only the published directory.
4. Compare the same fixture and artifact with the target host before
   claiming hosted support. Record the selected versions, status codes,
   public bytes, rejected inputs and durable effects. The host owns
   deployment authorization, storage attachment and process supervision.
   A local successful build does not establish managed database support,
   tenant isolation or a hosted rollout.

When adding a task, list its ID once in the table above and run
`blood run tools/roadmap/main.blood -- --check` from the checkout root.
The check validates IDs and nonempty ownership and check descriptions.
It does not execute the listed suites.
