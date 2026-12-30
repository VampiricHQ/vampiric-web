# Ideas outside the roadmap

These notes collect exploratory ideas and host requirements. The
[connected apps roadmap](roadmap/12-connected-apps.md) now tracks a shared
mobile reader experiment. Desktop clients and cross-target server bundles
remain outside the numbered chapters. There is no release schedule.

## Native desktop and mobile clients (and cross-target server bundles)

One project, one server-side access policy and one set of public data types.
A web deployment already reaches phones and desktops through a browser. An
installed native client would add native views and platform packaging without
copying controllers or database credentials onto a device. Separately, the
server itself could ship per-target bundles from one checkout.

Blood 0.0.24 can emit native executables, WebAssembly modules and static or
shared libraries, each with its own output format and build tools. Two native
client hosts were compared:

- Official [Blood UI](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/README.md)
  adapters: `ui.ios` on UIKit/Metal and `ui.android` on `NativeActivity`/Vulkan.
- [Blood Native](https://github.com/erkamyaman/blood-native#readme), an
  independent Expo/Fabric integration that defaults to Blood 0.0.23 and needs
  Node and a package manager, so it conflicts with a Blood-only, pinned
  workflow.

### Exploratory work already in the tree

Earlier exploration landed reusable pieces that remain in the repository,
even though native client delivery is no longer a roadmap commitment:

- **Target probes (`vamp doctor --target`, `vamp targets`)** — target metadata,
  per-target toolchain checks and isolated probe builds. The Linux x64 target
  was exercised end to end; `android-arm64` discovery recognizes NDK roots,
  `BLOOD_CC` and versioned SDK `ndk/` folders.
- **Cross-CPU server bundles** — one locked app built as separate Linux x64
  and arm64 release bundles (arm64 under a cross linker, GNU sysroot and QEMU
  user mode 11.1.3), each relocated and run against its own database.
  Physical arm64 hardware and macOS server hosts were not tested.
- **Desktop Blood UI reader** — `vamp generate client desktop MODEL` shares a
  public reader and display rule with HTML and JSON. A real window under Xvfb
  and Vulkan followed publication and withdrawal.
- **Experimental mobile surfaces** — `vamp generate mobile MODEL` generates
  headless-testable iOS and Android Blood views, cancellable loopback HTTP
  reads and shared display validation ([CLI mobile guide](https://github.com/VampiricHQ/cli/blob/main/MOBILE.md)), plus an
  unsigned NativeActivity APK packager for ELF inspection
  (`tools/android_package/`). Its Linux runs used simulated input and loopback
  transport, not installed mobile apps.

### Why this stays an idea for now

- **iOS requires a macOS host.** Building, signing-free simulator bundling and
  launch tests for `ui.ios` need macOS, Xcode SDKs and an iOS Simulator. That
  hardware is not available here, so **iOS testing remains to be completed**.
- **Android needs a real emulator or device walkthrough.** A complete
  `NativeActivity` APK links Blood's upstream C23/Vulkan host sources
  alongside `ui.android` and the app library. Packaging ELF metadata alone
  does not prove lifecycle, input, Vulkan text rendering, background/resume,
  offline retry, sign-out or local data clearing on Android. Emulator runs on
  Linux also depend on an image whose CPU ABI list can execute `arm64-v8a`.
- **Cross-language host boundaries.** Official hosts require C23 host sources
  (bundled with Blood's `ui.android` package) and platform SDKs. Any design
  requiring app-authored Objective-C, Java or Kotlin glue conflicts with the
  repository's Blood-only convention and should keep that target experimental.
- **Desktop and server breadth.** Windows native linking/signals, physical
  arm64 servers, and macOS desktop windows remain untested.

### Proof required if this is ever promoted back into a roadmap

1. Build an unsigned simulator or local development package on a host that
   supports the target SDK. Inspect library architecture, entry points,
   permissions and bundle metadata separately from compilation.
2. Install and launch it on a real device or simulator and run one scripted
   walkthrough: list → detail → background → withdraw on the server → resume →
   refetch without stale content. Cover denial, offline retry, sign-out and
   local data clearing.
3. Change one shared display rule and confirm HTML, JSON, desktop and mobile
   all honor it. Publish a support matrix only for platforms where steps 1–2
   actually passed on that host.
4. Never upload to an app store or use release signing credentials as part of
   an experiment.
