# One Vampiric app on the web, desktop and mobile

**Proposal.** Keep one project, one server-side access policy and one set of public data types. Build an artifact for each target. A web deployment already reaches many devices through a browser. An installed client adds native views and platform packaging. Users should be able to add that client without copying controllers or database credentials onto a phone.

Two projects have similar names. [Blood 0.0.24](https://github.com/anomalyco/blood/blob/v0.0.24/docs/targets.md) can emit executables, WebAssembly modules and native libraries. Each target has its own output formats and build tools. [Blood Native](https://github.com/erkamyaman/blood-native#readme) is an independent Expo and Fabric integration for iOS and Android. Its documented setup uses Node and Blood 0.0.23. Keep it as a comparison point. Try the pinned [Blood UI](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/README.md) first. A target needing app-owned glue in another language remains blocked.

| Delivery path | First artifact to try | Proof still required |
| --- | --- | --- |
| Server | Native Linux x64 and emulated Linux arm64 with P02 assets | Repeat on physical arm64 hardware and verify macOS independently |
| Browser | Tailwind and daisyUI HTML served by the app, optional Blood Wasm | Full reads and submissions with enhancements off. Check DOM support independently of compilation |
| Desktop | Local native reader through Blood UI | Real window, text, keyboard navigation, HTTP updates and cancellation on each supported desktop |
| iOS | `ios-sim-arm64` then `ios-arm64` static library | macOS and Xcode SDK, compatible Blood host, app bundle and a launch test for each destination |
| Android | `android-arm64` shared library | NDK, platform host, packaged application and device test |
| Windows | Experimental x64 executable | Native linking, paths, signals and request tests on Windows |

**Local evidence.** The first [visibility example](../examples/visibility/)
printed 404, 200, 404 on Linux x64. The original linker rejected
`aarch64linux`. A dedicated cross toolchain and GNU sysroot later enabled
the [two-bundle rehearsal](../framework/README.md#build-the-same-linux-server-for-two-cpus).
Both builds used Blood 0.0.24, Clang 23, generic CPU tuning and glibc 2.44.
The x64 server ran directly. QEMU user mode 11.1.3 ran the arm64 executable
on the same Linux host. Each relocated bundle used a separate database
and an empty tool search path. Physical arm64 hardware remains unverified.

## N01 Describe which targets this application can build

- [x] Verified [target probes](../framework/test/target_smoke_tests.blood) on Linux x64. The arm64 rehearsal uses a separate cross linker and sysroot. iOS needs a compatible host and Android needs an SDK. A Wasm build alone carries no launch claim.

**Requires** C02

**Files** `framework/vamp/{targets,targets_tests,commands,output}.blood`, `framework/test/target_smoke_tests.blood`, `framework/vamp/README.md`

1. Write a table test with a Linux host, an Apple simulator request and an Android request lacking the NDK. Require a separate state for unsupported output type, missing tool, built artifact and successful execution. An unknown target exits 2.
2. Represent each target by role, OS, CPU, ABI, Blood target spelling, output kind, minimum SDK, host constraints and required capabilities. Restrict each role to a fixed list. Use Blood's [target table](https://github.com/anomalyco/blood/blob/v0.0.24/docs/targets.md) and test the pinned compiler before adding a row.
3. Add `vamp targets --json` and `vamp doctor --target linux-arm64` through C01. Use C02's argv runner to inspect available tools. Limit the default result to target, role, state, reason and one corrective command. Never print environment values or install SDKs implicitly.
4. In a temporary package build the same small Blood entry for host and requested target in separate slots. Inspect the artifact format and architecture independently. Run only a compatible executable. Capture missing linker and SDK diagnostics separately from source errors. Delete scratch files.

**Verify** Run `blood test vamp/targets_tests.blood` and `blood test --engine native test/target_smoke_tests.blood`. Assert the host returns expected output, an intentionally missing linker has a useful diagnostic and a cross-build by itself never receives a runtime pass.

**Stop** A target name in the compiler is insufficient proof of app support. Keep unsupported roles out of release suggestions.

## N02 Build several server bundles from one checkout

- [x] [The native and emulated Linux rehearsal](../framework/test/target_release_tests.blood) passed with a matching source digest and lockfile, shared read-only assets, equal reader responses, readiness loss, drain and restart. A failed rebuild preserved the previous package. Physical arm64 deployment is still unverified.

**Requires** N01 P02

**Files** `framework/vamp/{release,release_tests,targets}.blood`, `framework/test/target_release_tests.blood`, `framework/README.md`

1. Write a failing bundle isolation test for two targets. Each gets its own stage, Blood build slot, manifest and output under `tmp/releases/VERSION/TARGET/`. Reject a mismatched executable header, ABI, dependency pin or reused manifest.
2. Extend `vamp build --release --target linux-x64` using P02. Keep one lockfile and source revision. Record target-specific runtime libraries, asset digests and CPU requirements. Share immutable assets when their digests agree.
3. Build the same app for a second available target. Run each on its matching host in a clean directory without source or the compiler. Prepare a private database explicitly. Check both reader routes, health, CSS, graceful drain and restart. Verify an unreachable database fails readiness.
4. Store build status and runtime evidence separately. Report the failing target without deleting working bundles. Test that an unsuccessful replacement leaves the earlier bundle usable.

**Verify** Run `blood test --engine native test/target_release_tests.blood`. Compare source revision, response fixtures and data survival across two hosts. Document the exact runtime versions and unmet requirements.

**Stop** Keep bundles local. No remote install, signing, publishing or live deployment. Report partial coverage per target.

## N03 Share a typed reader between HTML and a native window

- [x] [The desktop reader](../framework/vamp/NATIVE.md) launched on Wayland and cleared the selected post after withdrawal. The [live test](../framework/test/native_reader_tests.blood) also edited one capability-free display rule, verified both HTTP formats, blocked a client import of the server model and exercised keyboard focus, scroll and window shutdown.

**Requires** N01 W03

**Files** `framework/vamp/generate/client.blood`, `framework/vamp/templates/client/`, `framework/test/native_reader_tests.blood`, generated `shared/` and `clients/desktop/`

1. Start with a failing test that decodes a reader response into the W03 public type. Move transport types and pure display validation into a capability-free Blood package. Keep queries, authorization, credentials and database access on the server. Reject a client importing an app model.
2. Add `vamp generate client desktop --dry-run --json` through G03. Propose a separate workspace member with typed client, state, view, test and an agent guide. Name the server API, one editable view and one focused test in the receipt summary.
3. Test loading, content, missing, withdrawn and retry states against the same fixtures as the HTML page. Cancel superseded loads. Simulate a late response after withdrawal and assert private text cannot reappear.
4. Render the public state through a Blood UI window. Map semantic theme roles to native primitives and keep CSS in the web app. Exercise keyboard focus, scrolling, an empty list, a detail view and cancellation on close.
5. Connect the desktop app to a real local server and exercise one publication and withdrawal from a second client. Use the server to refetch current content after any invalidation. Confirm fresh loads cannot recover withdrawn records.

**Verify** Run `blood test --engine native test/native_reader_tests.blood`, launch the window and compare list and detail outcomes with the browser. Track binary size, startup time and app-owned files changed for a new display field.

**Stop** Require a real window before calling desktop usable. Do not ship the local editor or secrets in a client.

## N04 Prove one mobile reader on both platforms

**In progress** · [The adapter comparison](../framework/vamp/MOBILE.md) records the platform dependencies and the Blood Native pin mismatch. The [host exercise](../framework/test/mobile_reader_tests.blood) generated the iOS and Android views, ran the shared lifecycle tests and kept the combined context below 2 KiB. Both platforms still need their own packaged development build and device walkthrough. This Linux run supplied neither.

The [Android packaging tests](../tools/android_package/README.md) linked
and inspected an unsigned NativeActivity fixture on Linux with AAPT2.
They verified the launcher, single permission, ABI and library metadata.
The ELF fixture contains no reader code. Step 3 remains open for both
platforms pending a native host build.

On December 27 the headless tests reproduced an unhandled Back event on both generated surfaces. The [surface tests](../framework/vamp/templates/mobile/clients/surface/view_tests.blood.in) now tap measured button bounds, return from a pending detail refresh, discard late results and check the Android event reply. They also clear the layout during suspension and sign-out. These runs used simulated events and responses.

The [Android probe](../framework/vamp/MOBILE.md#check-the-local-android-toolchain) now checks the pinned compiler's NDK locations. Two Linux tests reproduced a false positive for an empty SDK and a missed alternate NDK path. Both pass with the new checks. A real Android build and a device walkthrough remain open.

The [loopback transport](../framework/vamp/MOBILE.md#local-public-reader) now reads the generated server's public API. In the host exercise the draft was hidden, both surfaces saw the published post and a delayed reply could not restore it after withdrawal. The transport and editor ran in separate processes. Mobile template 4 also passed Linux cancellation tests during header and body reads. Device connectivity and cancellation during OS suspension remain open.

The [shared display exercise](../framework/vamp/MOBILE.md#one-display-rule-across-readers) repeated the N03 rule edit and both client generators. The server withheld the invalid record. The iOS list and Android detail also rejected independent 200 responses on Linux. The guide records the edit, discovery bytes, command count and host build time. Repeat on the actual mobile hosts before checking off step 5.

**Requires** N03 A02

**Files** `framework/vamp/{targets,mobile,mobile_tests}.blood`, `framework/vamp/templates/client/`, `framework/test/mobile_reader_tests.blood`, generated `clients/{ios,android}/`

1. Pin an adapter feasibility fixture. Check compiler version, declared dependencies, host requirements and generated files. Compare the official hosts with [Blood Native](https://github.com/erkamyaman/blood-native). Record any required non-Blood project code, package manager or external runtime. Skip incompatible adapters with a specific reason.
2. Add platform entries referencing the N03 state package. Bind only lifecycle, input, native layout and transport providers. Share public DTOs and cancellation logic. Keep a single project-level `vamp context` answer that identifies the shared rule and each platform view.
3. Produce an unsigned simulator or development artifact on a suitable host. Verify the library architecture, bundle metadata and runtime dependencies. Treat compilation, packaging, installation and startup as separate checks. Use test accounts and a local endpoint reachable by the simulator.
4. Run the same scripted walkthrough on iOS and Android. Open a list, navigate to a post, background the client, withdraw the post and resume. Refetch before revealing content. Exercise denial, offline retry, sign-out and local data clearing.
5. Make one shared display change. Repeat the browser, desktop and mobile checks and record which source files had to change, build time, tool calls and agent input. Publish the supported matrix in the project documentation only after reproducing the tests.

**Verify** Run `blood test vamp/mobile_tests.blood` and `blood test --engine native test/mobile_reader_tests.blood`. Require a device or simulator run per claimed platform. Record missing hosts and untested hardware explicitly.

**Stop** No app-store upload or use of signing credentials. If the host requires application glue outside Blood, keep that target experimental and retain the browser workflow.
