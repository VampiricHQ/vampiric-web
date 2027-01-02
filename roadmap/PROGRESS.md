# Progress and completion notes

The [verified checklist](../ROADMAP.md#verified-work) covers **171 of 172 tasks**. See [remaining work](../ROADMAP.md#work-remaining). Run `blood run tools/roadmap/main.blood -- --next` and `blood run tools/roadmap/main.blood -- --check` at the repository root. Replace `--next` with an ID to print that brief.

## January 2, 2027 · Opt-in provider verification (paused)

- **PostgreSQL opt-in suite** — With Blood `0.0.30`, published Vamp CLI `0.0.26`, `/usr/bin/clang` and PostgreSQL `18.7` binaries (`/var/tmp/vw-pg-bin`, `initdb`/`pg_ctl`/`postgres` resolved by `which` with `PATH=/usr/bin:/bin` only for fixture children), the nine PostgreSQL files (`pg_fixture_tests`, `reservation_tests`, `queue_control_tests`, `schema_rollout_tests`, `scoped_report_tests`, `journal_pg_tests`, `web/database_pg_tests`, `journal/test/events_pg_tests`, `journal/test/adapter_tests`) ran inside an isolated `bwrap` clean `/tmp` mount with `VAMP_TEST_PG=1` and `--frozen --all-reaching --engine native` uncached: **`picked=25 executed=25 passed=25 failed=0 skipped=0 refused=0`**. Clusters were stopped cleanly (none left running afterward). Fixture semantics were unchanged (`pg_command` still forces `PATH=/usr/bin:/bin`, but absolute extracted PostgreSQL 18.7 tool paths make `which` resolution and child execution work without changing child environment).
- **Docker, Redis and libsodium provider batch** — With `VAMP_TEST_CONTAINER=1`, `VAMP_TEST_REDIS=1` and `VAMP_TEST_SODIUM=1` (host Docker daemon returned `29.10.1`; pinned base `ubuntu:26.04@sha256:59ece4bf…` and pinned Redis `redis@sha256:7f7d30b7…` images already cached and digest-verified, no pull), `container_smoke_tests`, `deployment_adapter_tests`, `shared_store_tests` and `encrypted_provider_tests` plus reaching cases ran on host (no `bwrap`, so Docker bind mounts resolve on `/var/tmp`): **`picked=13 executed=13 passed=10 failed=2 skipped=1 refused=0`**. Failures, both recorded for resume rather than hidden:
  - `separate Web servers share Redis fragments…` (`shared_store_tests` → `extension_consumer("vamp_redis", "shared_store")`): fixture `framework/test/fixtures/shared_store/consumer_tests.blood.in:84` provides `http.ClientFetch(...)` with nothing providing `tls.Tls`, refused on Blood `0.0.30` with `missing_provider` (consumer inner run `passed=1 refused=1`). The SQLite-only case passed. **Resume fix:** add `tls.Disabled` to that `provide` and a `tls` `Dep { name: "tls", source: .Blood, caps: [.Fs] }` to `framework/test/fixtures/shared_store/package.blood.in` (same pattern as the `vamp_llm` 0.0.3 repair), then rerun this file.
  - `a relocated knowledge desk suppresses answers…`: `std.sys.IoError` again. This test hardcodes `TempDir.new_in("/tmp", "knowledge-desk")` (`knowledge_desk_tests.blood:107`), so host `/tmp` `usrquota` exhaustion applies even with `TMPDIR=/var/tmp`. The identical case already passed 1/1 in the clean-`/tmp` rerun recorded under Web `0.0.26` above; rerun it inside the clean `/tmp` mount on resume.
  - The single skip was a reaching case requiring `VAMP_BLOOD_WEB` (project-board profile), which the next browser batch supplies.
- **Browser, DOM-host and Wasm batches (paused, not claimed)** — The chained browser batch (`VAMP_TEST_BROWSER=1`, `VAMP_BLOOD_WEB` at digest-pinned `blood-dom.min.js` SHA-256 `2850379a…`, `VAMP_ISLAND_HOST` slots host SHA-256 `ef6401a5…`, `VAMP_TEST_WASM=1`/`VAMP_TEST_WASM_BROWSER=1`, `VAMP_TEST_SYSTEM=1`/`VAMP_TEST_SYSTEM_CI=1`, excluding the already-verified handbook and field-guide trials) was started in its isolated clean `/tmp` mount at `08:24:32` and then paused at maintainer request before producing results (`browser-b.log` is empty, no process remains). **No browser-batch pass is claimed.** Resume by rerunning batch B (44 browser files) after the shared-store fixture fix, then record exact counts here.
- **Pause state** — Work paused at maintainer request with Web `0.0.26` published (see below). Branch `verify/opt-in-providers` had no commits beyond Web `0.0.26` merge and was discarded; the only code-level open item from this session is the shared-store fixture `tls` provider fix above. Totals stay **171 of 172**: R04 (macOS + Xcode iOS Simulator) and hosted Cloud HTTPS comparison still need their external hosts.

## January 2, 2027 · Vamp CLI 0.0.26 and Web 0.0.26

- **Vamp CLI 0.0.26 release** — Published [Vamp CLI 0.0.26](https://github.com/VampiricHQ/cli/releases/tag/v0.0.26) at merge commit `ff9491048227246a7abeb8a00a624251f6c1d8ce` (CLI [PR #9](https://github.com/VampiricHQ/cli/pull/9)). It fixes all three CLI-side findings reported from our `v0.0.25` runs: desktop `tls` direct `Dep`, generated job/task/workflow `needs` rows (maintainer verified `lint --json` returns `"count":0`), and the reviewed Image starter moved to `vamp_image` `v0.0.8` (`675bbef1`) with offline `v0.0.6`/`v0.0.7` → `v0.0.8` transitions and `v0.0.8` source pin without `image-0.0.7.patch`. Independently re-downloaded `vamp-0.0.26-linux-x64.tar`: `sha256sum -c SHA256SUMS` passed and archive SHA-256 is `83abb256b8dad55bb87c9c43a2d9a050c4ff46afea65b50bea6b45eebd809d03`. Extracted `bin/vamp` reports `vamp 0.0.26`, bundled `web` and `server` `package.blood` are `0.0.26`, and bundled `hc_studio` includes `/local/schema`.
- **Web `0.0.26` pairing and checks** — Web sets native `vamp_web` and `vamp_server` versions to `0.0.26` with `toolchain: "0.0.30"` (matching published `vamp 0.0.26` general-command compatibility rules) and updates `cli_smoke_tests` version assert and current README links. X01 `test/extension_lifecycle_tests.blood` now upgrades `v0.0.6` to reviewed `v0.0.8` offline (pre-caches `v0.0.8`, `v0.0.7` and `v0.0.6`, asserts `v0.0.8` receipt and `v0.0.8` commit `675bbef1e124b600665cf23a7ec1fb128d704e22` in lock, divergent `package.blood` tag `v0.0.5` conflict refusal, removal with retained edited starter, and moved release boot). All runs below used Blood `0.0.30` (`#b47e811c`), the official `0.0.26` bundle, `BLOOD_CC=/usr/bin/clang` and `/usr/bin` ahead of mise shims in `PATH`, `--frozen`, `BLOOD_NO_VERDICT_CACHE=1`, clean `TMPDIR` on btrfs and sequential execution:
  - `framework/` `blood check --frozen` returned `ok: check` and `blood lint --frozen` exited 0 (advice only). Targeted pre-check of `version_tests` + updated X01 passed **2/2 with 0 skips**.
  - Full `framework/` native suite (`blood test --frozen --engine native`): `picked=748 executed=748 passed=680 failed=2 skipped=66 refused=0`. The only 2 failures (`X02` theme test and `knowledge_desk_tests`) failed with `std.sys.IoError` inside `TempDir.new_in("/tmp", ...)` (`theme_tests.blood:108`, `knowledge_desk_tests.blood:107`) because host `/tmp` tmpfs `usrquota` remains exhausted (`dd` of 4 KiB to `/tmp` still returned `Disk quota exceeded`). Rerunning exactly those two cases with a clean writable `/tmp` (isolated `bwrap` bind of a fresh btrfs directory) **passed 2/2 with 0 skips (rc 0)**. Thus all **682 non-skipped cases** of the 748-case selection pass (680 + 2 rerun-verified) with **66 documented opt-in skips** and **0 remaining failures**.
  - `test/cli_smoke_tests.blood` Wasm subset with `VAMP_TEST_WASM=1`: **3/3 passed, 0 skipped**. Chromium trials with `VAMP_TEST_BROWSER=1` against official `vamp 0.0.26` (isolated clean `/tmp` mounts): `test/browser/handbook_tests.blood` **1/1 passed, 0 skipped** and `test/browser/field_guide_tests.blood` **1/1 passed, 0 skipped**.
  - Scope limits unchanged: totals stay **171 of 172** verified briefs (R04 installed iOS Simulator trial still needs macOS with Xcode; hosted target Cloud HTTPS comparison still needs an authorized deployment).

## January 2, 2027 · Vamp CLI 0.0.25 and Web 0.0.25

- **Vamp CLI 0.0.25 release** — Published [Vamp CLI 0.0.25](https://github.com/VampiricHQ/cli/releases/tag/v0.0.25) at merge commit `44aad6b197ce710dc521db13d0947bacbbd0b5fd` on Blood `0.0.30` (CLI `package.blood` version `0.0.25`, distribution Web `vamp_web` `0.0.25`). Independently re-downloaded `vamp-0.0.25-linux-x64.tar`: `sha256sum -c SHA256SUMS` passed and archive SHA-256 is `07531b9a425a3fd3690f6350ef3f756b83f78af161e57aa814843976f449af56`; extracted binary reports `vamp 0.0.25` and `vamp help mail rehearse` documents loopback browser sign-up and reset in one private local inbox with no external mail.
- **Vamp `0.0.25` unit and opt-in gate verification (public binary)** — Recorded from the Vamp CLI maintainer's verified runs against the extracted public `0.0.25` release binary and corroborated locally on the archive hash: `vamp/` accounts for all **902 native cases with 0 failures** — **899 passed** in the default native lane plus all three opt-in gates passing separately: `examples_live_tests.blood` with `VAMP_TEST_EXAMPLES_CLI` **1/1** (413 s, `0 skipped`; exercised `nightwire`, `coven` and `fangmates`, refused untrusted runs with `VAMP_BLOOD_PIN` and no directory written, succeeded under explicit `BLOOD_TOOLCHAIN=0.0.24` with changes matching preview, vendored `vamp_web`/`vamp_server` `0.0.19`, real `HEMOCORTEX\0` database `applied` 4 then 0, `routes`, local-edit `VAMP_PLAN_CONFLICT` and receipt-tamper refusal), Hemocortex install gate **1/1** (77 s), and `factory_tests` **2/2** on a fresh `0.0.25` publication. The maintainer also confirmed that `0.0.25` intentionally exits 3 with `VAMP_BLOOD_PIN` for non-dry-run `--example` without explicit `BLOOD_TOOLCHAIN=0.0.24` while `--dry-run` preview stays non-mutating `ok: true` — resolving the `0.0.24` preview/apply mismatch through an explicit `EXAMPLE_RUNTIME` `0.0.19` / Blood `0.0.24` opt-in. `v0.0.25` still ships `vamp_image` `0.0.7` plus CLI `dev/image-0.0.7.patch`; moving to `vamp_image` `v0.0.8` is deferred to a future CLI pin update.
- **Web `0.0.25` pairing** — Published Vamp CLI `0.0.25` general app commands require `vamp_web` and `vamp_server` `package.blood` versions both equal to `0.0.25` with `toolchain: "0.0.30"`. This release branch sets Web and Server versions to `0.0.25` so Web `main` (including merged `vamp_image` `v0.0.8` and `vamp_llm` `v0.0.3` pins from PR #322) pairs with published CLI `0.0.25` without a local version patch. All runs below used Blood `0.0.30` (`#b47e811c`) and the `sha256sum`-verified official `vamp-0.0.25-linux-x64.tar` bundle (`vamp 0.0.25`), `--frozen`, `BLOOD_NO_VERDICT_CACHE=1` and clean `TMPDIR` directories on btrfs, executed sequentially:
  - `framework/` `blood check --frozen` returned `ok: check` (lock unchanged) and `blood lint --frozen` exited 0 with only `unused_needs` advice. `web/version_tests.blood` passed 1/1 with 0 skips. `tools/roadmap` passed frozen check, 0-finding lint and 12/12 tests on both default and native engines; `--check` reported 172 tasks with no missing dependencies or cycles.
  - `test/cli_smoke_tests.blood` passed 28 cases with **0 failed** and 8 opt-in skips (`picked=36 executed=36 passed=28 failed=0 skipped=8 refused=0`, rc 0). A separate `VAMP_TEST_WASM=1` run of the three Wasm-gated cases passed **3/3 with 0 skips** (remaining opt-in skips there: WebKit, Redis and a pinned Blood Web git checkout).
  - Full `framework/` native suite (`blood test --frozen --engine native`): `picked=748 executed=748 passed=679 failed=3 skipped=66 refused=0` (679 passed, 0 refused). The 66 skips are documented opt-in gates (PostgreSQL 12, pinned Blood Web checkout 12, WebKitGTK 11, Wasm 5, browser flag 4, remaining container/ARM64/sysroot/server/session gates). The **3 failures are CLI `0.0.25` template/catalog limits reported to the CLI maintainer, not Web runtime failures**: two desktop client cases (`native_reader_tests`, `mobile_reader_tests`) fail `undeclared_dep` because CLI `templates/client/clients/desktop/main.blood.in:115` provides `tls.Unaudited` without a `tls` Dep in generated `vamp_desktop` `package.blood`; one X01 lifecycle case (`extension_lifecycle_tests`) fails staged check with `unbound_name` because `extension upgrade image` targets reviewed `vamp_image` tag `v0.0.7`, which still calls `std.bytes.Writer` removed before Blood `0.0.30` (needs CLI starter pin moved to `v0.0.8`).
  - Chromium browser trials with `VAMP_TEST_BROWSER=1` against official CLI `0.0.25`: `test/browser/handbook_tests.blood` **1/1 passed, 0 skipped** (script-free checks, translated anchors and withdrawn links across exports) and `test/browser/field_guide_tests.blood` **1/1 passed, 0 skipped** (installed offline launches across edition updates). Both ran inside isolated `bwrap` mount namespaces with clean btrfs directories over `/tmp` because both fixtures place short Chromium socket paths directly in `/tmp`.
  - Release-branch test and lock updates: bumped the release version assert in `cli_smoke_tests` to `0.0.25` (prior Web release convention); regenerated `examples/newsroom/package.lock` via `blood pkg lock` so `prepare.blood` output passes `--frozen` (E03 verified passing); pointed `expand_smoke_tests` fixture at `vamp_web.version()` with a matching `vamp_server` manifest stub (verified passing 1/1); and replaced six brittle `"count":0` lint checks with `assert_clean_lint`, which rejects nonzero lint child status and every lint code except non-blocking `unused_needs` advice (all six verified passing in the full native rerun).

## January 2, 2027 · Blood 0.0.30 dependency compatibility and local checks

- **Released compatibility tags** — Published [vamp_image v0.0.8](https://github.com/VampiricHQ/vamp_image/releases/tag/v0.0.8) (merged [vamp_image PR #1](https://github.com/VampiricHQ/vamp_image/pull/1), commit `675bbef1e124b600665cf23a7ec1fb128d704e22`) and [vamp_llm v0.0.3](https://github.com/VampiricHQ/vamp_llm/releases/tag/v0.0.3) (merged [vamp_llm PR #1](https://github.com/VampiricHQ/vamp_llm/pull/1), commit `14de3d5d9c0ee52fb6b42c52e999f2c03954baba`). `vamp_image` replaces removed `std.bytes.Writer` with `Vec<u8>` and moves to toolchain pin `0.0.30` (`v0.0.7` remains for Blood 0.0.24). `vamp_llm` adds `Grant.source`, a direct `tls` dependency edge and `tls.Disabled` in `loopback_chat` (TLS stays disabled; only cleartext loopback HTTP is permitted), plus a live loopback TCP cleartext HTTP test (`v0.0.2` remains for Blood 0.0.24). On Blood 0.0.30 (`#b47e811c`) each package passed frozen check and zero-finding lint and all tests on both default and native engines with zero skips: `vamp_image` 24/24 and 24/24; `vamp_llm` 17/17 and 17/17 (port 11434 free during the loopback run).
- **Web pins and consumers** — [Web PR #322](https://github.com/VampiricHQ/web/pull/322) refreshed `vamp_image` to `v0.0.8` in `vamp_content`, `vamp_media`, `tools/variants` and `test/fixtures/media/package.blood.in`, refreshed `vamp_llm` to `v0.0.3` in `vamp_retrieval`, and regenerated the handbook and field-guide template locks with `blood pkg lock`. On Blood 0.0.30 each standalone package passed frozen check, zero-finding lint and all tests on both default and native engines with zero skips (`vamp_content` 7/7, `vamp_media` 4/4, `tools/variants` 2/2, `vamp_retrieval` 6/6). In Web `--all-reaching` native runs: X03 `content_source_tests` passed 1/1, X22 `retrieval_tests` 1/1, X15 `media_adapter_tests` 1/1 with `VAMP_TEST_BROWSER=1` in Chromium (private variants at two widths, zero skips), and B12 `staged_upload_tests` 4/4 with `VAMP_CLI` set to the Blood 0.0.30 development CLI build. Fresh handbook and field-guide projects built with the development CLI and `prepare.blood` passed `check --frozen`, 12/12 native tests each, frozen Wasm (`--opt z --lto full`) and exporter builds and `./exporter first` exports; both preparation tool packages passed their test (1/1 each). Recipe lints exited 0 with the existing generated `unused_needs` advice in `config/tasks.blood`. Both recipe READMEs still named published Vamp CLI `0.0.19` beside Blood `0.0.30` after PR #321: verified that the checksum-verified published `0.0.19` archive fails `vamp new ... --local` with exit 3 and `VAMP_COMPILER` (`framework/vamp_server/tls_worker.blood`), while the Blood `0.0.30` development CLI from CLI `main` (`bfc6642`, dev version `0.0.21`) scaffolds both cleanly; updated both READMEs to request a development CLI pinned to Blood `0.0.30`. Reviewed Image CLI starter pins and the `0.0.6`→`0.0.7` X01 lifecycle fixture were left unchanged. PR #322 changed pins and locks only and did not publish a new Web version tag.
- **Local mobile, roadmap and host probe checks** — With Blood 0.0.24 and a clean btrfs `TMPDIR` (the host `/tmp` tmpfs user quota was exhausted by old temporary files; an environment limit rather than a code failure): `tools/roadmap` frozen check and lint passed and all 12 tests passed on default and native engines; `--check` reported 172 tasks, one starting task and no cycles. `tools/story_ios` frozen check and lint, 5/5 VM plan tests and 9/9 native tests passed; the installed iOS Simulator trial still requires macOS with Xcode and R04 remains open. `tools/story_android` frozen check and lint passed and all 8 stager tests passed on both default and native engines with `ANDROID_NDK_HOME` set to Android NDK 27.0.12077973 (zero skips). `tools/host_check` frozen check, lint and 4 tests passed on Blood 0.0.24. The [loopback fixture procedure](../tools/host_check/README.md#compare-two-runs-on-loopback) also ran end to end with Blood 0.0.24 and a checksum-verified published Vamp CLI 0.0.19 archive (`vamp-0.0.19-linux-x64.tar` matched `SHA256SUMS`): the seed test failed before the `visible_posts_scope` predicate edit and passed after (`check`, `lint`, `test` all green), a relocated Linux x64 server release served against an external SQLite file, and `before.json` matched all seven public content digests after a clean process stop and restart. Starting on a separately seeded second database exited 1 with only the `post` digest differing; missing receipt and swapped static-origin server slots exited 1, non-loopback cleartext HTTP and wrong argument counts exited 2, and an altered local `about/index.html` failed. Servers exited cleanly and ports 3100 and 8100 were released. The hosted target Cloud HTTPS comparison remains open and its release checkbox stays unchecked.

## January 1, 2027 · Page transitions

- Published [vamp_transitions v0.0.1](https://github.com/VampiricHQ/vamp_transitions/tree/v0.0.1) at `c8e68c7`. All five native tests passed with the navigation listener test enabled. Independently rechecked on January 2 with Blood `0.0.24` and `VAMP_TEST_NODE_BIN` set to Node `v26.13.1`: frozen check, zero-finding lint and 5/5 tests passed on both default and native engines with zero skips. `vamp docs transitions` from the built CLI `0.0.24` executable matched the starter and helper path above, and the exact `page_transitions()` snippet in [extensions/README.md](../extensions/README.md#animate-page-navigation) compiled and passed a render assertion in an isolated consumer pinned to Blood `0.0.30` (frozen check and zero-finding lint).
- Installed the [page helper](../extensions/README.md#animate-page-navigation) in generated static sites on Blood 0.0.24 and 0.0.30. Each passed 12 tests and built two HTML pages. Each page had one navigation style and one set of listeners. A second install preserved the app files.
- Released [Vamp CLI 0.0.24](https://github.com/VampiricHQ/cli/releases/tag/v0.0.24) at `de30f55` with Transitions as starter 50. Verified a fresh download of the Linux x64 archive (SHA-256 `33adf8dec6e4fdefb8a853eb4fec579f255e1f3d42a4de9fc8ff8a398564afaf`), installation, upgrade, relocation and a generated HTML app. All 18 tests in the five files affected by temporary directory limits passed on a fresh temporary filesystem.
- Published [the field guide and installation steps](https://vampiric.dev/ecosystem/transitions/) at `97adcfe`. Both engines passed 56 website tests and the static export built 93 pages. Checked six pages on both public hosts after [deployment](https://github.com/VampiricHQ/vampiric.dev/actions/runs/53209958962).
- Resumed and completed the interrupted CLI `v0.0.24` (`de30f55`) unit and generated-app integration reruns in the release workspace (Web `fd18283`, `dev/framework`, `dev/tools` and `LICENSE` from CLI tag `v0.0.24` alongside its `*.blood` sources, per [CLI build instructions](https://github.com/VampiricHQ/cli#build-from-source), with `vamp 0.0.24` built from those sources and `hc_studio` built from Hemocortex `208215ad`). All runs used Blood `0.0.24` pinned with `BLOOD_TOOLCHAIN=0.0.24` and `BLOOD_TOOLCHAIN_AUTO=0`, `--frozen`, `BLOOD_NO_VERDICT_CACHE=1`, private `--slot` names and clean per-run `TMPDIR` directories on `/var/tmp` (btrfs). Runs executed **sequentially**: parallel `blood test` runs serialized on shared store locks, and the host `/tmp` tmpfs user quota was exhausted by pre-existing files, causing `EDQUOT`/`IoError` in child processes that clear `TMPDIR`.
- **Unit suite (`vamp/`)** — Default engine lanes (`blood test --frozen vamp/`): `picked=584 executed=584 passed=581 failed=0 skipped=3 refused=0` (exit 0). Forced native engine (`--engine native`): `picked=584 executed=584 passed=581 failed=0 skipped=3 refused=0` (exit 0). The three default-run skips are explicit environment gates. Two were exercised separately and passed with zero skips: `VAMP_TEST_FACTORY_APP` pointed at a fresh publication whose `package.lock` digest matches `FACTORY_TEST_LOCK` (`ad6490e3…`) passed 1/1, and the `VAMP_TEST_HEMOCORTEX_CLI` Git-install case (`add_hemocortex_tests.blood`) passed 1/1 with the built CLI. The third gate (`VAMP_TEST_EXAMPLES_CLI`, `vamp/generate/examples_live_tests.blood`) **failed 1/1** with both the built CLI and the official extracted `0.0.24` `bin/vamp`: `vamp new local_nightwire --example nightwire --database hemocortex` returned exit 3 `VAMP_COMPAT_LIBRARY` on `framework/vamp_web/package.blood` because pinned public `VampiricHQ/nightwire@cf8a7719` vendors `vamp_web` `0.0.19` while CLI `0.0.24` requires `0.0.24`. Its `--dry-run` preview returned `ok: true` (`nightwire`, `coven` and `fangmates` all previewed `ok: true` with the checksum-verified official archive), so preview and apply disagree. This optional external-archive gate stays skipped in default unit runs and was reported to the CLI maintainers. Resolved in [Vamp CLI 0.0.25](#january-2-2027--vamp-cli-0025-and-web-0025) with an explicit `EXAMPLE_RUNTIME` `0.0.19` / `BLOOD_TOOLCHAIN=0.0.24` opt-in where `examples_live_tests.blood` passes 1/1 against the public `0.0.25` binary.
- **Integration suites passed with zero failures and zero skips** (native engine on the built CLI `0.0.24`, `VAMP_CLI` and `PATH` pointed at it):
  - `command_contract_tests` + `jobs_smoke_tests` + `db_reset_smoke_tests`: **3/3**.
  - `seo_smoke_tests`: **1/1** · `lighthouse_smoke_tests` in Chromium: **1/1** · `blood_manager_smoke_tests`: **1/1** · `blood_install_smoke_tests` with `VAMP_TEST_BLOOD_INSTALL=1`: **1/1**.
  - `db_service_smoke_tests` + `dev_database_smoke_tests`: **2/2** · `hc_schema/` and `vamp/backend_schema_tests.blood` unit cases: **4/4**.
  - `schema_deployment_smoke_tests` rerun with a clean Blood `0.0.24` Studio built from Hemocortex `c8d66bc` (`VAMP_TEST_SCHEMA_STUDIO`; bundled `208215ad` predates `/local/schema`): **1/1**.
  - `studio_smoke_tests` with `VAMP_TEST_HC_STUDIO`, `VAMP_TEST_STUDIO_BUNDLE`, `VAMP_TEST_STUDIO_CONTENT` and `VAMP_TEST_NIGHTWIRE` all set: **5/5** (Nightwire story edit before and after restarting both processes, static blog publication with private cover upload, extracted bundle install on a disposable `PATH` with repeat no-op and backend auth, and app row edits surviving Studio restart).
  - `distribution_smoke_tests` (archive build, checksum verify, corrupt archive refusal, relocation into a directory with spaces, app `check`/`test`/`build --release` and `doctor` version-mismatch refusal; requires `dev/tools` and `LICENSE` beside `framework/`): **1/1**.
  - `extension_install_smoke_tests` with `VAMP_TEST_EXTENSION_CLI` set to the extracted `0.0.24` `bin/vamp`: **1/1**.
  - `publication_upgrade_smoke_tests` upgrading from the published `0.0.23` bundle to the release `0.0.24` bundle offline while preserving `.hcx` bytes and head marker, custom metadata and published files, followed by `seo audit` of three pages: **1/1**.
  - Scaffold and context suites (`new`, `scaffold`, `destroy`, `context`): **4/4** · CRUD, CI, field-change, plugin, runner and template suites: **6/6** · `update_smoke_tests` (template 1→2 upgrade): **1/1**.
- **Pairing boundary on `test/cli_smoke_tests.blood`** — Web `fd18283`'s copy asserts CLI version `"0.0.19"` (`:53`) and copies the Web `0.0.19` workspace member list. It **passed 5/5 with zero skips** in a pure Web `fd18283` checkout with checksum-verified published Vamp CLI `0.0.19` on Blood `0.0.24`. Against CLI `0.0.24` in a pure Web `0.0.19` checkout it fails version pairing by design (`VAMP_PLAN_CONFLICT` on Web `0.0.19` `--local` sources and `0.0.24` reported by `--version`). In the combined `0.0.24` workspace, **3/5 pass** (`vamp serves the journal…`, clean schema verify/dump/load and generated fixtures); the two remaining failures are the hardcoded `"0.0.19"` version assert and the test's Web `0.0.19` member copy allowlist omitting the combined workspace's `hc_schema` member.

## January 1, 2027 · Vamp CLI 0.0.23

- **Release** — [Vamp CLI 0.0.23](https://github.com/VampiricHQ/cli/releases/tag/v0.0.23) adds `vamp add docs` and the alias `vamp add vamp_docs` for HTML apps. The Linux x86-64 archive downloaded through the latest release matched the tested build and its published SHA-256 checksum. The public installer and a separate `vamp update --cli-only` from 0.0.22 both installed 0.0.23.
- **CLI checks** — Frozen check and lint passed with Blood 0.0.24. All 65 selected release tests and 34 development tests passed. Separate trials covered archive relocation, Studio installation, app generation, a 0.0.22 app upgrade, jobs compatibility and a full-stack install from the public Docs tag. The dry run made no writes. Reinstalling by alias preserved the edited starter and lock.
- **Reading the guide** — After connecting the [Field Notes starter](../extensions/README.md#build-a-documentation-site), the static app passed check, lint and all 13 tests. Its release build exported two pages and four files. The [Chromium trial](../framework/test/browser/docs_tests.blood) passed on this export with scripts disabled, including keyboard access to the code tabs, section links and the mobile menu.
- **Production** — All 54 site tests passed. The [deployment](https://github.com/VampiricHQ/vampiric.dev/actions/runs/53153611150) published the [pinned guide](https://vampiric.dev/ecosystem/docs/#guide) and 49 starters. The guide matched the local export on both production hostnames. The directory, CLI page and CLI reference also matched on vampiric.dev. In a generated publication app the publicly installed CLI added Docs, preserved the routes, workspace grants and existing pages, and passed `vamp check`.

## January 1, 2027 · Vampiric Docs

- **Package release** — [Vampiric Docs 0.0.1](https://github.com/VampiricHQ/vamp_docs/releases/tag/v0.0.1) is an independent Blood package. Its frozen check and lint passed on Blood 0.0.24. All 12 tests passed on the VM and native engines. The full document uses Blood's typed stylesheet writer. The initial attempt to open a style element directly failed strict HTML validation.
- **Web trial** — The [Field Notes recipe](../extensions/README.md#build-a-documentation-site) passed check, lint and 13 tests in each of two generated static apps with Vamp CLI 0.0.21 on Linux. Installing the public tag resolved commit `3192a702f5c436aa8366890cbca4b7579777fd7b` without host grants or FFI. Its four exported files matched the local package build byte for byte. A renamed card destination returned `.MissingTarget`.
- **Browser** — The [Chromium trial](../framework/test/browser/docs_tests.blood) passed on the tagged export with scripts disabled, including keyboard selection of CSV, the page outline, the card link to Blue markers, previous navigation, the mobile menu and overflow checks. This used Chromium 159 and mobile emulation. Other browsers and physical phones remain unverified.
- **Catalog** — All 49 site tests passed. The [deployment](https://github.com/VampiricHQ/vampiric.dev/actions/runs/53148734070) used the site's pinned CLI 0.0.19. The production directory linked to [Vampiric Docs](https://vampiric.dev/ecosystem/docs/), and its page matched the local release export, including the pinned guide and best practices.
- **Scope** — The initial package trial used `blood pkg add` with CLI 0.0.21. The [CLI 0.0.23 starter](../extensions/README.md#build-a-documentation-site) uses the same package tag. Search matches page metadata and section headings in a server app. The static example leaves it disabled.

## January 1, 2027 · Extension releases

- **Packages** — Published all [25 new extensions](../extensions/README.md#extension-catalog) as independent Blood packages with public v0.0.1 tags, releases, MIT licenses and installation guides. Each passed frozen dependency fetch, check and lint on Blood 0.0.24. All 114 native tests passed with no skips or refusals. The sign-in setup declaration now uses the package namespace.
- **Installer** — [Vamp CLI 0.0.22](https://github.com/VampiricHQ/cli/releases/tag/v0.0.22) adds 25 editable starters to the previous 23. All 73 focused CLI cases and six distribution cases passed. In separate copies of a generated full-stack app, each preview left the manifest, workspace and lock unchanged. Each install resolved to the expected public commit. Repeating with the full package name preserved an edited starter and the lock.
- **App checks** — All 25 generated apps passed `vamp check`. A separate app installed Media, Content and Image in that order. It reused one shared Image grant before moving the permission to the direct dependency. The combined app passed `vamp check`, then all three repeat installs reported no changes.
- **Public downloads** — Retrieved all 25 tagged manifests without a GitHub login and matched them to the tested files. The Linux x86-64 installer and `vamp update --cli-only` from 0.0.21 each installed a byte-for-byte match for the tested 0.0.22 executable in a temporary home. All three upgrade and jobs cases passed, including preservation of an existing blog's database, metadata and export. The release uses [separate sources](https://github.com/VampiricHQ/cli/tree/v0.0.22) based on 0.0.21. The [development branch](https://github.com/VampiricHQ/cli/commit/37380215d6d383880523bc8e230132ce95bf3fbd) also carries the installer.
- **Catalog** — The [site update](https://github.com/VampiricHQ/vampiric.dev/commit/a0d98568bc638082ab438a3697f44b33d0b4d5b2) passed frozen check, lint and 52 native cases. The 92-page export deployed successfully. All 25 new [live guides](https://vampiric.dev/ecosystem/) matched the public CLI's package pins, manual install flags and preview commands. The public installer also passed the Search preview, install, app check and repeat install. The directory lists 49 tagged packages, including the separate Blood-only Docs package.
- **Roadmap** — All 12 native roadmap checks passed. The dependency graph has no missing tasks or cycles. The release checkpoint keeps the original 171 of 172 verified tasks.
- **Scope** — Theme and Job Dashboard require HTML. Linked sign-in needs Botan 3 and recurring events use system time zone data. The installer handles reviewed workspace grants. Apps still own routes, migrations and provider connections. The package tests use local fixtures. R04 remains open for the installed iOS Simulator trial.

## January 1, 2027 · R04 mobile readers

- **Build** — Frozen check and lint passed. The [stager](../tools/story_android/README.md#forward-android-lifecycle-events) passed all eight cases on each engine. The Linux driver passed three release runs, including resize before resume without another focus event. Two clean ARM64 stages from separate source directories produced identical locks, headers, host archives, libraries and 867,226-byte unsigned APKs. The generated header passed the NDK check. The debug APK passed alignment and signature verification. Rebuilding after the Simulator changes produced the same unsigned APK.
- **Installed** — On a second Android 14 emulator the same UI thread logged pause, detach and attachment. The held read count fell from one to zero on Home. The reader returned to a changed projection without input. Android, Chromium and the API agreed at cursors 0 through 4. Back, editing detail, withdrawal, two outages and sign-out passed. After the 403, Home and return left the reader clear. The temporary emulator, test key and loopback mapping were removed.
- **iOS scene on Linux** — The [live iOS workspace](../framework/probes/connected/clients/ABI.md#stage-a-live-ios-scene) passed frozen check, lint and a Linux release library build. Both [scene tests](../tools/story_android/abi/ios_tests.blood.in) passed with the original titles and in a separate workspace using the shared prefix edit. They activated before and after first layout, rejected a second reader, ignored a stale close, followed publication and withdrawal, cleared on suspension and network loss, tapped Retry and verified sign-out with a 403. The independent driver passed all seven default callbacks.
- **Simulator preparation** — The [bundle tool](../tools/story_ios/README.md) passed frozen check, lint, five VM planning tests and all nine native cases. The four filesystem and process tests require the native engine. Two source copies produced identical Simulator stages. A compile-only driver rooted the [UIKit launcher](../tools/story_android/uikit.blood.in) and scene callbacks in Darwin ARM64 compiler output. Clang assembled the 105 intermediate files into Mach-O objects. All six launcher and scene symbols were present. These objects do not establish an iOS link.
- **Regression checks** — All 35 connected cases passed with the pinned browser host and zero skips. The roadmap tool passed all 12 tests on each engine.
- **Limits** — The Android adapter depends on the checked Blood UI 0.0.24 ARM64 layout. The emulator recreated its window. Only the Linux driver exercised resume with a retained surface. R04 stays open for the [installed iOS trial](../framework/probes/connected/MOBILE.md#installed-checks). The Linux host lacks the iPhone Simulator SDK and `xcrun`. The real bundle command refused before creating output and left the stage intact. Desktop archive attempts encountered the Linux package link flags and missing Apple desktop frameworks. The UIKit link, ad-hoc signature, installation, launch and lifecycle remain unverified.

## January 1, 2027 · Local application trials

- **E05** — The [workspaces recipe](../examples/memberships/workspaces/) passed development CLI doctor, frozen check and lint and both generated-app tests. The [moved release](../framework/test/membership_service_tests.blood) passed without skips. One device switched between paid and trial workspaces. Two simultaneous invitations returned 200 and 409. The winning actor matched the only receipt, replay preserved it, and the other invitee remained outside. Trial expiry removed the owner's link to that workspace without changing paid access. Removing the teammate twice left one audit entry, all three device records and no access for either invitee after restart. The fixture used sandbox billing and a fixed calendar.
- **E04** — The [staff office](../examples/staff/office/) passed development CLI doctor, frozen check and lint, plus both generated-app cases. The [moved release](../framework/test/staff_office_tests.blood) passed without skips. An invalid session preserved the draft and original 60 minutes. The test used the rendered form tokens, followed both eligible preview links and revoked the coordinator between batches. One event changed and one was skipped. The reviewer saw three upcoming events, two published and 160 minutes, matching the private CSV and database. Only the changed event linked to audit history. The revoked coordinator received 403 on saved links. The second organization saw only its own event. Loopback sessions and manual batch advancement only.
- **E06** — Web and the generated SQLite app passed focused check, lint and native tests. A relocated CLI 0.0.19 release served the export and kept basket data out of cached HTML. The first quote at 1,200 CAD cents returned 409 after repricing. With scripts disabled the buyer followed the recovery link, confirmed 1,450 cents and closed Chromium before returning. Malformed and unknown callback tickets returned 404. Two recorded callbacks produced one fulfillment and one stock deduction. Only the buyer could reopen the receipt from history. Payment delivery used a local fixture.

- **E11** — The [field guide trial](../framework/test/browser/field_guide_tests.blood) generated a fresh static project from CLI 0.0.19. Chromium 159 on Linux opened the installed guide three times with the file server stopped. The first two launches displayed Bark loop, including after an HTTP 200 response with JSON truncated inside the JPEG data. The reader also rejected a complete edition with a matching digest and an undecodable JPEG. The final launch displayed Canopy loop. The caption, decoded image, links and species card matched each saved edition. The fresh trial checked the plain pages’ dated JPEG bytes, rejected an unknown edition and restored the online-only page after reconnection. The setup test, frozen checks and lint passed. Offline startup depends on the one-hour HTTP cache for the shell. Other browsers and platforms remain unverified.

- **E07** — The map package passed check, lint and six tests per engine. The generated app passed 22 tests and the [relocated server trial](../framework/test/marketplace_tests.blood) passed with no skips. Two visitors competed for one seat. After cancellation, the other visitor booked at the same local hour and downloaded an updated calendar entry. Map pins matched the list destinations. A separate local Chromium run used Tab and Enter with scripts disabled. The checked-in native trial compares the HTML without a browser.

- **E10** — The generated app passed doctor, frozen check, lint and its native test. The [Web trial](../framework/test/help_desk_tests.blood) passed focused check, lint and one native case. With no developer tools on its path the release processed jobs, recorded one reply, accepted one follow-up and closed one ticket. It denied another team and customer, kept staff notes private and withdrew image access on revocation. Signed fixtures used a separately reviewed PNG, a raw MIME follow-up and recorded email.

- **E03** — The preparation tool passed frozen check, lint and its test. The generated app and [native integration](../framework/test/newsroom_tests.blood) passed check and lint. A fresh project ran from a source-free bundle on loopback. A private preview required a grant for the exact revision. Approval updated a stable feed ID. A paginated withdrawal resumed after interruption and a request with the old validator returned 404. This covers one origin and a fictional CMS.

- **E09** — The [browser trial](../framework/test/browser/project_board_tests.blood) passed check, lint and one native test with no skips. A generated SQLite app passed 11 tests. The release ran on loopback with supplemental Wasm and host assets and no tools on its path. Two profiles saw one rejected edit, then converged at revision 3. Revocation blocked subsequent reads, presence and writes. A third profile opened the detail route without scripts. A dedicated app command uses one process and polls one tab per account.

- **E01** — A fresh static project exported ten files across two themed mounts. The [Chromium trial](../framework/test/browser/portfolio_tests.blood) exercised validation and submitted one lead to the correct SQLite account with scripts disabled. The public files stayed byte-identical. The packaged server also ran with an empty tool path. No live mail or hosted form service was used.

- **E02** — The [handbook](../examples/handbook/README.md) preparation test and [browser trial](../framework/test/browser/handbook_tests.blood) passed. A guide rename and French withdrawal produced matching clean and incremental exports. Crawled links, feeds, heading search, the language switch, the old address and the alphabetical index worked from files alone. The recipe uses local packages and the pinned Blood Web host.

- **E12** — All 11 generated tests passed on each engine. The [loopback trial](../framework/test/knowledge_desk_tests.blood) generated a new CLI 0.0.19 server, moved its release and checked the two teams’ prompts, answers and citations. Revocation from another database connection suppressed a pending answer and blocked history and citation reads. The deterministic model ran locally.

These checks used newly generated applications. A local example still needs a CLI recipe and a separate release check.

## January 1, 2027 · Local extension trials

- **X20** — The [operations trial](../framework/test/operations_tests.blood) passed with two independent consumers. The [telemetry exporter](../extensions/vamp_otel/README.md) passed frozen check, lint and five tests on each engine, including exact OTLP fields, a two-attribute limit, 257 rejected submissions and recovery. During the Web outage test all 256 requests returned 204. Eight events reached the disconnected collector and 248 dropped at the bounded channel. A second job attempt completed, taking the collector drop count to nine. Reporting resumed on reconnection. The [operator dashboard](../extensions/vamp_job_dashboard/README.md) passed frozen check, lint and two tests per engine. The private HTTP view linked request 57 to two attempts. Ordinary and revoked users, foreign origins, invalid tokens and stale confirmations could not authorize a retry. One accepted action created one operator audit row. The collector ran in memory with no network capability. No public route or external reporting was enabled.

- **X08** — [Sign-in links](../extensions/vamp_signin/README.md) and the isolated Web consumer passed frozen check and lint. The adapter passed one native test and the pinned OIDC 0.0.2 callback suite passed 12. Both Web cases passed without skips. A local Botan MFA grant and recorded provider identities exercised explicit confirmation, cancellation, two organizations, issuer change, unlinking, lost-factor recovery denial, single-use recovery and disabled accounts. ChromeDriver attached a CTAP2 fixture, changed user verification, removed the authenticator and opened an empty replacement. This establishes virtual device control only. The pinned Blood host lacks the application bridge for registration and assertion, and there is no configured relying-party verifier or live issuer.
- **X01** — The development CLI passed frozen check, lint and 28 native cases, including rollback after interruption, setup and receipt validation. The [Web integration](../framework/test/extension_lifecycle_tests.blood) passed 1/1 with that CLI. The published 0.0.19 CLI reports an unknown command and the same test explicitly skips. A generated HTML project cached both reviewed tags and upgraded Image 0.0.6 to 0.0.7. The noninteractive offline plans matched application, repeat upgrade was empty, explicit setup worked and a conflicting tag left the inputs alone. Removal retained the edited starter and storage, kept the migration registry and shared HTML dependency for SEO and booted a moved release without the CLI. This covers the reviewed Image transition, with other installations left manual.
The source packages under [extensions](../extensions/README.md) have independent manifests and locks. These checks used Blood 0.0.24 and temporary consumers. No package was published or added to the CLI registry.

- **X15** — The package passed check, lint and four tests on both engines. Web passed focused check and lint and the native Chromium trial with `VAMP_TEST_BROWSER=1`. Disk-backed transfers of PNGs above 1 MiB used 256 KiB parts while independent SQLite writes continued. Worker-generated variants at 128 and 512 pixels loaded at 390 and 1280 CSS pixels. Anonymous and revoked requests returned 404. The S3 adapter used recorded HTTP, with no hosted bucket.

- **X14** — The standalone parser passed check, lint and five tests on both engines. The native [mailbox consumer](../framework/test/fixtures/mail_ingress/consumer_tests.blood.in) accepted one reply after signature verification and rejected tampering, ambiguous recipients, unknown senders, bounces, automatic messages and unsupported or oversized files. No external ingress was enabled.

- **X19** — The adapter passed check, lint and four tests on each engine. The native [Web trial](../framework/test/shared_store_tests.blood) passed check, lint and both consumer cases with `VAMP_TEST_REDIS=1`. Two processes shared a temporary Redis 7.4.12 on loopback. They checked concurrent counts, expiry, outage denial, withdrawal, recovery and the independent SQLite baseline. TLS, authentication and hosted failover remain outside this trial.

- **X18** — The package passed check, lint and four tests on each engine. The isolated listener, Wasm client and [browser trial](../framework/test/browser/presence_tests.blood) passed check and lint. Chromium passed the native trial with three tabs in two profiles. A controlled clock, expiring in-process leases and bounded polling exercised suspension, tenant isolation, revocation and sign-out. Cross-process delivery and durable messages are separate.

- **X16** — Four package tests passed on each engine. The [consumer](../framework/test/fixtures/recurrence/consumer_tests.blood.in) replayed the fixed UTC scheduler, moved one class, cancelled one already leased and matched the dates in the calendar and reminder queue. Both Toronto clock changes were checked. Only bounded weekly rules are supported.

- **X02** — Six tests passed on both engines. A [two-brand Web trial](../framework/test/theme_tests.blood) checked real fingerprinted asset requests, contrast, labels and keyboard focus at 390 and 1280 pixels. An edited header survived an upgrade and removing one brand preserved the other byte for byte. CLI catalog registration remains separate.
- **X24** — Five tests passed on both engines. The [Web trial](../framework/test/fixtures/graphql/consumer_tests.blood.in) queried two authors and 160 visible posts in two SQLite queries. Hidden, foreign and unauthorized rows left pages and totals unchanged. Rejected requests issued no queries. The reader accepts named queries, literal pagination and one list relationship. Variables, directives, introspection, writes and subscriptions remain out of scope.

- **X17** — Five package tests passed on both engines. The [stock report](../framework/test/fixtures/report/consumer_tests.blood.in) resumed after rollback and a lost lease. Filtered pages and formula-safe CSV agreed on a total of 19. The trial checked multiline fields, quoted text and ZIP contents. The private UTF-8 file uses text/plain. Membership loss and expiry blocked downloads before purge.

- **X12** — Four package tests passed on both engines. In the [stationery trial](../framework/test/fixtures/cart/consumer_tests.blood.in), a nested form accepted two variants and rejected client prices. Two buyers competed for one remaining item. Only one hold committed. The signed event and replay produced one fulfillment. The package tests also checked cancellation, expiry and late payment. No live order was created.

- **X13** — Four package tests passed on both engines. The [consumer](../framework/test/fixtures/notification/consumer_tests.blood.in) replayed one event and kept five entries and four jobs. It used the latest French destination, retained inbox access after a 503 and suppressed delivery after opt-out or membership revocation. No email left the HTTP stub.

- **X11** — Three tests passed on both engines. The [membership consumer](../framework/test/fixtures/billing/consumer_tests.blood.in) paired a signed event with a stubbed Stripe checkout and an independent subscription record. A substituted customer left review pending. Late renewal, cancellation and a repeated refund converged with a fresh provider snapshot. Only the app decides access. No live payments were made.

- **X07** — Three package tests passed on each engine. The [staff trial](../framework/test/fixtures/audit/consumer_tests.blood.in) rejected a forged tenant and rolled back a change, its history and the job checkpoint together. After a retry, version conflict, membership revocation and restart, the reviewer saw one applied change, one conflict and two skipped rows. Private form input stayed out of the audit history.

- **X10** — Three package tests passed on each engine. The [Web consumer](../framework/test/fixtures/webhooks/consumer_tests.blood.in) verified signed offline Stripe and Resend events, rollback on failed job enqueue and deduplication across restarts. A local receiver rejected duplicate and older effects after an acknowledgement loss. Disabled destinations, lease expiry, bounded retries and authorized replay were checked. No public endpoint or live transport was used.

- **X22** — Six package tests passed on each engine. The [Web trial](../framework/test/retrieval_tests.blood) captured local chat requests for two tenants and checked source revisions, per-chunk revocation, cancellation and scoped tool reads. Delivery pulls bounded chunks from a completed reply. Provider token streaming remains untested.
- **X23** — Five package tests passed on each engine. The [directory trial](../framework/test/map_directory_tests.blood) checked one scoped SQLite query, two languages, paging, date-line results, matching map and link IDs, denied rows and revocation. The map uses local artwork and a fictional geocoder.

- **X21** — Both packages passed five tests each on both engines. The [rollout trial](../framework/test/rollout_tests.blood) passed in an isolated workspace and in Web. HTML and JSON held one decision through a policy change. Switching accounts and revoking access prevented reuse. Consent withdrawal and expiry removed usage records. Storage is in-process. No external service received data.

- **X04** — Seven package tests passed on each engine. Both [collection cases](../framework/test/cms_source_tests.blood) passed, including a fresh CLI 0.0.19 app using embedded Hemocortex. The tests compared published posts with recorded API pages, interrupted a sync, invalidated an author link and retried an expired cursor. Draft and public editions stayed separate. Hosted providers and media transfer remain untested.

- **X03** — Seven package tests passed on each engine. The [source trial](../framework/test/content_source_tests.blood) passed five editions through the V08 planner, comparing HTML, navigation, author and image references, a move, broken anchor and repair. Front matter is flat and the input collection must already be public.
- **X05** — Six package tests passed on each engine. The [feed trial](../framework/test/feed_tests.blood) compared mounted Web routes with parsed RSS, Atom, JSON Feed, alternate links and sitemaps through translation, rename and withdrawal. The existing SEO adapter supplies canonical URLs. The trial cannot remove copies already downloaded.
- **X06** — Four package tests passed on each engine. The [search trial](../framework/test/search_tests.blood) exercised public discovery, private projections, withdrawal and an actual Blood Wasm finder in Chromium. The alphabetical index remained usable with scripts disabled. The public index is limited to 256 visible documents and 64 KiB per language.

## January 1, 2027 · Local framework checks

- **B13** — The [queue suite](../framework/test/queue_control_tests.blood) passed all nine cases with `VAMP_TEST_PG=1` on SQLite and a disposable PostgreSQL 18.7 cluster. Against 80 urgent exports, ordinary work took the fourth claim. Reopening the database for every grant preserved the eight-turn cycle and the two middle tiers. Two worker processes competed for one account. Killing the holder freed capacity at expiry. Stale completions, exhausted attempts, cross-queue claims, denied controls and repeated confirmations were rejected. Cancellation preserved the prior committed batch. A failed PostgreSQL audit write rolled back the queue change. The paired development workspace passed frozen check and focused lint. Template regeneration matched the checked-in source. All 33 paired queue, worker, tracing and CLI cases passed with no skips. All 28 cases in the CLI command, generator, output and worker-settings selection passed after updating the command inventory. A [fresh generated SQLite app](../framework/test/jobs_smoke_tests.blood) checked pause, resume, retry, cancellation, status and the audit rows through the CLI. The [embedded Hemocortex fixture](../framework/test/fixtures/hemocortex/jobs.blood.in) passed on the same turn order. Use matching development builds of Web and Vamp CLI. These commands have not been released. An independent clean Web copy passed 284 of 284 native cases with no skips. That selection covered `web/` and `server/` with the image worker and PostgreSQL, plus queue control, reservations, schema rollout, tenant boundaries, service tracing and staged uploads.

- **B14** — All four [document cases](../framework/test/browser/document_editor_tests.blood), 26 regressions and four WebKit host tests passed with frozen check and clean lint. WebKitGTK 2.54.3 used real selections, plain clipboard paste, emphasis, link rejection and correction, both list styles and one command undo. Script-free Chromium 159 and the native host matched the tree, escaped markup and plain text. A concurrent writer forced explicit review with the draft and focus intact. Revoking the attachment blocked a save and redacted the next read. The [native extension](../tools/webkit/README.md#edit-a-structured-document) runs only on the loopback fixture. The stock Blood DOM host lacks textarea offsets. Raw HTML import stays disabled.
- **A04** — All five [account cases](../framework/test/account_lifecycle_tests.blood), 14 regressions and three CLI generator tests passed. Two workers shared a `vamp_throttle` counter and only one redeemed a recovery code. Pending enrollment, expiry, replay, factor downgrade and revoked sessions were denied. Two Chromium profiles verified individual and full logout across restarts. The development CLI generated a [staff app](../examples/staff/README.md) that passed frozen check, both migrations and all five native session and MFA cases with `vamp_auth` 0.0.2 and Botan 3.14.1. Identity data was fictional, mail stayed in a local recorder and live sign-in remains disabled.

- **I10** — The [Chromium 159 probe](../framework/test/browser/offline_guide_tests.blood) installed the guide on Linux, stopped the server and browser, and opened it from the installed entry offline. The public pine link and a missing page worked. A truncated JSON response preserved the first edition. A retry replaced it and online reload recovered after clearing storage and the HTTP cache. The reader rechecks storage before writing and preserved a newer edition from another reader. Simultaneous writes across tabs are still non-atomic. Blood 0.0.24 frozen checks, lint and 12 native unit cases passed. After the image and storage changes, all six publishing cases and both installed browser trials passed again without skips. The unmodified DOM host has no service worker or Cache Storage commands. Offline launch requires a fresh HTTP-cached shell.

- **Roadmap checks** — The [helper](../tools/roadmap/main.blood) now checks the opening totals in both documents and compares each brief with the verified checklist. It ignores older dated totals. Generated briefs distinguish new work from rechecking a recorded result. Frozen check and lint passed and the helper checked all 172 briefs. The default and native test runs each passed 12/12. Forcing the VM alone ran 11 tests and refused the filesystem case, which needs native execution. Completion still requires the feature's own evidence.

- **S13** — All three [private fanout tests](../framework/test/private_fanout_tests.blood) and both existing Journal socket suites passed. A writer and subscriber shared a disposable SQLite file. Native WebSockets reached revision 8. Two independent Chromium profiles used the pinned full Blood Web host for WebSockets, switched to HTTP during an adapter outage and reached revision 7 on the surviving reader after an explicit HTTP-only switch. Both transports covered restart, reconnect, denial after revocation, a two-socket limit and teardown. A slow reader held at most one hint. The [probe](../framework/journal/app/channels/README.md#private-delivery-across-two-processes) remains loopback-only. Generated apps do not enable it.

- **E08** — The [installer](../tools/dispatch/main.blood) passed check, lint and its native test. [Dispatch](../examples/dispatch/README.md) passed the shipment transaction test in the generated app. Web check and lint were clean and the [native trial](../framework/test/partner_service_tests.blood) passed 1/1 without skips. A second fresh API app published four operations, moved its release without HTML or assets and ran with an empty tool path. The client matched validation, followed Location and rejected cross-account access. A repeated carrier scan, lost acknowledgement, expired lease and fenced retry left one transition and one committed receiver effect. Both partners and the pull receiver ran locally. No live carrier or public package was involved.
- **P10** — Nine native Web cases passed with VAMP_TEST_CONTAINER=1, zero skips and clean lint. Ten CLI release cases also passed. Static, native and isolated container runs agreed on UTF-8 bytes, a 307 destination and a 404. SQLite counts were 0, 1 and 1 on each dynamic target across replacements. Three local cold invocations took 8.24, 6.31 and 7.30 ms under a 2 s deadline. The same server could not link for wasm32-unknown-unknown because clock and file imports were unavailable. The CLI consumes an opt-in private route contract. Deployment profiles assume configured workers and storage. No hosted serverless or edge runtime was exercised.
- **X09** — All six native and five pure VM cases passed in the optional package. The combined Web suite passed nine native cases, including a mounted schema from the same version 1 declarations exported by the CLI. An authenticated SQLite write returned the published example. Blank input matched the declared 422 code. Two exports matched exactly, rejected extra example fields and omitted an internal controller. No registry change or publication.
- **I09** — The [workspace test](../framework/test/browser/workspace_tests.blood) kept one document across filtered task links and Back. It also checked direct entry, reload, unknown routes, blocked startup, account change, denied edits, successful completion, revocation and exit to a page with no scripts. One [cache-disabled Chromium 159 run](../framework/probes/workspace/README.md#reproduce) transferred 84,151 initial bytes and 758 task bytes for the island, compared with 121,471 and 347 for the workspace. Timings include WebDriver. Blood 0.0.24 frozen check, lint, 26 native cases and all three I08 and V12 regression cases passed locally.
- **D13** — All 19 native model, form and nested editor cases passed. Both generated ownership tests passed in a fresh project, including the scheduling step and an unchanged normalized edit. The scheduling example leaves the default two-column schema alone. Applications declare editable fields, validation order, status transitions and storage. Eight CLI mail and API tests also passed against the combined development workspace.
- **W08** — A frozen writer accepted an optional response field and rejected an in-place rename. Both versions used one SQLite record over loopback. Authorization, CSRF, revision checks, error fields and the public projection held. A lost acknowledgement after commit produced one attempt. All 14 native cases passed. A fresh CLI-generated project passed check, lint and all three generated API cases. Production writes remain disabled until the app supplies its providers.
- **W09** — All six [response-policy cases](../framework/test/browser/response_policy_tests.blood) and 30 regressions passed with Blood 0.0.24, frozen check and zero lint findings. Chromium read JSON across localhost and 127.0.0.1, blocked a second read, saw a denied form write and hydrated the filter with the pinned Blood DOM host at `6c5bf35`. The suite also checked the registered route for preflight, cache variants, missing host diagnostics, error headers and session denial despite an allowed Origin. The [opt-in policy layer](../framework/web/CONFIG.md#declare-browser-policy-per-route) covers buffered application responses. No hosted deployment was tested.
- **I08** — In the [Chromium 159 trial](../framework/test/browser/navigation_data_tests.blood), the layout and both islands made one initial query and zero hydration reads. One public preview sent 67 JSON bytes within a 128-byte budget and received a fresh 304 on use. A withdrawn preview stayed hidden. Reversing visits and switching accounts canceled two reads with no private prefetch or repeated write. Ordinary links worked with Wasm blocked. The [fixture](../framework/web/ISLANDS.md#share-a-read-across-a-layout-and-two-islands) uses local memberships. Blood 0.0.24 frozen check, lint, Wasm validation, 35 native cases and the two V12 regressions passed.
- **P09** — All 24 native checks passed with zero skips and clean lint. A recorded request followed a miss through a failed job and its retry to one mail delivery. The bounded reporter kept a single failure and omitted raw inputs. A one-event subscriber dropped nine events without interrupting delivery. A missing correlation table counted the missed link and left the job usable. Reporting and deduplication are in process. Persistent correlation requires opting into the side table.
- **T07** — All four native cases passed with the development CLI. A fresh app ran three generated mailer tests. Two parallel fixtures kept clocks, jobs and deliveries isolated. Loopback requests checked field errors, redirects and exactly one due delivery. Chromium with ChromeDriver submitted the same form by keyboard and confirmed the receipt after refresh. No browser skips or outbound mail. The extra loopback host lives in test fixtures.
- **B12** — All four [staged upload tests](../framework/test/staged_upload_tests.blood) and 25 regressions passed with zero skips. Verified progress on a second connection during transfer and verification, changed bytes, size limits, revoked access, retained files through rollback, duplicate claims, expiry races and retryable cleanup. The [new migration and workflow](../framework/web/STORAGE.md#keep-an-upload-through-form-errors) bound reservations to 8 MiB and 1–900 seconds. Frozen check and lint passed. A disposable in-process store exercised the pinned S3 client. No remote bucket was used. The adapter lacks enforceable direct grants and version-addressed reads.
- **W07** — All seven [nested-form tests](../framework/test/nested_form_tests.blood) and 26 regressions passed with no skips. Chromium focused the invalid quantity, kept the unsaved rows and removal selection and submitted a keyboard correction. Both transports agreed on field paths and codes. Foreign, stale and wrong-origin writes were refused, a late insert failure rolled back earlier changes, and an omitted line survived. Frozen check and lint passed. The [form helpers](../framework/web/CRUD.md) cover one level, 32 rows, 16 fields per level and 65,536 bytes. The app owns validation and conditional writes. The database trial used SQLite.
## December 31, 2026 · Local framework checks

- **V12** — The two [panel tests](../framework/test/browser/panel_tests.blood) and 21 stream and navigation regressions passed with zero skips. Chromium 159 accepted input while another panel waited. The tests checked authorization before streaming, sibling state on retry, a 12-second timeout, cancellation after disconnect, dialog focus, Back and direct visits and retries without Wasm. Frozen check and lint passed. The [streaming fixture](../framework/server/STREAMING.md) used a direct connection. Proxy buffering remains unmeasured.
- **A05** — All three [tenant-boundary cases](../framework/test/tenant_boundary_tests.blood) and 27 regressions passed with frozen check and lint. The [fixture](../framework/web/IDENTITIES.md#keep-one-tenant-through-a-request-job-or-subscription) used the test-only permissions package, identical local IDs, two warm caches and two open subscriptions. Revocation prevented delivery, reconnect and queued effects in one tenant. The other tenant still received its update. Role downgrade and inactive sessions also denied access. The test exercised application channels and a reopened SQLite store locally. Network sockets and production providers were outside this check.
- **V11** — Both [revision tests](../framework/test/editorial_revision_tests.blood), a second Chromium run with JavaScript disabled and the original delivery and mixed-release cases passed. The trial checked two editor grants, revocation, expiry, stale and foreign writes, rollback, exit, withdrawal, draft isolation and three exports. It caught a referrer policy that blocked legitimate forms. Frozen check and lint passed. Publication queues an export after commit. Previous static files remain readable until replaced.
- **D10** — All three [report tests](../framework/test/scoped_report_tests.blood) passed uncached with SQLite and PostgreSQL 18.7 in Web and the combined CLI source workspace. Four batch sizes yielded the expected ordered keys with one query per batch. Empty groups, visible line totals, repeated dates, scope changes and the bounded CSV matched the fixture. Frozen check and lint passed. The [cursor](../framework/README.md#batch-a-customer-report) assumes a stable snapshot for a consistent multi-batch export.
- **V10** — All six [regeneration tests](../framework/test/regeneration_tests.blood) and 14 regressions passed with frozen check and lint. Concurrent cold reads shared one render. Rollback, tag and path invalidation, expiry, render failure, size limits and a withdrawal racing refresh were tested. Withdrawn pages return 404 even against old validators. [Regeneration](../framework/server/regeneration.blood) is process-local. Apps must supply the complete public revision and deliver invalidations after commit. Static hosts are rejected.
- **D12** — Both [PostgreSQL rollout tests](../framework/test/schema_rollout_tests.blood) and 13 schema, database and checkpoint regressions passed. Disposable PostgreSQL 18.7 clusters matched clean replay before and after contraction. A second connection edited a row during backfill. Lease rollback, interrupted work, two unsafe contractions, missing or reordered indexes and a changed default were exercised. The [catalog](../framework/README.md#rehearse-a-postgresql-rollout) refuses unsupported objects and replicas. Frozen check and lint passed. This covers ordinary tables in `public` and leaves production databases and CLI defaults unchanged.
- **D11** — The [reservation suite](../framework/test/reservation_tests.blood) passed all three tests using file SQLite and PostgreSQL 18.7. Racing actors and duplicate keys left one reservation and one confirmation job. Discarding the committed result and replaying over a fresh connection returned the same ID. Changed intent, revoked access and forced rollback preserved the expected state. Frozen check, lint and seven existing job and mutation tests passed. This checks committed jobs, without sending email.
- **V08** — The [collection tests](../framework/test/collection_tests.blood) compared clean HTML and private input reports across 11 publications. Editing an author refreshed the index and both dependent guides while reusing a third. Six rejected changes preserved the last good edition. Frozen check, lint and all six V04/V08 cases passed. The JSON fixture relies on an explicit complete snapshot before inferring deletions.
- **V09** — The [route plan](../framework/web/delivery.blood) drives both export and [request dispatch](../framework/server/routing.blood). The [six new tests](../framework/test/route_plan_tests.blood) exercised real files, HTTP GET and HEAD in two locales, rule origins, redirects, protected rewrites and rejection before staging. They caught two precedence cases involving unrelated short paths and a literal POST route. Frozen check and lint passed and all 30 selected native cases passed. The plan is opt-in. This was a local test with no deployment.

## December 31, 2026 · Framework, extension and application planning

- **Proposed** — Added 15 [full-stack workflows](15-full-stack.md), nine [content, navigation and deployment workflows](16-modern-web.md), 24 [extension projects](17-extensions.md) and 12 [application trials](18-applications.md). The [ownership map](ARCHITECTURE.md) records which components to change and how to check each group.
- **Verified locally** — Blood 0.0.24 resolved all 172 briefs with one starting task, no cycles and one ownership entry per task. The helper reported 111 verified tasks. All 12 application paths rendered. In `tools/roadmap/`, check and lint passed and all ten tests passed on both the default and native engines.
- **Remaining** — Implementation and acceptance of every new brief remain open. The existing R04 installed trials and hosted release comparison are unchanged. This planning update adds no package, generator or public release.

## Web and CLI 0.0.19 checkpoints

### December 31, 2026 · R04 live Android build

- **Local host** — The [fixture](../framework/probes/connected/README.md#use-a-fixed-loopback-port-for-a-device) accepts a fixed port on IPv4 loopback. The opt-in [Android entry points](../tools/story_android/live.blood.in) run a dedicated Blood HTTP worker across callbacks. While attached, only that worker can claim and complete reads. The Linux [release driver](../tools/story_android/abi/main.blood.in) fetched a real story, tapped through to detail and tested Back, blur, focus, explicit suspension, sign-out and close on three consecutive runs.
- **Tests** — Frozen check and lint passed. All 34 connected native cases passed uncached, including Chromium and the two Linux readers. Both server integration tests passed. The staging and packaging tools each passed four cases on both engines.
- **Build** — Blood 0.0.24, Android NDK 27.0.12077973, API 34 and build tools 34.0.0 produced two identical headers, locks, libraries and 865,709-byte unsigned APKs. One build used a separate source copy. A disposable development signature and alignment verified locally. No release key or store upload was involved.
- **Display change** — Rebuilding a separate source copy with the title prefix produced an 865,893-byte unsigned APK. The first run caught stale expected titles in the scheduling tests. After updating the expectations in that copy, Chromium and both Linux readers agreed with the changed projection at cursors 0, 1, 3 and 4.
- **Installed Android trial** — A Pixel 6 emulator on Android 14 (Google APIs revision 14, x86-64 with ARM64 translation, emulator 37.3.10, KVM) launched the debug APK. Android, Chromium and the authorized API agreed on Lake and Ridge at cursor 0, Snow and Lake after publishing at 1, Lake and Ridge after backgrounding and withdrawing at 3 and Snow and Lake after reconnecting at 4. System Back returned from detail. During the outage the titles cleared. Browser sign-out blanked the installed reader and the API returned 403. The first row overlapped the status bar. A new test reproduced zero top clearance and passed after moving the controls below the status area.
- **Corrected builds** — The [final build](../tools/story_android/README.md#local-evidence) and clean copy matched byte for byte, including 866,423-byte unsigned APKs. The 866,544-byte changed-rule APK matched the prefixed Chromium titles through publish, open detail, edit, withdrawal and recovery. The API retained unprefixed titles. With the ordinary build restored, Home took the held request count from one to zero and return showed the new row. Sign-out cleared both builds. The Linux release driver and all 35 native connected tests passed after the layout change. The test key was discarded, port forwarding removed and the emulator shut down.
- **Remaining** — Verify pause and window loss separately from focus events. An iOS Simulator trial needs macOS and Xcode.

### December 31, 2026 · Local mobile and hosting checks after release

- **R04 reader** — The [polling worker](../framework/probes/connected/clients/ABI.md#drive-a-reader-from-a-blood-host) waits for the foreground and surface, bounds the reader to one request and cancels during suspension. A denial previously skipped the clearing frame on both targets. Two failing frame tests now pass and inspect the empty layout and accessibility data. Both Linux entry points matched across two clean builds. Both independent release library drivers passed all 12 checkpoints.
- **Checks** — Closing a mailbox could leave old titles visible or deliver a queued response. The [regression test](../framework/probes/connected/clients/transport/poller_tests.blood) failed before the fix and passed for both buffered and displayed replies afterward. Frozen check and lint passed with zero findings. All 31 native tests under `framework/probes/connected/` passed uncached with Chromium enabled, including all seven transport checks.
- **Live comparison** — With the pinned Blood Web host, Chromium 159.0.8154.112, both Linux surfaces and the API agreed at cursors 0, 1, 3 and 4. The [scheduled trials](../framework/probes/connected/mobile/polling_tests.blood) queued a replacement request before the server released the held response, retried a dropped connection and stopped after revocation. The OS events and scheduling clock were simulated.
- **Android** — Two [ARM64 builds](../tools/story_android/README.md) using Blood 0.0.24, AOSP NDK r27 and Debian AAPT2 produced identical headers, libraries and 598,860-byte unsigned APKs. The shared display edit changed the APK and preserved the header and lock. All six staging and packaging tests passed on both engines, including AAPT2. The four upstream JNI and Vulkan tests ran with Linux stubs.
- **Generated server and export** — The [host comparison](../tools/host_check/README.md) used Vamp CLI 0.0.19 to generate a two-page static guide and a SQLite server. The relocated Linux x64 server ran without the compiler. All 17 requests passed before and after a process restart on the same port with no reseed. The seven response digests matched. A new seeded database changed only the post digest and failed comparison. Altered static bytes, a missing receipt and the wrong target failed too. The comparison tool passed four tests on each engine and the server app passed 14. Both passed frozen check and lint.
- **Hosted comparison pending** — These requests went to loopback. The Cloud pilot does not yet admit a persistent SQLite workload. Repeat on an authorized storage-backed test deployment, recording process replacement and storage identity separately from the HTTP comparison.
- **Remaining mobile work** — The stock platform hosts still need to forward lifecycle events and trigger the worker. The SDK check for iOS Simulator failed on Linux without Xcode. Neither an installed Android activity nor an iOS scene has been verified. R04 remains open.

### December 31, 2026 · Public release

- **Released** — [Vampiric Web 0.0.19](https://github.com/VampiricHQ/web/releases/tag/v0.0.19) points to `09eb73f` and [Vamp CLI 0.0.19](https://github.com/VampiricHQ/cli/releases/tag/v0.0.19) to `1784613`. The public Linux x64 archive and checksum file matched the tested build. The [installer](https://vampiric.dev/cli/install.sh) installed into an empty home and upgraded an isolated 0.0.18 installation, preserving the previous working launcher. The online update preview reported Web current and the publicly installed CLI rebuilt the blog.
- **Live demo installs** — With the final archive, all three example plans matched what was installed. Each installation passed frozen checks and boot tests, preserved local edits on conflict, and applied four then zero Hemocortex migrations on repeat preparation.
- **Public sites** — All 65 index pages on [vampiric.dev](https://vampiric.dev/) and its 404 response matched a clean 66-page export of `92755a7`. The [release post](https://vampiric.dev/blog/web-0-0-19/) credits the Blood team and includes the conditions and outliers from the paired 252-page runs. The [roadmap](https://vampiric.dev/roadmap/#mobile) keeps mobile under Coming soon. The [Hemocortex quickstart](https://hemocortex.com/docs/), [company site](https://vampiric.tech/ecosystem/) and both public Cloud homepages matched their exports. The first Cloud comparison saw different bytes immediately after publication. Both hostnames matched on direct verification. The [deployment rerun](https://github.com/VampiricHQ/vampiric.cloud/actions/runs/53080440872) passed on the same commit.
- **CLI** — `vamp update --cli-only` upgraded an isolated 0.0.18 installation and produced the same executable as the public installer. The native CLI, distribution and publication run passed 528 cases initially. The two-app rename and migration test hit its six-minute child process deadline during cold compilation. It passed with the same assertions and a longer test harness budget. The three opt-in tests then passed against the package, covering the fresh app fingerprint, the Hemocortex adapter and live examples. Together these cover all 532 selected cases.
- **Remaining** — Compare server and static deployments on a real Cloud host. The local rehearsal does not establish hosted performance or persistence. Mobile device checks remain deferred.

### December 31, 2026 · Release verification

- **Merged** — [Web #319](https://github.com/VampiricHQ/web/pull/319) fixed the standalone static build. The five-file runtime is checked without the mixed planner. The public sites built against that revision.
- **Deployment rehearsal** — The local Cloud platform accepted the upgraded static and server runtimes. Its native release passed health and readiness checks after a restart, with 25 migrations on first preparation and none on the second. The static fixture and Canvas exporter repeated their outputs, detected altered bytes and restored the previous release. This is local evidence only.
- **Archive checks** — The CLI and tutorial pins use matching revisions and SHA-256 digests for Nightwire, Coven and Fangmates. Release checks include the packaged binary, installer and public guides.
- **Verified locally** — The Linux x64 package passed the manifest check. Its SHA-256 is `088f4c8d646f1cbfd4e5e01b6a1104b71c2f22e42e2a49e6e2c0974a465f24c1`. Installing over 0.0.18 saved the previous launcher. A fresh `vamp new field_notes --yes` built three pages and six files. Only the archive references the 2,155-byte script. All three pages were checked for SEO and each correctly reported the missing public origin. The installer refused a downgrade while 0.0.18 was still public.
- **Examples** — Nightwire, Coven and Fangmates passed their opt-in PostgreSQL tests on an isolated PostgreSQL 18.7 cluster. Each scenario had a fresh database. All six native MySQL tests passed without skips on isolated MySQL 8.4.13 sockets. The three cold server builds took 163 to 223 seconds, longer than the 150-second test deadline. Each test ran unchanged after precompilation.
- **Cloud** — The local platform now has an opt-in `--vamp-web` plan for trusted root-mounted Web exports. Its separate format checks the two pinned scripts and license, page references, Wasm and the island manifest. The six-file blog and a thirteen-file island starter passed promotion and rollback. All six altered builds were refused. The original seven-file static plan was unchanged. All 49 platform tests passed on both engines. Studio passed 650 native tests and the Chromium publish flow. Twenty additional browser tests were skipped.
- **Package verification** — The [CLI release change](https://github.com/VampiricHQ/cli/pull/4) is on main. The archive and checksum file downloaded from the draft match the local build. Both fresh-app fingerprint checks, the five generated publication tests and the SQLite-to-Hemocortex installation test passed.
- **Packaged applications** — Chromium verified the automatic blog and islands with the final distribution. The offline upgrade from 0.0.18 preserved the database, custom SEO adapter and export. All five Studio integration tests passed, including a Nightwire edit across restarts. The [Nightwire](https://github.com/VampiricHQ/nightwire/pull/3), [Coven](https://github.com/VampiricHQ/coven/pull/3) and [Fangmates](https://github.com/VampiricHQ/fangmates/pull/3) updates merged. Each demo passed its release and standalone database exercises. On the busy build machine, several clean compiles exceeded their deadlines. Prebuilding the targets let the same assertions finish.

### December 31, 2026 · Release preparation

- **Fixed** — The small static runtime used by the documentation sites missed a helper from the mixed delivery planner. The new standalone check builds the five Blood modules without the rest of Web. All 32 route and delivery checks passed after moving the helper. Real site updates now check successfully.
- **Verified locally** — The CLI checks and lints use the pinned compiler with a bounded allowance for cold builds. The pinned Blood Web hosts, license, templates and browser module matched their sources. The release keeps the previously verified Studio binary.

### December 31, 2026 · Default browser behavior

- **Merged** — [Web #317](https://github.com/VampiricHQ/web/pull/317) and [CLI #3](https://github.com/VampiricHQ/cli/pull/3) add automatic per-page enhancement to the wizard, `--yes`, static sites and full-stack apps. A conventional Blood interaction opts its page into Wasm. The pinned hosts and license ship with the CLI source. Explicit HTML, Preact, Wasm and API modes remain available.
- **Verified** — Chromium exercised the default Hemocortex blog with scripting enabled and disabled. Home and article pages requested no script. The archive loaded one 2,155-byte tap script. The explicit islands starter loaded the DOM host and the selected module. Checks covered static and server builds, all five activation schedules, keyboard focus and input before hydration.
- **Verified** — The generated SQLite and Hemocortex servers ran from their release directories without a working developer `PATH` or `HOME`. Health, readiness and reader requests succeeded and the editor stayed unavailable. The separate Journal executable handled schema, migration and static export without the CLI. A private record stayed out of the export.
- **Merged** — [Nightwire #2](https://github.com/VampiricHQ/nightwire/pull/2), [Coven #2](https://github.com/VampiricHQ/coven/pull/2) and [Fangmates #2](https://github.com/VampiricHQ/fangmates/pull/2) updated their vendored runtime. The CLI installed all three pinned example archives and checked repeat installs, local data and conflicting paths.

### December 31, 2026 · Runtime and compatibility review

- **Implemented** — [Web #318](https://github.com/VampiricHQ/web/pull/318) aligns mounted schemas and static route checks with the router. The [ownership map](ARCHITECTURE.md) covers all 112 numbered briefs. The roadmap checker rejects unknown, duplicated and missing IDs in the map. Its ten tests passed on both engines.
- **Native suite** — Frozen workspace check and lint passed. The Web, Server, Journal, Client, Live, Browser and connected reader selection passed 461 tests with SQLite sessions enabled. All five initially skipped cases then passed with PostgreSQL 18.7 on loopback, covering both Web adapters and three Journal cases. That accounts for all 466 tests in this selection.
- **Verified** — All 32 focused route and publication checks passed. All 16 connected reader and SQLite checks passed with session support. A bad replay tail or mixed snapshot and delta reply hides the affected source and leaves its last committed cursor available for recovery. The linked browser module passed Wasm validation.
- **Verified** — A launcher defaulting to 0.0.28 reproduced the wrong compiler selection. The suite, worker probe and Wasm builds selected the 0.0.24 pin. Seven fixture and Wasmtime tests and five worker tests passed. The local MCP client matched the CLI's JSON docs, checked refusal of an unsupported operation and handled disconnects.
- **Verified** — After a timeout under concurrent builds, a fresh `vamp new book --yes` with the updated local runtime passed both CLI factory tests. The runtime digest changed and the dependency lock stayed identical. A customized SEO source fell back to compilation as intended.
- **Measured** — Both [static export runs](../bench/blood_web/README.md#web-0019-development-check) passed the output checks. Vampiric finished first in 33, 34, 38 and 32 of the 48 pairs for first export, repeat, edit and withdrawal. These measurements exclude compilation, databases and browser work. The earlier HTTP results remain specific to 0.0.18.
- **Verified locally** — The guide site passed 47 tests on each engine and exported 65 pages with Vamp 0.0.18. The company overview passed six native tests and exported five pages with its 0.0.8 deployment pin. Both sites use Blood 0.0.24.
- **Open** — Package and installer publication, deployment of the revised guides and end-to-end Cloud verification are separate checkpoints. The installer still serves 0.0.18. Installed mobile support remains deferred under R04.

## December 31, 2026 · Publication stability and speed

- **Complete** — The generated Hemocortex starter and the CLI renderer reuse typed layout fragments within each export. Fresh files use exclusive creation and checked writes and closes. A failed image check preserved the prior site. All 255 files in the public fixture matched the previous renderer byte for byte.
- **Complete** — Field Notes and Journal reuse statements for bounded sets of query shapes. Tests cover fresh IDs, clock values, pagination, draft visibility, archiving and withdrawal. Frozen check and lint passed. All 470 native core cases passed with PostgreSQL, SQLite sessions and the image worker enabled.
- **Measured** — The [paired results](../BENCHMARKS.md#blood-web-comparison) include 48 pairs per comparison, the Blood Web adapter's default policy and a second run with both readers using prepared statements. All 57,600 timed responses passed.
- **Coming soon** — R04 remains deferred. Installed iOS and Android launches and recovery still need verification. The count remains 111 of 112.

## December 31, 2026 · Release and client verification

The live mobile reader update passed frozen check and lint from a clean
source archive. **All 469 native core cases passed** without skips or
refusals using the selection below. Discovery listed 582 cases in the
workspace. Four separate live checks passed with the pinned Blood Web
checkout, covering mobile and Chromium agreement, two browser profiles,
private SSE and warm visits. After a test-only change to close ChromeDriver
before reporting failures, the live journey passed again. A deliberate
title mismatch in a disposable copy confirmed failure cleanup.

### Earlier checks

The previous replica and mobile update passed frozen check, lint and all
454 native core cases. Its core Blood files match
[Web 1c80e2c](https://github.com/VampiricHQ/web/commit/1c80e2cc140b38c9dddbd623da3fd62b7a42cf3f).
Discovery listed 567 cases across the workspace. The final WebKit worker
and ordinary form suites ran separately and passed two cases each.
Use the distribution Clang for the [mobile UI builds](../framework/probes/connected/MOBILE.md).

From a clean archive of [Web 630ccf3](https://github.com/VampiricHQ/web/commit/630ccf324b35be7085d0e6c90dfcfe94bbfb032c), frozen check and lint passed. Test discovery found 557 cases. The following native **core selection passed all 446**, with zero skips, failures or refusals. Prepare the [PostgreSQL tools](../framework/README.md), a session-enabled SQLite CLI and the image worker first. The independent application and browser tests under `test/` run separately.

```sh
mkdir -p framework/tmp/variant-smoke/tmp/bin
(cd tools/variants && blood build --frozen vamp_variants.main -o ../../framework/tmp/variant-smoke/tmp/bin/vamp-variants)
cd framework
BLOOD_NO_VERDICT_CACHE=1 VAMP_TEST_PG=1 VAMP_SQLITE_SESSION=1 blood test --frozen --engine native web/ client/ server/ journal/ live/ probes/
```

With the matching CLI and distribution Clang, the generated acceptance, upgrade, engine, template, owned scaffold, private storage, desktop and mobile checks passed. A cold Journal command exceeded its test deadline during concurrent builds. The restart and live-update test passed after warming the native build. The [paired benchmarks](../BENCHMARKS.md#blood-web-comparison) record both development runs. The p95 ranking changed between them.

The 0.0.18 Linux CLI archive passed verification. Installing it over 0.0.17 in a disposable home kept the old executable available. Repeating the installation kept the same launcher. The packaged CLI generated both [island starters](../framework/web/ISLANDS.md) without a local source override. All six static pages matched their preview responses. The full-stack release served the home page and four island routes. Both builds shipped the expected host, license and two validated modules. A separate generated island app upgraded with the pinned host and rebuilt six pages.

Asset packaging now checks the combined 16 MiB server limit, including compressed copies. The Wasm asset, parity, behavior and boundary selection passed five native tests with Wasmtime and WABT.

### Connected applications

R03 passed as an experiment with the specified memory fallback. The [nine native checks](../framework/probes/replica/README.md) cover the two-replica journey and changeset comparison. A queued edit keeps its original account and tenant. Both conflict choices check the exact draft and saved story the user reviewed. Truncated replay, simulated filesystem exhaustion and a real SQLite page limit preserve the rows, cursor and pending edit. Two Chromium tabs shared a disposable marker, cleared it and recovered the same public view.

The [WebKit worker trial](../tools/webkit/README.md#test-sqlite-in-a-dedicated-worker) used the pinned SQLite Wasm distribution. The isolated page had a storage quota but the worker had no `opfs` VFS. Its in-memory database disappeared on reload. A separate 3,072-byte public database export survived in the Cache API, matched across windows and passed native SQLite integrity and content checks. The trial verified explicit deletion. Live browser database persistence, automatic eviction and concurrent writers remain outside the result. No application enables persistent sync.

R04 remains open for installed trials. The [mobile readers](../framework/probes/connected/MOBILE.md) now retain early resize events and clear a disconnected source's titles. Android handles Back immediately after a detail opens. Both readers reject late replies from an earlier account. The paired CLI workspace passed all 21 connected tests.

In the [live journey](../framework/probes/connected/live_mobile_tests.blood), both platforms cancelled outstanding HTTP reads during suspension. The two Blood UI surfaces, Chromium and an authorized API read agreed at cursors 0, 1, 3 and 4 after publication, withdrawal, a connection drop and retry. All readers cleared on sign-out. A temporary display change updated all three clients while the JSON rows stayed unchanged. Two clean builds matched byte for byte. The 92,009-byte Wasm module also matched a build without mobile or database dependencies.

Separate Linux processes exercised [seven callbacks per library](../framework/probes/connected/clients/ABI.md). The stock platform hosts still need to schedule reads and forward lifecycle events. The device inventory has no iOS Simulator or Android emulator. Target builds stopped at the missing iOS Simulator SDK and Android NDK. No installed app has been verified.

## December 31, 2026 · Publishing walkthroughs and local development

V07 passed [both guide trials and the corrected public-only setup](../bench/agents/PUBLICATION.md). I07 passed [Chromium development reload](../framework/test/browser/island_reload_tests.blood) and [release isolation](../framework/test/release_smoke_tests.blood). A local trial applied CSS in 86 ms and rebuilt and restored the filter in 1,323 ms. One more key produced one update. A changed contract requested refresh. This is a development adapter for one compatible control. R03 browser persistence and R04 installed devices remain open.

## December 31, 2026 · Island loading, edits and visits

I04 passed the [static and server loading trials](../framework/web/ISLANDS.md#observed-in-chromium). Article and disclosure pages loaded no host or Wasm. Three archive controls shared one host and two modules. A warm native server visit transferred zero additional script or module bytes. I05 passed on a [freshly generated owned Note](../framework/test/browser/island_action_tests.blood) with two simultaneous editors. I06 passed [navigation and revocation](../framework/test/browser/island_visit_tests.blood) for two known layouts. These are Chromium checks. The editor and visits are separate probes.

## December 31, 2026 · Mixed releases and ordinary browsers

V03 passed the [combined release checks](../framework/test/mixed_release_tests.blood). I03 passed on both [generated builds](../framework/web/ISLANDS.md). R02 passed with [two Chromium profiles](../framework/probes/connected/README.md#ordinary-chromium-with-blood-wasm). The [SQLite replica](../framework/probes/replica/README.md) works in native tests. The browser keeps its copy in memory. Fresh [export and HTTP runs](../BENCHMARKS.md#blood-web-comparison) measure the development checkout separately from earlier baselines.

## December 31, 2026 · Publication, typed islands and private subscriptions

V02 verified [a generated directory exporter](../framework/test/static_publish_tests.blood) at two mounts in Chromium. V04 compared [every Orchard file](../framework/test/static_rebuild_tests.blood) against clean renders and checked CLI rollback. I02 passed [component and manifest tests](../framework/web/island_tests.blood), the client boundary and CLI registration checks. R01 passed the [private story stream](../framework/probes/connected/README.md) on a single loopback server. These are checks of the development sources. The [published baseline](../BENCHMARKS.md#blood-web-comparison) predates them.

## December 31, 2026 · Negotiated representations and matched baselines

V06 passed [the release and loopback checks](../framework/server/ENCODING.md) for CSS, Wasm and eligible public HTML. The [Blood Web comparisons](../BENCHMARKS.md#blood-web-comparison) record measured full exports and buffered SQLite reads separately. They do not measure compression or incremental updates.

## December 31, 2026 · Shared pages, ordered HTML and a Chromium host

V01 passed the [real HTTP and static comparison](../framework/test/delivery_tests.blood) across noon and withdrawal, plus [Night Journal's reader comparison](../framework/journal/test/static_tests.blood). V05 passed the [ordered streaming proof](../framework/server/STREAMING.md) including disconnect and drain. I01 passed the [Chromium input and fallback checks](../framework/probes/wasm/README.md#i01--independent-title-hints-in-stock-chromium) with an optional external host. This evidence covers two stable roots and remounting a form inside one. General component lifecycle and delivery remain open.

## December 31, 2026 · Static and server delivery and Wasm islands

The [Blood Web comparison](BLOOD-WEB.md) adds seven [delivery tasks](13-delivery-modes.md) and seven [browser tasks](14-islands.md). All 14 are open alongside the four [connected app experiments](12-connected-apps.md). The verified count is unchanged. Start V01 and I01 independently. Earlier counts below describe the roadmap at each checkpoint.

## December 27, 2026 · Roadmap complete (94 of 94 verified)

Every active implementation card (`F01`, `J01–J05`, `C01–C07`, `G01–G09`, `S01–S12`, `D01–D09`, `W01–W06`, `A01–A03`, `B01–B11`, `P01–P08`, `L01–L06`, `H01–H11`, `T01–T06`) is checked in [ROADMAP.md](../ROADMAP.md#verified-work) and marked verified in its chapter, matching all 94 numbered sections across the eleven chapters. N01–N04 were removed from the roadmap by maintainer direction (`98 − 4 = 94`) and documented in [IDEAS.md](../IDEAS.md); their mobile/desktop/cross-target proof requirements are exploratory, and iOS testing still requires a macOS host.

Roadmap tool checks from the root and `tools/roadmap/`:

- `blood run tools/roadmap/main.blood -- --next` → `94/94 verified` (no queued tasks).
- `blood run tools/roadmap/main.blood -- --check` → `94 tasks, one starting task, all dependencies resolve, no cycles`.
- `tools/roadmap/`: `blood check`, `blood lint` (0 findings), `blood test` and `blood test --engine native` all pass 9 of 9 tests, including a new case asserting that a fully checked `Verified work` list produces `4/4 verified` with an empty ready queue while a properly partial list still queues ready tasks.

Package and opt-in checks already completed on this Linux x86-64 host with Blood 0.0.24 (standalone package tests use their own defaults; framework opt-in tests were forced with their gates so zero skips hid missing coverage):

| Area | Command / selection | Observed result |
| --- | --- | --- |
| Framework static checks | `framework/`: `blood check`, `blood lint`, `blood test --list` | `ok: check`, `0 lint findings`. `blood test --list` now discovers **752** native tests: 751 in the full default run below plus 1 checkpoint-drain regression unit test added afterward (`interactive_metrics_tests.blood`, which passes 3/3 on both default and `--engine native` runs) |
| Framework full default test suite | `framework/`: `BLOOD_JOBS=4 blood test` (exit 0) | **723 passed, 0 failed, 0 refused, 28 skipped** out of 751 picked and executed. Every one of the 28 skips names an unset opt-in gate (`VAMP_TEST_PG`, `VAMP_TEST_WASM`, `VAMP_TEST_WEBKIT`, `VAMP_TEST_WASM_BROWSER`, `VAMP_TEST_SYSTEM`, `VAMP_TEST_BROWSER`, `VAMP_TEST_REPORT`, `VAMP_TEST_SODIUM`, `VAMP_TEST_CONTAINER`) or out-of-roadmap `VAMP_TEST_ARM64_SYSROOT` (N02 in `IDEAS.md`) |
| CLI distribution packager (P04) | `tools/package_cli/`: `blood check`, `blood lint`, `blood test`, `blood run` | Check and lint clean, 2 of 2 tests pass, `blood run` wrote `tmp/vamp-0.0.1-linux-x64.tar`; `test/distribution_smoke_tests.blood` and `test/release_smoke_tests.blood` carry no opt-in skip gate and ran inside the passing 723 default-suite tests above |
| Standalone Blood packages | `check`, `lint`, `test` in `tools/package_cli`, `tools/templates`, `tools/variants`, `bench/agents`, `bench/report`, `bench/http`, `integrations/docs-mcp`, `examples/effects`, `examples/visibility` | All pass, 0 failed, 0 skipped (2 + 1 + 2 + 10 + 5 + 4 + 1 + 1 + 3 = 29 tests) |
| Native launcher and WebKit host workspaces | `check`, `lint`, `test --engine native` in `tools/native_suite` and `tools/webkit` | Both pass all 3 of 3 native tests, 0 skipped |
| PostgreSQL (D03, D05, S09) | `VAMP_TEST_PG=1` via `tools/native_suite` on `web/database_pg_tests.blood`, `web/databases_tests.blood`, `journal/test/adapter_tests.blood`, `journal/test/events_pg_tests.blood`, `test/journal_pg_tests.blood`, `test/pg_fixture_tests.blood` | 11 passed, 0 failed, 0 skipped against disposable PostgreSQL 18.7 clusters (initdb/pg_ctl 18.7) |
| Protected fields (D07) | `VAMP_TEST_SODIUM=1 blood test --engine native test/encrypted_provider_tests.blood` | 1 passed, 0 failed, 0 skipped against host libsodium 1.0.22 |
| Wasm packaging, behavior and boundary suites (H05, H10, plus Wasm parity and sodium rerun together) | `tools/native_suite` with `VAMP_TEST_WASM=1 VAMP_TEST_SODIUM=1` on `test/wasm_assets_tests.blood`, `test/behavior_wasm_tests.blood`, `test/client_boundary_tests.blood`, `test/wasm_parity_tests.blood`, `test/target_smoke_tests.blood`, `test/encrypted_provider_tests.blood`, `vamp/wasm_tests.blood`, `vamp/wasm_abi_tests.blood`, `vamp/behavior_bindings_tests.blood`, `vamp/wasm_behavior_tests.blood`, `test/generated_behavior_tests.blood` | **27 passed, 0 failed, 0 skipped, 0 refused** (`exit=0`); prebuilt `vamp.main` and `journal.main` built cleanly |
| Wasm parity (H02) | `VAMP_TEST_WASM=1 blood test --engine native test/wasm_parity_tests.blood` with wasm-ld, Wasmtime 51 and WABT | 1 passed, 0 failed, 0 skipped |
| Dedicated browser host (H03) | `VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/webkit_tests.blood` | 2 passed, 0 failed, 0 skipped on WebKitGTK 2.54.3 with WebKitWebDriver and Xvfb |
| WebKit reader and editor suites (H05–H09) | `tools/native_suite` with `VAMP_TEST_WEBKIT=1` under `xvfb-run -a dbus-run-session --` on `packaged_client_tests.blood`, `visit_tests.blood`, `visit_order_tests.blood`, `frame_form_tests.blood`, `frame_recovery_tests.blood`, `live_posts_tests.blood`, `behavior_tests.blood` | **7 passed, 0 failed, 0 skipped, 0 refused** (`exit=0`) |
| Chromium keyboard, walkthrough report, generated system/CI and Wasm host probe | `tools/native_suite` with `BLOOD_NO_VERDICT_CACHE=1 VAMP_TEST_BROWSER=1 VAMP_TEST_REPORT=1 VAMP_TEST_SYSTEM=1 VAMP_TEST_SYSTEM_CI=1 VAMP_TEST_WASM_BROWSER=1` on `keyboard_tests.blood`, `report_tests.blood`, `browser_tests.blood`, `wasm_host_tests.blood` | **5 passed, 0 failed, 1 skipped, 0 refused** (`exit=0`). Passed: keyboard disclosure/title focus/refresh without scripts, offline walkthrough keyboard replay at phone width, generated `articles` Post stream on two boots (`VAMP_TEST_SYSTEM=1` also enabled `vamp test system` inside H11 above). The single skip is the documented Chromium Wasm module-script loader refusal (`Chromium rejected the application/wasm module script. Ordinary form submission passed with and without the module request.`), recorded only after ordinary forms passed with and without the module request |
| H11 exact Verify selection plus checkpoint regression test | `framework/`: `VAMP_TEST_WEBKIT=1 VAMP_TEST_WASM=1 VAMP_TEST_SYSTEM=1 xvfb-run -a dbus-run-session -- blood test --engine native --show-output test/browser/interactive_journal_tests.blood test/browser/interactive_metrics_tests.blood test/browser/visit_order_tests.blood` | First attempt reproduced a stderr chunk-split race in the harness (`interactive_rows` `assert !complete` on a trailing trace record; 3 passed, 1 failed, 0 skipped). Fixed `interactive_requests` with a per-server carry buffer that splits exactly at the checkpoint newline and keeps later records for the next action (plus updated call sites in recovery and fallback helpers and a boundary unit test). Rerun: **5 passed (all 4 original H11 cases plus the new unit test), 0 failed, 0 skipped, 0 refused**, test runner exit code 0. `blood check` and `blood lint` clean. |
| Local offline container rollout rehearsal (P06) | `framework/`: `BLOOD_NO_VERDICT_CACHE=1 VAMP_TEST_CONTAINER=1 blood test --engine native --show-output test/container_smoke_tests.blood` | **1 passed, 0 failed, 0 skipped** (`exit=0`) on pinned local Ubuntu base `docker.io/library/ubuntu:26.04@sha256:59ece4bf…` with containers built and run offline (`--pull=false`, `--network none`). Printed stages: built A and B with same schema/stylesheet; A served seeded post and drained on SIGTERM; B served persistent post and fingerprinted assets; B failed readiness on demand; A refused incompatible schema copy; verified independent restore on fresh path. No leftover rehearsal containers |

**Opt-in gate accounting.** Every one of the 28 gates skipped in the initial 751-test default run (plus the added regression unit test, 3/3 on default and native lanes) was subsequently exercised on this host. PostgreSQL (11/11), Wasm and sodium (27/27), WebKit H03 (2/2), WebKit H05–H09 (7/7), H11 with `VAMP_TEST_SYSTEM=1` (all four original acceptance cases passing plus the new unit test), Chromium keyboard/report/system/CI (passing) and offline container rehearsal (1/1) all ran live with zero failures. The only cases not forced into passing assertions are deliberate non-roadmap or host boundaries: `VAMP_TEST_ARM64_SYSROOT` cross-CPU bundles (N02, moved to [IDEAS.md](../IDEAS.md)) and the single Chromium direct Wasm module-script loader rejection (skips only after ordinary form checks pass with and without the module). `tools/roadmap` also passes check, lint and all 9 tests (default and native), `--next` prints `94/94 verified` and `--check` passes. Also note: `vamp test system` inside H11 left one loopback `interactive-journal server` child orphaned on `/tmp/.vamp-interactive.../live.db` after the suite exited 0; we stopped that orphan PID and removed its temp directory, and left pre-session processes from other runs untouched.

### Remaining support boundaries (verified scope, not unfinished tasks)

These limits are explicit product and host boundaries recorded in the completed cards; none is an open roadmap task:

- **Ordinary browsers vs dedicated host.** Chromium blocks direct `application/wasm` module-script startup after fetching the module; its ordinary forms, HTML navigation, SSE refresh and system checks still pass (`wasm_host_tests.blood` counts only that recognized loader rejection as a skip, and only after ordinary form checks pass). Typed Blood DOM/Wasm bindings are verified in the dedicated Linux WebKitGTK host (`tools/webkit`). `vamp doctor --browser --json` keeps `local_browser` at `"unknown"` and enhancements off for ordinary browsers. S10/S11 WebSockets stay experimental, loopback-only and disabled by default, with native clients only.
- **Synthetic agent evaluation only.** T03 and T04 verify scoring, evaluators, replay and showcase export offline with synthetic transcripts and pinned runs. No paid model runs, live-model rankings or measured token savings are claimed.
- **Disabled providers and features.** Live identity providers (A02 uses test identities), session token provider outside test fixtures (A01), non-recording mail transport (B05), remote storage (B06), public mailbox ingress and MIME parsing (B07), HTML rich-text import (B09), PostgreSQL schema snapshots (D04; SQLite verified), default-off field encryption (D07), published-registry `vamp new` fetching before library publication (G04 `--local` verified), and cross-CPU/mobile bundles (`IDEAS.md`).
- **Local pre-alpha boundary.** Blood 0.0.24 carries upstream unaudited-cryptography warnings; containers and Docker rehearsals are local, offline-only rehearsals with fictional data, never public deployments.

## December 27, 2026 · Native targets moved out of the roadmap

N01–N04 were removed from the active roadmap at the maintainer's direction
and documented as an exploratory idea in [IDEAS.md](../IDEAS.md). The earlier
exploratory code (target probes, cross-arch Linux bundles, the desktop Blood
UI reader and experimental mobile surfaces) stays in the tree, but native
clients and per-target server bundles are not roadmap commitments. iOS
testing still requires a macOS host and remains to be completed. The dated
entries below are historical notes from when N01–N04 were active.

## December 27, 2026 · Concurrent agent queries

The [second editor trial](../bench/agents/tasks/interactive-journal/AGENT_TRIAL.md#december-27-follow-up-on-concurrent-reads)
exposed overlapping `vamp context` commands cancelling each other's compiler
work. The CLI now reserves one Blood slot per active query and removes its
private inspector on return. Three readers succeeded on a read-only app,
reported a controller type error without stale results and recovered after
the fix. The recorded trial still includes its original retry.

## December 27, 2026 · Generated interactive Journal

H11 brings the verified checklist to **97 of 98**. The [generation
recipe](../framework/test/fixtures/interactive/README.md) keeps the
publication policy, shared title rule and local editor decisions explicit.
The [browser run](../bench/http/interactive-journal.md) compares three
author and reader journeys, including automatic SSE updates in the
dedicated Linux host. It records zero requests during typing. Ordinary
HTML also passed the Chromium system check.

Two readers recovered a withdrawal committed while their listener was
offline. A blocked module and a missing asset in an old manifest each
left one private draft after one submit. The [ordering test](../framework/test/browser/interactive_order_tests.blood)
captured a generated list, two details and CSS, held the first reply
until the second had committed, then verified content and history.
The [agent exercise](../bench/agents/tasks/interactive-journal/AGENT_TRIAL.md)
recorded 23 actions and five focused passes for Page feedback. Token
counts were unavailable. N04 still needs real mobile packaging and
device checks on each platform.

## December 27, 2026 · A single display rule

N04 now tests the [same display edit](https://github.com/VampiricHQ/cli/blob/main/MOBILE.md#one-display-rule-across-readers)
as the desktop reader. A fresh response exposed the muted row before the
edit. One change to `shared/public.blood` made both generated mobile views
discard the content, and the public HTML and JSON checks passed. The
context reply and source file totaled 1,885 bytes. The Linux host run
does not cover installation or launch on either phone platform.

## December 27, 2026 · Cancelling mobile reads

N04 mobile template 4 gives the worker a per-load cancellation token.
Two [socket tests](https://github.com/VampiricHQ/cli/blob/main/templates/mobile/clients/mobile_http/client_tests.blood.in)
failed with the old blocking read and passed with the new transport. Turning
off cancellation for just the headers or just the body failed the matching
test. The generated reader also passed publication, withdrawal and delayed
delivery against a local server. Packaging and OS lifecycle checks on iOS
and Android are still open.

## December 27, 2026 · Live reader updates

H08 passed a [two-session WebKit test](../framework/test/browser/live_posts_tests.blood)
with a real SQLite database, editor writes and a server restart. The list
retained an unchanged row. The editor kept its text, focus and selection
across a withdrawal. Restarting without editor access originally left five
controls on the previously hidden story. The regression test now verifies
their removal, recovery of an offline publication and an open stream
count of two, one and zero as the readers leave.

## December 27, 2026 · In-place editing

H07 raises the verified count to **94 of 98**. Both [real WebKit runs](../framework/test/browser/frame_form_tests.blood)
made four POSTs and exactly three SQLite updates on fresh databases.
Plain and enhanced forms retained the same escaped draft after a 422.
The enhanced view kept the original header and story URL. Two Enter
presses made one save. A [second test](../framework/test/browser/frame_recovery_tests.blood)
dropped the connection after a write, confirmed manual GET recovery
and checked a delayed rejection and a denial. Removing the denial
cleanup left five protected controls visible and failed the test.

## December 27, 2026 · Local title feedback

H09 raises the verified count to **93 of 98**. A [real WebKit session](../framework/test/browser/behavior_tests.blood)
loaded a single Wasm module for an English input and a French textarea.
Typing issued no requests. Three replacements kept the second editor
mounted and left no callbacks on the first editor's removed fields.
Removing the listener cleanup made this test fail. The [packaged client
test](../framework/test/browser/packaged_client_tests.blood) also passed
with a working, missing and incompatible module.

## December 27, 2026 · Generated editor behaviors

H10 passed the [disposable app checks](../framework/test/generated_behavior_tests.blood).
The Post explanation included the view, field, hint, focused test and
host capabilities. Removing just the field's local argument exposed a
missing manual edit in the preview. Generation now checks the same
binding as `vamp check`. The [Wasm trial](../framework/test/behavior_wasm_tests.blood)
observed zero for a neutral empty title and one after binding Journal's
shared rule. The module had seven exports and no imports. A broken
registered behavior failed the build and preserved the last manifest.
Only TitleFeedback has a callable v1 host entry.

## December 27, 2026 · Journal reader visits

H06 raises the verified count to **92 of 98**. The [WebKitGTK runs](../tools/webkit/README.md#test-reader-visits)
kept the header mounted across visits and restored the exact scroll offset.
Forward rechecked a withdrawn story and displayed the server's 404.
Two HTTP workers served overlapping reads. Only the newer story entered
history. Missing or disabled opt-in used full navigation. Changed CSS,
duplicate main elements, an unexpected button and an unknown route
each caused a fresh document load. Interception requires the dedicated host.

## December 27, 2026 · Packaged editor

H05 raises the verified count to **91 of 98**. The [dedicated Linux
host](../tools/webkit/README.md#test-the-packaged-client) ran Journal's
published client on WebKitGTK 2.54.3. The reader loaded one stylesheet.
The editor loaded one module when declared. Typing caused no requests.
Each run saved exactly once to a fresh database and followed the redirect
with the original text, including when the file was absent or the module
reported ABI version 2. English and French hints came from the view.
Ordinary web browsers continue to use the server-rendered form.

## December 27, 2026 · Dedicated browser host

H03 raises the verified count to **90 of 98**. The [Blood host for
WebKitGTK](../tools/webkit/README.md#observed-browser-operations) passed
the browser checks including real history traversal, one form submission
per page, a live event, a fresh read and cancellation with zero subscribers
left. The combined browser run passed four cases and skipped Chromium's
unsupported direct module startup. Ordinary Chromium forms still worked.
H06's [visit decisions](../framework/client/VISITS.md) passed in isolation.
Browser interception stays off until a packaged client passes real visits.

## December 27, 2026 · Browser and mobile follow-up

- **H03** · The host test now counts the module requests and ordinary
  submissions in each pass. Deliberately blocking a different URL failed
  the test. Chromium still rejected startup. `vamp doctor --browser --json`
  reports the local compiler probe separately from that browser result.
- **H05** · All 22 focused Blood asset and release tests passed after adding
  [optional Wasm delivery](../framework/server/README.md#optional-client-assets).
  The two new cases initially failed. Missing or modified client files now
  leave the stylesheet and subsequent image entries usable.
- **H05** · [Optional packaging](https://github.com/VampiricHQ/cli/blob/main/README.md#package-the-blood-client)
  passed 30 focused CLI tests and a separate end-to-end build. Journal
  and a fresh full-stack app produced identical 11,862-byte modules on
  this Linux host. Wasmtime returned version 1. All seven app boot tests
  passed. An ordinary build retired the module and clean removed it.
  [Journal's three navigation cases](../framework/journal/test/navigation_tests.blood)
  passed with the module available by fingerprint and absent from reader
  and validation-error HTML. Browser startup remains open.
- **N04** · Both generated views handle Back during refresh. Check, lint and
  27 native tests passed including the generated reader. The headless tests
  exercise simulated inputs. Real device walkthroughs remain open.
- **N04** · All 32 cases in the [loopback reader](https://github.com/VampiricHQ/cli/blob/main/MOBILE.md#local-public-reader)
  selection passed, including a generated app with 11 internal tests.
  The host probe read a published post and discarded a delayed reply
  after withdrawal. Network cancellation on a device is still unverified.

These selections overlap. The roadmap stays at **89 of 98** until the
remaining browser and platform acceptance criteria pass.

## December 27, 2026 · Framework verification before the follow-up

On Linux with Blood 0.0.24, `blood test --list` in `framework/` reported
**633 tests**. Across six native selections, **632 passed, one skipped
and none failed**. The selected paths covered all 210 framework test files
once. This includes the [isolated database fixture correction](https://github.com/VampiricHQ/web/pull/273).
The only skip was H03. Chromium rejected direct Wasm startup after fetching
the module. The ordinary form worked with the module request allowed and
blocked. The roadmap stays at **89 of 98**.

| Selection | Passed | Skipped |
| --- | ---: | ---: |
| Framework packages, server probes and seven integration files | 588 | 0 |
| [Browser, CLI and relocated distribution](../tools/native_suite/README.md#recheck-a-browser-failure-in-a-generated-app) | 8 | 1 |
| [Native x64 and QEMU ARM64 release](../framework/test/target_release_tests.blood) | 1 | 0 |
| Three [isolated groups](../tools/native_suite/README.md) of remaining applications and integrations | 12 + 13 + 10 | 0 |

The groups used fresh CLI and Journal builds and private temporary apps.
The tests included live PostgreSQL, a container upgrade and rollback, both
generated system profiles, a desktop reader and host-side mobile views.
Physical ARM64, iOS and Android devices were outside this run. Framework
check and lint passed. All 49 standalone package tests also passed, counted
separately. The two small examples ran locally. The visibility example
returned 404, 200 and 404 through publication and withdrawal.

## December 27, 2026 · Generated app system checks

T05 raises the verified count to **89 of 98**. The [system
suite](../framework/test/browser/README.md#generated-app-system-checks)
ran `vamp test system` and `vamp ci --system` against a generated Post app.
The default routes passed. The first custom plural run exposed a hardcoded
editor URL. [The fix](https://github.com/VampiricHQ/web/pull/266)
checks the generator receipt against the route registration before using
the plural for navigation, SSE and measurement. Both profiles passed with
`--plural articles`. A separate keyboard test caught an early URL read
after a successful 303. Waiting for the document to change passed three
consecutive keyboard runs without repeating any submission.

The combined CLI and browser run passed 49 checks and skipped H03.
Chromium rejected the direct Wasm module. The form worked with the request
allowed and blocked. H05–H11 still depend on H03. N04 still needs mobile
packaging and device checks.

The [browser samples](../BENCHMARKS.md#browser-page-observations) cover
one cold and warm visit per app. The separate [HTTP
verification](https://github.com/VampiricHQ/vampiric.dev/blob/main/benchmarks/http/README.md#verify-saved-results) checked
210 timed samples and 154,145,744 successful responses with zero errors.
The 49 CLI and browser checks above overlap the final framework run.

## December 27, 2026 · Private channels

S11 raises the verified count to **88 of 98**. The [socket
exercise](../framework/journal/test/multiplex_tests.blood) closed all five
sessions, including the revoked owner and the shutdown path. The
[channel generator](https://github.com/VampiricHQ/cli/blob/main/README.md#generate-a-private-channel-for-a-local-native-fixture)
requires authentication, starts with access denied and opens no listener.
The native client discards old replies and fetches current state after
reconnecting. Public sockets and browser bindings remain disabled.

The first combined run found that stream instructions exceeded the
2 KiB agent guide budget. The [guide fix](https://github.com/VampiricHQ/web/pull/268)
kept the skill references. The rerun passed all 76 checks including
the [fresh two-channel app](../framework/test/channel_smoke_tests.blood).

## December 27, 2026 · Shared readers

N03 raises the verified count to **87 of 98**. The [shared display
rule](https://github.com/VampiricHQ/web/pull/265) was checked
with 45 native tests. In the live exercise, a change to one app file,
`shared/public.blood`, made a selected title invalid in all readers.
The app still returned an empty second page and a 404 for withdrawn content.
The 6,089,512-byte Linux development executable reached its three visible
states in 431, 478 and 483 ms on a busy host. These are individual launches.

The [mobile surfaces](https://github.com/VampiricHQ/cli/blob/main/MOBILE.md) passed host-side tests.
Their combined run with CLI and generation checks passed 57 of 57.
Packaging, installation and launch on iOS and Android remain open.
The [browser probe](../framework/probes/wasm/README.md#chromium-host-probe)
again recorded a blocked Wasm startup. Keep the HTML refresh link and
native subscribers until a Blood-only browser binding passes H03.

## December 27, 2026 · Generated applications

W05, A03 and P07 raise the verified count to **86 of 98**.
The [integration checks](https://github.com/VampiricHQ/web/pull/240)
passed in a combined run of 28 native tests. A Note exercised owner-scoped
HTML and JSON writes in one app. A separate host moved its Reports engine,
kept its host resource and rejected a mount over the health route. The
relocated release rejected a development profile and ran with a credential
supplied only at startup. The native editor remains opt-in.

## December 27, 2026 · Application upgrades and private files

B06–B09 and P05 raise the verified count to **83 of 98**.
The [storage exercise](../framework/test/storage_smoke_tests.blood) generated
a Post, private storage, a local mailbox and a rich text field in one app.
Its migrations ran once each. The real worker removed the private file and
retired its metadata. The combined run passed all 12 checks. Public delivery
and pasted HTML remain disabled. The [image exercise](../framework/server/variants_tests.blood)
also ran the bounded Linux processor in a fresh private directory.

The [upgrade exercise](../framework/test/update_smoke_tests.blood) passed
alongside 25 checks for the CLI and template compatibility. A staged release
failure preserved the application's CSS, lockfile, receipt and local edits.
The supported upgrade moves from template 1 to 2 on the same Blood pin.

## December 27, 2026 · HTTP performance

[PR 252](https://github.com/VampiricHQ/web/pull/252) separates
eligible Journal reads from the SQLite writer. All 112 Journal checks,
including PostgreSQL and restart, passed in the release exercise workspace.
The [write contention experiment](../bench/http/README.md#sqlite-read-isolation-on-2026-12-27)
records all six blocked edits per build and both one- and two-worker controls.

N02 raises the verified count to **78 of 98**. The [two-architecture
test](../framework/test/target_release_tests.blood) ran against an x64 host
and an emulated arm64 runtime with the same release sources. Physical
arm64, mobile packages and remote deployment remain unverified.

[PR 234](https://github.com/VampiricHQ/web/pull/234) added a bounded
parallel listener group. [PR 235](https://github.com/VampiricHQ/web/pull/235)
preserved the worker mode and connected the group's inline dispatch to the
HTTP harness. S02–S04 still cover worker isolation, overload and drain.
Use the [server guide](../framework/server/README.md#parallel-listeners-for-short-requests)
for admission limits and the [recorded run](../BENCHMARKS.md) for throughput,
latency and the one p99 result where Express led. This experiment covers
stateless handlers. It leaves generated database applications on the worker path.

The [same-binary comparison](../BENCHMARKS.md#what-improved-inside-vampiric)
isolates offload, one listener and six listeners. [PR 241](https://github.com/VampiricHQ/web/pull/241)
separately moves the buffered request to the database owner, avoiding a
second full body copy. Its regression test checks the sender releases the
allocation on both success and a closed queue.

S10 brings the verified count to **77 of 98**. The
[two-client socket exercise](../framework/journal/test/channel_tests.blood)
passed alongside the protocol and SSE tests. The public server still uses
SSE. The opt-in loopback channel does not enable automatic browser updates.
The CLI also [resumes source pagination](https://github.com/VampiricHQ/web/pull/244)
at the first undisplayed hit after shortening an answer to its byte budget.

## December 26, 2026 · merged baseline

At [the merge of PR 196](https://github.com/VampiricHQ/web/pull/196), **65 of 98** tasks had verified entries. The count includes the eleven interactivity tasks in the denominator. A merged implementation can still have an open acceptance test.

| Area | What landed | Where to check or resume |
| --- | --- | --- |
| Concurrent HTTP | The native worker pool keeps a second lane available, limits admission and drains on shutdown. | [Run the held-worker and multicore probes](../framework/probes/server/README.md). |
| Live updates | S12 brings publish, withdrawal and missed-event recovery to a generated app with two Blood clients. | [Generated stream test](../framework/test/generated_stream_tests.blood). Automatic updates in ordinary browser tabs still depend on H03. |
| Agent workflow | Compact guidance, focused test selection, offline docs and a paired exercise are available. Scoring now counts retries in both groups. | [Replay instructions](../bench/agents/README.md) and [Blood search measurements](https://github.com/VampiricHQ/vampiric.dev/blob/main/benchmarks/search/README.md). The replay is synthetic. No JetBrains session was used. |
| Background jobs | [B01](https://github.com/VampiricHQ/web/pull/194) verifies two typed jobs sharing a queue migration. | [Fresh app checks](../framework/test/jobs_smoke_tests.blood). B02 owns claims, retries and worker shutdown. |
| Authentication | [A02 policy types](https://github.com/VampiricHQ/web/pull/191) are available. | [Policy tests](../framework/web/policy_tests.blood). Verify generation and all entry points before counting A02. |
| Fixtures | [Graph loading](https://github.com/VampiricHQ/web/pull/195) and typed scaffold registration landed. | Finish [D09](05-data.md#d09-load-isolated-test-fixtures) with a generated app and check isolation. |
| CLI distribution | [Compatibility diagnostics](https://github.com/VampiricHQ/web/pull/192) and the [local archive](https://github.com/VampiricHQ/web/pull/193) landed. | Exercise the extracted executable from another directory before closing P04. |

### Review follow-up

The stack through PR 196 includes fixes for generator ownership, schema readiness, worker shutdown, reader pagination, compatibility diagnostics and generated test fixtures. Relevant regressions include [generator apply](https://github.com/VampiricHQ/cli/blob/main/generate/apply_tests.blood), [target prerequisites](https://github.com/VampiricHQ/cli/blob/main/targets_tests.blood), [parallel admission](../framework/probes/server/parallel_tests.blood) and [generated-app checks](../framework/test/cli_smoke_tests.blood). Run the full workspace suite after integration, including the optional providers available on the host.

### Known coverage limits at PR 196 (historical snapshot)

*Historical note from December 26: H03's dedicated WebKitGTK host and P06's full local container sequence have both since been verified. See the [roadmap completion entry](#december-27-2026--roadmap-complete-94-of-94-verified) for current status and active support boundaries.*

- [H03](../framework/probes/wasm/README.md#chromium-host-probe) recorded a browser loader rejection. Ordinary forms and standalone Wasm ran. A downloaded module does not establish event handling. Tasks depending on DOM access stay open.
- [Native targets](../IDEAS.md) moved out of the roadmap and are recorded as an idea with their remaining host and execution gaps (including iOS testing still to be completed). A successful Linux build does not establish another OS, CPU, desktop window or mobile platform.
- [P06](08-delivery.md#p06-rehearse-restart-and-rollback-locally) needs the entire local sequence, including a failed candidate, refusal of an incompatible schema and a fresh restore. Keep the test offline and disposable.

## December 26, 2026 · distribution and local checks

- **P04 verified.** The [archive walkthrough](https://github.com/VampiricHQ/cli/blob/main/dev/tools/package_cli/README.md) exercises a moved installation, an app release, damaged bytes and a mismatched library. The original cold test timed out. [PR 204](https://github.com/VampiricHQ/web/pull/204) increased the bounded native compilation allowance. The full installation test then passed.
- Both [example packages](../examples) ran locally and passed all four tests. The visibility example returned 404, 200 and 404 as the same post changed state. Roadmap, template packing, scoring, report and documentation protocol packages passed 25 more native checks in a clean snapshot. The protocol probe matched the installed documentation, refused execution and handled disconnects.
- [PR 200](https://github.com/VampiricHQ/web/pull/200) closed a gap between preview and apply. A late file creation survives publication, and a registration larger than the snapshot limit is rejected before writing.

## December 27, 2026 · 70 of 98 verified

The count at [the merge of PR 219](https://github.com/VampiricHQ/web/pull/219) includes five additional completed tasks since PR 196. P04 has its own distribution entry above.

| Task | Acceptance evidence |
| --- | --- |
| A02 | A [fresh authentication app](../framework/test/authentication_smoke_tests.blood) exercised two identities, metadata by record and route, and refusal of the development editor. The live identity adapter remains disabled. |
| P08 | [Two generated apps](../framework/test/template_smoke_tests.blood) differed only in the overridden view and its receipt. A changed template blocks replay or removal until reconciled. |
| P06 | The [local container rehearsal](../framework/docs/local-release.md) passed under Docker with networking disabled. A held request drained, a failed candidate rolled back and an incompatible database was refused. A verified backup worked at a fresh path. |
| D09 | The [fixture exercise](../framework/test/cli_smoke_tests.blood) repeated a parent and child load, rejected an alias, rolled back a failing child and rejected a cycle. No persistent application database was used. |

### Work in progress at the 70-of-98 checkpoint (all since verified)

*Historical snapshot from the PR 219 checkpoint. Every item below (B02–B04, B10 CLI cache clear, A03 generated app plus relocated release, and H03's dedicated host) is verified and checked in [ROADMAP.md](../ROADMAP.md#verified-work). Current boundaries are listed in the [completion entry](#december-27-2026--roadmap-complete-94-of-94-verified).*

- B02 through B04 have a [worker, schedule and checkpoint installer](../framework/web/JOBS.md). Keep the combined fresh-app exercise with B05. The recording provider is the only mail transport in scope.
- B10's [cache tests](../framework/journal/test/cache_tests.blood) cover revision changes, withdrawal, temporal expiry and stale fills on disk. The PostgreSQL revision exercise passed on 18.7. Verify the CLI clear operation before completing B10.
- A03 now rejects a chunked request before handing it to a handler at the default as well as reduced byte limit. A [parsed head regression](../framework/server/profiles_tests.blood) reproduces the original gap. Check the generated app and its relocated release together.
- H03, unverified native targets and public deployment retain their earlier limits. Count only passing opt-in tests, and distinguish each host or emulator in the evidence.

## January 2, 2027 · Hemocortex contract fixture Blood 0.0.30 wiring

- Fixed `framework/test/fixtures/hemocortex/contract.blood.in` and `jobs.blood.in` capability wiring that blocked the opt-in Hemocortex contract suites under Blood 0.0.30: `check_journal` now declares `std.sys.Random` and its two tests provide `std.sys.Random.Live` (for `database_action`), and the queue fixture provides the generated `LocalMailSpool` layer required by `work_once`.
- Verified locally in an isolated clean workspace with Blood 0.0.30 using a source-built `vamp` (`0.0.26`) and locally built `demo_db` standalone server: `test/hemocortex_tests.blood` and `test/provider_smoke_tests.blood` together pass **4 of 4 native tests with 0 skips and 0 refusals** (`VAMP_TEST_HEMOCORTEX_SERVER` and `VAMP_TEST_HEMOCORTEX_EMBEDDED=1` set), including the inner 4-case adapter/journal contract suite (`executed=4 passed=4 skipped=0 refused=0`) and generated embedded queue recovery test. `web/database_tests.blood`, `journal/test/query_tests.blood` and `journal/test/transaction_tests.blood` with Hemocortex enabled pass **10 of 10 native tests with 0 skips**. Native `VAMP_TEST_PG` PostgreSQL-cluster tests were not run on this host (locally extracted server binaries cannot load host `libicuuc`/`libxml2`); `ROADMAP.md` completion counts and opt-in default status are unchanged.
