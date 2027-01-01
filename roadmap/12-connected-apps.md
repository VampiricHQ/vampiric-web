# Connected apps in one Blood repository

**Long-term experiments.** Open the journal on a laptop and a phone. Publish a story once and watch both readers update. Take one device offline, change the story on the other, then reconnect. The client must explain any conflicting edits and converge to the authorized server view. Each card below needs its own evidence. No mobile release or offline support is promised.

The model comes from [Meteor publications and subscriptions](https://guide.meteor.com/data-loading.html) and its [one-codebase mobile workflow](https://guide.meteor.com/cordova). Vampiric keeps the public types, browser logic, server and generated clients in Blood. Full-stack apps target WebAssembly by default with ordinary HTML and forms as a fallback. Other clients can use API mode. React and Vue templates, runtimes and adapters are outside this design.

## R01 Publish a named, authorized collection

- [x] The [single-collection probe](../framework/probes/connected/README.md) passed snapshot, replay, two-tenant isolation, expiry, revocation and cleanup checks on loopback. It uses fixture accounts and a single process.

**Requires** S12 A02 D01

**Files** Extend the [server channels](04-server.md#s10-prototype-authorized-websocket-channels), the public types in a generated app's `shared/` and the app's model scope. Keep the first proof in `framework/probes/` with independent tests in `framework/test/`.

1. Define one named publication with typed filter arguments, stable record IDs, a public field projection and a bounded result window. Derive the tenant and permissions on the server. Reuse the same scope for the first snapshot and later reads.
2. Capture a committed cursor alongside the snapshot. Replay ordered additions, changes and removals after that cursor. Test a commit during snapshot creation, a rollback, an expired cursor and a row leaving the filter. A missing interval requires a fresh authorized snapshot.
3. Recheck access on refresh and revocation. Cap fan-out, backlog and subscription lifetime. Release the reader on cancellation, disconnect or timeout. Keep the existing public invalidation stream free of record contents.

**Verify** Compare two independent subscriptions against fresh reads after publish, edit, withdrawal and membership loss. Include a second tenant with matching IDs. Assert no draft fields cross the boundary, no event is lost at setup and no disconnected reader remains registered.

**Stop** Keep the experiment to one collection. Never accept a query or field list from a client. Preserve the existing HTML invalidation path while the protocol is experimental.

## R02 Reconcile subscriptions in a Blood WebAssembly client

- [x] [Two Chromium profiles](../framework/test/browser/connected_tests.blood) exercised the [in-memory reader](../framework/probes/connected/README.md#ordinary-chromium-with-blood-wasm). The ordinary browser polls over same-origin HTTP. The dedicated stream test covers SSE separately.

**Requires** R01 H11 W03

**Files** Generated `clients/browser/`, `shared/`, the [Blood browser lifecycle](11-interactivity.md#h09-attach-typed-blood-behaviors-to-existing-markup) and `tools/webkit/`.

1. Implement subscribe, ready, retry and stop states in Blood. Buffer updates until the snapshot is ready. Track overlapping subscriptions by source so unsubscribing one does not remove a still-authorized item from another.
2. Reconcile stable IDs and revisions, ignore duplicates and request a fresh snapshot on gaps. Clear state on sign-out or tenant change. Cancel obsolete requests and discard late responses from the previous session.
3. Exercise the default full-stack Wasm client beside a plain HTML reader and an API-only consumer. Keep authorization and mutation checks on the server. Use the same typed payloads without shipping app code to API clients.

**Verify** Drive two browser contexts through disconnect, duplicate delivery, a missed removal, navigation, logout and resubscription. Compare the resulting list to a fresh read. Block Wasm and confirm ordinary links and forms still work. Record subscription counts and time to a consistent view.

**Stop** Prove the in-memory client before adding persistent storage. Keep HTML, accessibility and API mode independently usable.

## R03 Test SQLite as an offline replica

- [x] [Two native replicas](../framework/probes/replica/README.md) passed replay, conflict, quota, revocation and recovery checks. Chromium verified clearing across tabs. A [dedicated WebKit worker](../tools/webkit/README.md#test-sqlite-in-a-dedicated-worker) exported a public SQLite image that survived a reload in the Cache API. No persistent SQLite VFS was available. Ordinary browser readers retain the in-memory fallback.

**Requires** R02 D04

**Files** A new isolated Blood probe under `framework/probes/`, its public schema and replay fixtures, and browser storage tests in `tools/webkit/`.

1. Compare an application change log with [SQLite sessions and changesets](https://www.sqlite.org/sessionintro.html) on a small public projection. Require stable, non-null primary keys, explicit schema versions and deletion markers. Measure which representation can restrict fields and rows before transmission.
2. Probe [SQLite Wasm persistence](https://sqlite.org/wasm/doc/trunk/persistence.md) in a dedicated worker. Check the selected VFS, isolation headers, quota, eviction and competing tabs. If the Blood host cannot provide these capabilities, keep the in-memory reader usable and record the missing support.
3. Commit each local batch and cursor together. Queue one offline edit with an operation ID and base revision. Reauthorize and validate each proposed mutation on the server. Return a conflict on a stale revision and offer a user-visible choice before retrying.
4. Partition replicas by account and tenant. Clear local records and pending work on sign-out. Revalidate before resuming after reconnect. Measure first load, storage, transferred bytes and catch-up time against a full snapshot.

**Verify** Run two clients through concurrent edits, duplicate retries, interrupted transactions, an offline deletion, revocation, quota failure and a schema change. After reconnect, compare both public projections and cursors to the server. Verify one accepted write per operation ID and that a new account sees no previous data.

**Stop** Keep persistent sync opt-in. Start with public data because a disconnected client cannot learn about a revocation immediately. Never distribute the application database or apply client changesets directly to it. Local query speed alone cannot establish synchronization correctness.

## R04 Deliver the same reader on iOS and Android

- [ ] The [iOS and Android targets](../framework/probes/connected/MOBILE.md) share a reader and [Blood polling driver](../framework/probes/connected/clients/ABI.md#drive-a-reader-from-a-blood-host). The [installed Android trial](../framework/probes/connected/MOBILE.md#installed-checks) passed launch, updates, Back, withdrawal, Home and return, retry, clearing and the display edit. Two [lifecycle builds](../tools/story_android/README.md#lifecycle-build) produced identical unsigned APKs. Android 14 delivered pause, window removal and reattachment independently of focus. The [iOS scene](../tools/story_android/scene.blood.in) passed both startup orders against the fixture on Linux. [Build, install and repeat the trial](../tools/story_ios/README.md) on iOS Simulator with Xcode.

**Requires** R02

**Files** The existing [mobile adapters](https://github.com/VampiricHQ/cli/blob/main/MOBILE.md), generated `shared/` and `clients/`, [Android packaging](../tools/android_package/) and platform smoke tests. See the [host limitations](../IDEAS.md#native-desktop-and-mobile-clients-and-cross-target-server-bundles).

1. From one app checkout, use one shared Blood record, display rule and subscription contract for web, iOS and Android. Keep platform rendering and lifecycle code in separate client targets. Keep database credentials and access decisions on the server.
2. Build and launch an iOS Simulator bundle on macOS with Xcode. Build and install an Android development APK on an emulator or device with the target SDK and NDK. Record toolchain versions, required host adapters and reproducible steps for each platform.
3. Change one shared display rule and rebuild all targets. Exercise subscribe, background, foreground, network loss, retry and sign-out against the same test service. Include persistent replicas only after R03 passes on the chosen storage backend.

**Verify** Record each platform's installed launch, live update, withdrawal, reconnect and local clearing separately. Compare the visible result to a browser and an authorized API read. Run a second build from a clean checkout and compare the required inputs.

**Stop** A headless test, compiler target or packaged library cannot establish an installed app works. Keep any target requiring app-owned non-Blood glue or an unavailable host experimental. Store submission and signing are separate decisions.
