# Build an app from a working example

Choose a guide below for the files and setup. Each **trial** creates a disposable project with Vamp CLI, applies the example and tests the result. Run a trial to check a workflow, or follow the guide to keep a copy where it provides manual setup. The numbered examples use fictional data and local or recorded services.

## Choose a starting point

| Guide | Starting project and local packages | Run from `framework/` |
| --- | --- | --- |
| [E01 · Portfolio and campaign](portfolio/README.md) | Static export with a server form. Share a theme across two brands. | [Portfolio trial](../framework/test/browser/portfolio_tests.blood) |
| [E02 · Multilingual handbook](handbook/README.md) | Static export with content collections, feeds and search. | [Handbook trial](../framework/test/browser/handbook_tests.blood) |
| [E03 · Headless newsroom](newsroom/README.md) | Full-stack site with CMS imports, private previews and a feed. | [Newsroom trial](../framework/test/newsroom_tests.blood) |
| [E04 · Staff office](staff/README.md#run-the-staff-office-exercise) | SQLite server with audit records, permissions and reports. | [Staff trial](../framework/test/staff_office_tests.blood) |
| [E05 · Organization memberships](memberships/README.md#race-for-a-seat-in-two-workspaces) | SQLite server with billing, permissions and audit records. | [Membership trial](../framework/test/membership_service_tests.blood) |
| [E06 · Storefront](storefront/README.md) | SQLite server with an exported home page, cached products and private carts. | [Checkout trial](../framework/test/storefront_tests.blood) |
| [E07 · Class marketplace](classes/README.md) | SQLite server with maps, recurring events and a calendar. | [Booking trial](../framework/test/marketplace_tests.blood) |
| [E08 · Partner API](dispatch/README.md) | API project with an OpenAPI contract and webhook delivery. | [Partner trial](../framework/test/partner_service_tests.blood) |
| [E09 · Project board](project_board/README.md) | SQLite server with a streamed view, a Wasm editor and presence. | [Two-reader trial](../framework/test/browser/project_board_tests.blood) |
| [E10 · Help desk](help_desk/README.md) | SQLite server and workers with incoming mail, notifications, webhooks and media. | [Mail trial](../framework/test/help_desk_tests.blood) |
| [E11 · Offline field guide](field_guide/README.md) | Static export with content collections, photographs and an installable reader. | [Offline trial](../framework/test/browser/field_guide_tests.blood) |
| [E12 · Knowledge desk](knowledge_desk/README.md) | SQLite server with search, retrieval and a recorded answer provider. | [Citation trial](../framework/test/knowledge_desk_tests.blood) |

## Run one trial

Use Blood 0.0.24 and set `VAMP_CLI` to the absolute path of the executable specified by the guide. Some trials use a development CLI. Prepare the packages listed in the guide before running an offline build. The [local source packages](../extensions/README.md#local-source-packages) are copied into the test project. See the [installation catalog](../extensions/README.md#extension-catalog) for packages available through `vamp add`.

For example, to try booking the last seat from a generated project, run these commands from the Web checkout.

```sh
export BLOOD_TOOLCHAIN=0.0.24 BLOOD_TOOLCHAIN_AUTO=0
cd framework
blood test --frozen --engine native test/marketplace_tests.blood
```

For another trial, use the linked test path relative to `framework/`. Read the guide first for its flags.

- E01, E02, E06, E09 and E11 need Chromium and a matching ChromeDriver. Set `VAMP_TEST_BROWSER=1` for the suites in `test/browser/`.
- E02, E09 and E11 also read the [pinned Blood Web checkout](../framework/web/ISLANDS.md#build-the-island-examples) directly. Point `VAMP_BLOOD_WEB` at its root.
- E11 verifies installed launches on Linux Chromium while the cached shell remains fresh. See the [offline limits](../framework/probes/offline_guide/README.md#local-browser-result) before choosing it for a field deployment.

The [application briefs](../roadmap/18-applications.md) explain the checks and limits of each trial. To see the features a project depends on, run `blood run tools/roadmap/main.blood -- --path E07` from the checkout root, substituting the ID you want.
