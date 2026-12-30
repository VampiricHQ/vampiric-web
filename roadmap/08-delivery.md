# Operations, extensions and upgrades

Use a disposable app built by the local `vamp`. Paths start at the repo root unless marked app-relative. Run Blood checks from `framework/` unless specified and `vamp` commands in the app. Implement all packaging and test code in Blood. Pass argument vectors directly to any required platform tools. All archives, images, rehearsals and example data stay local.

## P01 Trace a request and report readiness

- [x] Verified [trace redaction and bounded metrics](../framework/web/instrumentation_tests.blood) and [native failure and recovery](../framework/test/journal_smoke_tests.blood). Probes stay quiet, liveness stays up and readiness follows the storage check.

**Requires** S08 C05

**Files** `framework/web/{instrumentation,instrumentation_tests,server,http_worker}.blood`, `framework/journal/config/routes.blood`, `framework/test/journal_smoke_tests.blood`

1. Add an [instrumentation](https://guides.rubyonrails.org/active_support_instrumentation.html) service with a recording test layer and a bounded local JSON log sink on stderr. Emit one completion record per handled request with request ID, normalized C05 route, method, status, elapsed time and a stable error code. Keep unmatched paths under one label.
2. Carry trace and parent IDs across worker dispatch. Measure queue wait and database time as child spans. Report a handled failure once with its operation and editable source location. Allowlist fields. Exclude raw URLs, SQL, arguments, environment values, request bodies and credentials.
3. Count completions by route and status class, rejections, occupied worker slots, open streams and dropped logs. Expose a local snapshot through the service. Keep request IDs out of metric labels. A full log queue increments a counter without blocking responses.
4. Add `GET /up` for liveness and `GET /ready` for readiness. Return 200 while ready and 503 during dependency failure. Reuse S02's readiness state plus a bounded cached storage check. Clear readiness before drain. Keep probe bodies constant and quiet.

**Verify** Run `blood test web/instrumentation_tests.blood` and `blood test --engine native test/journal_smoke_tests.blood`. The smoke test builds and launches its own binary in a temporary directory. Correlate one failed read to one trace, check 100 distinct missing IDs share one metric label, inject a full log queue and a sentinel private string, then simulate storage loss and recovery. Expect liveness throughout and readiness 200 → 503 → 200. Check both output streams for the sentinel.

**Stop** No hosted telemetry, automatic uploads or new public diagnostics endpoint. Process crashes still need a supervisor to report exit status.

## P02 Package the compiled application

- [x] [Run a release](https://github.com/VampiricHQ/cli/blob/main/README.md#package-a-native-release). Five unit tests and the [moved-app check](../framework/test/release_smoke_tests.blood) passed without a compiler on the execution path. The previous version kept serving through a missing-asset failure. Container rehearsal remains P06.

**Requires** P01 G09 W02

**Files** `framework/vamp/{commands,release,release_tests}.blood`, `framework/vamp/templates/{app,release}/`, `framework/test/release_smoke_tests.blood`

1. Extend C02 with `vamp build --release`. Resolve the declared entry, validate compiler and dependency pins, run the W02 asset build and stage a fresh artifact under app-relative `tmp/releases/`. Wire P01 health handlers into generated app boot. Skip assets for a declared API-only app. Use the [pinned build flags](https://github.com/anomalyco/blood/blob/v0.0.24/docs/compiler-workflow.md). Blood already defaults to optimization. This flag requests packaging too.
2. Include only the executable, required runtime files, fingerprinted assets and a manifest with app, framework, Blood, target, schema and asset versions. Record file digests. Exclude source checkout paths, local configuration values, databases, editor access and caches. Fail if the manifest references missing assets.
3. Model an image recipe as Blood data for one tested native target. Pin its runtime image, list required runtime libraries and run as an unprivileged user. Use the Blood executable directly as the entry point, accept a writable data directory and pass J04's server or migration arguments explicitly. Leave the listener on loopback.
4. Validate the staged bundle before promoting it into a fresh version directory. Report the relative location and manifest through C01. Never replace the previous good build on failure.

**Verify** Run `blood test vamp/release_tests.blood` and `blood test --engine native test/release_smoke_tests.blood`. Package a G09 fixture using `vamp build --release --json`, move the result outside the checkout and start it without the compiler. Check a reader page, fingerprinted asset and both probes. Remove an asset in a second build and verify the first still runs.

**Stop** Do not migrate on web startup, upload an artifact or deploy. Label untested targets unsupported. P06 tests the container and upgrade procedure.

## P03 Register a plugin with a command and generator

- [x] [Plugin lifecycle](https://github.com/VampiricHQ/cli/blob/main/generate/README.md#register-a-local-plugin) verified in a new ledger app. Preview worked with a broken handler, apply repeated without changes and removal preserved ownership.

**Requires** G09 C07

**Files** `framework/vamp/{commands,plugins,plugins_tests}.blood`, `framework/vamp/generate/plugin.blood`, `framework/vamp/templates/plugin/`, app-relative `config/plugins.blood` and `app/plugins/`

1. Register `vamp generate plugin NAME` with G01–G03. Generate a named Blood module, a focused test and an explicit app registration. Define a versioned descriptor containing slug, compatible framework version, required effects, command signatures, generator recipes and optional mount metadata. Reject duplicates and unsupported versions.
2. Keep a single descriptor as the source of truth. Use a constrained data format readable without booting the app. Generate typed handler bindings from those declarations and check them against the compiled app. Never discover extensions by recursively executing files.
3. Add `vamp plugin SLUG COMMAND` for a named app handler and `vamp generate SLUG/NAME` for a declarative recipe. Split the generator key into exactly two identifiers before lookup. Treat neither as a file path. Feed recipes through the normal planner, receipts and reversal checks. No plugin code runs on preview.
4. Register a fixture plugin `Reports` with a read-only `summary` command and a `report` generator. Include namespaced help, JSON discovery and C07 docs. Reserve core command names. Keep plugin details out of unrelated context queries.

**Verify** Run `blood test vamp/plugins_tests.blood`. In the fixture run `vamp plugin reports summary --json` and `vamp generate reports/report Sales --dry-run --json`. Verify zero preview writes, apply twice, then run `vamp check && vamp test`. Refuse duplicate names, unknown effects and a malformed key before writing.

**Stop** Start with explicitly registered, app-owned source. No remote installer, automatic capability grants, arbitrary hooks or independent plugin runtime.

## P04 Assemble a versioned vamp distribution

- [x] [Local distribution](https://github.com/VampiricHQ/cli/blob/main/dev/tools/package_cli/README.md) verified on Linux x64. Two packer tests and the [relocated CLI test](https://github.com/VampiricHQ/cli/blob/main/dev/framework/test/distribution_smoke_tests.blood) passed. It checked the archive, rejected a corrupted copy, read offline help, created and tested Garden, built a release and diagnosed a mismatched library.

**Requires** P02 P03

**Files** `tools/package_cli/{package,main,main_tests}.blood`, `framework/test/distribution_smoke_tests.blood`, `framework/vamp/{commands,docs}.blood`, `framework/README.md`

1. Establish a single release version shared by the library, `vamp version`, templates and C07 documentation. Define a compatibility table for CLI, library, Blood pin, plugin descriptor, template and receipt versions. Teach `vamp doctor` to identify the mismatched component and give a focused next step.
2. Create a standalone Blood package in `tools/package_cli/` pinned to the framework compiler. Build `vamp.main` as `bin/vamp` in a temporary stage. Include bundled templates, offline documentation, license, manifest and checksums in a versioned archive labeled by tested OS and architecture. Validate the installed binary after moving the extracted directory. Avoid absolute build paths.
3. Write a local distribution test that prepends only the extracted CLI directory to a child process's PATH, retains the pinned Blood toolchain and uses G04's proven local web dependency fixture. Document which operations still require the compiler or a previously fetched dependency.

**Verify** Run `blood check && blood test && blood run` inside `tools/package_cli/` and `blood test --engine native test/distribution_smoke_tests.blood` from `framework/`. From an unrelated directory run `vamp version --json` and `vamp docs scaffold`, then create, check, test and package a scratch app. Reject a corrupt archive and an incompatible fixture with a specific diagnostic.

**Stop** Keep the archive local. Do not modify a user's PATH, claim a published package name or treat a local build as proof of standalone dependency resolution.

## P05 Preview and apply an app upgrade

- [x] [App update](https://github.com/VampiricHQ/cli/blob/main/update.blood) and the [prior-release exercise](../framework/test/update_smoke_tests.blood) passed. Two previews matched apply. A second apply made no changes. Local edits, a missing dependency and a failed release left the source app intact.

**Requires** P04

**Files** `framework/vamp/{commands,update,update_tests}.blood`, `framework/vamp/templates/app/`, `framework/vamp/docs/`, `framework/test/update_smoke_tests.blood`

1. Add `vamp app update` for one documented adjacent version pair, using the installed distribution as the target. Follow the [Rails update workflow](https://guides.rubyonrails.org/upgrading_ruby_on_rails.html#the-update-task). Ship a fixture and an explicit list of framework-owned boot files and registration fragments that changed.
2. Implement `--dry-run --json` with G02. Compare receipt versions and original digests, detect local edits and report proposed dependency, config, template and documentation changes by path. Call out lockfile regeneration separately. Refuse skipped versions, unknown ownership and conflicting edits. Leave application code, existing migrations and modified agent guides untouched.
3. On apply, stage the candidate in an isolated copy. Resolve the supported dependency pin there, regenerate its lockfile, run checks, tests and a release build, then use G03 to apply only the reviewed paths after rechecking originals. Update receipts last. Document separate database preparation steps and how to restore a previous app version.
4. Add `vamp docs upgrade` with the supported pair, required checks, conflict recovery and offline limitations. Preserve the compact generated guide by linking to the topic.

**Verify** Run `blood test vamp/update_tests.blood` and `blood test --engine native test/update_smoke_tests.blood`. Preview twice, compare identical JSON and unchanged files, then apply and repeat for a no-op. Inject an edited boot file, missing dependency and failed build in separate fixtures. All originals must survive.

**Stop** No silent major upgrade, migration execution or source rewrite outside explicit ownership. Never use a blanket overwrite to clear a conflict.

## P06 Rehearse restart and rollback locally

- [x] The [local rehearsal](../framework/docs/local-release.md) passed on Linux x64. A served the seeded reader and drained under SIGTERM. B reused its data and returned 503 on demand. A restarted, rejected a separate incompatible schema and served a verified restore from a fresh path. No public deployment.

**Requires** P02

**Files** `framework/test/{release_smoke_tests,container_smoke_tests}.blood`, `framework/vamp/templates/release/`, `framework/docs/local-release.md`

1. Build two P02 artifacts with different visible version markers and the same schema. Prepare a temporary SQLite file explicitly with the first artifact. Seed a fictional post and verify it through the reader route. Keep this data outside both bundles.
2. From Blood invoke a local image builder with the typed recipe and a preloaded runtime base. Start the image with external networking disabled and the temporary data directory mounted. Run a test-only compiled Blood HTTP probe inside the container's network namespace. Check `/up`, `/ready`, the reader page and a versioned asset.
3. Send a termination signal during a bounded request. Confirm drain and process exit, then restart on the second artifact and verify the persisted post. Inject a failed readiness check, stop the candidate and restart the first artifact. Verify the original page and schema again.
4. Repeat with a deliberately incompatible schema fixture. Refuse startup and stop the rollback attempt. Document how to restore a separately verified offline database copy into another temporary path before retrying.

**Verify** Run `blood test --engine native test/release_smoke_tests.blood` and `blood test --engine native test/container_smoke_tests.blood`. Require explicit per-stage results, bounded waits and cleanup of only harness-owned resources. Report unavailable container support separately from native test results.

**Stop** No live rollout or production-readiness claim. Require independent runtime and cryptography review plus supported drivers, packaging and operational tooling before considering public deployment. Record [Blood's upstream warnings](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md) in the guide.

## P07 Mount an isolated engine

- [x] [Mount contracts](../framework/web/engine_tests.blood) passed. The [fresh Reports host](../framework/test/engine_smoke_tests.blood) moved HTML and API routes from `/reports` to `/weekly`, checked old URLs returned 404, traced both mounts with `vamp context` and rejected `/up`.

**Requires** P03 W03 W04 W01

**Files** `framework/web/{engine,engine_tests}.blood`, `framework/vamp/generate/engine.blood`, `framework/vamp/templates/engine/`, app-relative `config/routes.blood`

1. Extend the P03 descriptor with an explicit mount prefix and route namespace. Add `vamp generate engine NAME` using the same planner. Generate an isolated route table, handler, typed view, W03 API example and focused tests under an app-relative `app/engines/SLUG/` directory.
2. Use W04 to compose the [mounted routes](https://guides.rubyonrails.org/engines.html) into the host router once. Prefix named helpers and API paths consistently. Apply host request limits and policies before invoking the engine. Reject method, path and helper collisions at check time.
3. Expose the mount and editable handler through `vamp routes` and `vamp context`. Keep a second host resource of the same name in the fixture to test isolation.

**Verify** Run `blood test web/engine_tests.blood`. Generate `Reports` in a fresh app, check `vamp context --route 'GET /reports'`, then run `vamp check && vamp test`. Move the mount in one registration. Expect links, client and discovery to follow it and the original URL to return 404.

**Stop** If W03 cannot compose its service with HTML, report the blocked mount and keep the fixture isolated. Defer shared database migrations and independent deployment. An engine runs inside the host application.

## P08 Override one generator template

- [x] The [heading recipe](https://github.com/VampiricHQ/cli/blob/main/generate/README.md#override-the-reader-list-heading) passed a [two-app comparison](../framework/test/template_smoke_tests.blood). Only the view and receipt differed. Both apps checked and passed tests. Edited input stopped a repeat. Thirteen focused checks also passed for template ownership and staged removal.

**Requires** P04

**Files** `framework/vamp/generate/{templates,templates_tests}.blood`, `framework/vamp/docs/`, app-relative `lib/templates/vamp/`

1. Give each G05 template a stable key and declared input schema. Resolve an exact app override first, then the bundled version. Start with the view template. Reject unknown placeholders, unsupported versions, path escapes and symlinks before planning.
2. Record the selected template key, origin, version and digest in preview output and receipts. Keep overrides declarative. Preserve application edits on rerun and flag a changed template for review. Include an offline `vamp docs templates` recipe.
3. Generate the same resource in two scratch apps, one with an override. Compare plans and outputs. Only the selected view and its receipt metadata should differ.

**Verify** Run `blood test vamp/generate/templates_tests.blood`. Compare `vamp generate scaffold Post title:str --dry-run --json` with the applied files. Check both apps compile and pass tests. Change the override, rerun and assert the original view remains untouched.

**Stop** Never interpret template contents as executable hooks or silently rewrite older generated files.
