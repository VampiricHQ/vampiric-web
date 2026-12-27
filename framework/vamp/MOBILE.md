# Experimental mobile adapters

A public reader can use the same Blood types, display checks and response
ordering as the desktop client. Keep the reader operational through the
browser while testing the mobile hosts. A compiler accepting a target does
not establish packaging, installation or launch.

## Compared hosts

| Adapter | Compiler | App boundary | Host work remaining |
| --- | --- | --- | --- |
| [Blood UI for iOS](https://github.com/anomalyco/blood/tree/v0.0.24/pkg/ui/ios) | 0.0.24 | `ui.ios.Surface` and a Blood static library | macOS and Xcode, UIKit `BloodViewController`, app ABI and Metal renderer, unsigned simulator bundle |
| [Blood UI for Android](https://github.com/anomalyco/blood/tree/v0.0.24/pkg/ui/android) | 0.0.24 | `ui.android.Surface` and a Blood shared library | NDK API 28+, NativeActivity, C23 host and Vulkan renderer, development APK |
| [Blood Native](https://github.com/erkamyaman/blood-native/tree/3d4161fb8c57440c78d059bcf9ceeff4de3ec2f1) | Defaults to 0.0.23 | Expo and Fabric with Node 22.13+ and a Wasm-capable toolchain | Incompatible with the pinned, Blood-only project workflow. No generated files or external package manager |

The official platform adapters require external SDK and host code. Keep
application and generator code in Blood. Leave a platform experimental when
it requires app-owned Objective-C, Java or other non-Blood glue.

## Prepare the application

After following the [desktop reader guide](NATIVE.md), preview with
`vamp generate mobile Post --dry-run --json` and apply without `--dry-run`.
Refresh the pinned workspace with `blood pkg lock`. Use `vamp context Post`
to find the shared rule and per-platform views. Run the host checks with
`blood test --engine native shared/mobile_tests.blood clients/ios/view_tests.blood clients/android/view_tests.blood clients/mobile_http/client_tests.blood`.

The host-side tests lay out both surfaces with Blood's headless text renderer,
tap the rendered controls and inject Escape. Escape returns a detail to the
public list, including while a refresh is pending. Android NativeActivity sends
Back as Escape and needs the `Screen.requests()` flags immediately after
`Screen.input`. At the list root Android handles Back. iOS leaves the Android
reply bit clear. These checks use simulated events and responses. Real gestures,
device connectivity, packaging and launch still require the walkthroughs below.

Mobile template 2 added Back and template 3 added the local HTTP provider.
Template 4 adds cancellable reads. Older receipts keep their files. Compare
a fresh app before adapting edited controls.

## Local public reader

The shared state and views have no network capability. Give each load a new
`std.tasks.CancelSource.new()`. Pass its token and a snapshot of the active
client to a worker running
`vamp_mobile_http.read_with_cancel(port, client, load, source.token())`.
Provide Net, Poll, Clock and Tasks on the worker. Cancel the source on
navigation, background or sign-out. Close it after the worker exits.
An observed cancellation returns `.None`. A connection already in progress
may still take up to its 1.5 second connection deadline. Check the ticket
on delivery even if the worker finished just before cancellation.

The original `ReaderHttp.Loopback(port)` provider still supports
`ReaderHttp.get(client, load)` for reads that run to completion.
Both paths check the ticket and reconstruct the public list or detail
path before issuing a single GET to literal `127.0.0.1`. The host supplies
the port. A simulator's loopback may differ from the development machine's.
Do not send cookies, editor permission or database paths to this worker.

Both refuse a stale or substituted load without a request. They
ignore redirects and return an empty body for non-200 responses. Network,
encoding or size failures produce status zero. Deliver the reply on the UI
thread with `screen.accept(reply.ticket(), reply.status(), reply.body())`.
Each read has a 2.5 second deadline and a 1 MiB limit, including lists of
up to 50 records. Large records can exhaust this aggregate limit. Retry
requests the same page, so keep development fixtures within that budget.

Before suspension clear the reader, cancel the active worker and discard
any response. Refetch on resume. Never persist content on the client.
From `framework/`, run `blood test --engine native test/mobile_reader_tests.blood`.
The [host probe](../test/fixtures/scaffold/mobile_probe.blood.in) uses an empty
environment and two screens against one generated server. The test process
alone holds the editor token. It publishes a draft, withdraws it while the
reader is in the background and checks that a delayed success cannot restore
the body before or after the fresh 404. The probe delays delivery of a
completed read. The [transport tests](templates/mobile/clients/mobile_http/client_tests.blood.in)
also stall a real loopback socket before headers and after the first body
byte. They require the peer to see EOF within 800 ms of cancellation and the
worker to finish within one second without a reply. Both passed on Linux.
Resuming from OS suspension still requires device testing.

## One display rule across readers

From `framework/`, run
`blood test --show-output --engine native test/mobile_reader_tests.blood`.
The test repeats the [desktop exercise](../test/native_reader_tests.blood)
in a freshly generated project. It changes the `displayable` predicate in
`shared/public.blood` to exclude the title `Muted`. Repeating the desktop
and mobile generators leaves the edit intact. Neither view needs a change.

First the server publishes a normal record and the probe saves the successful
list and detail responses. After withdrawal it submits those bodies to
the iOS list and Android detail with fresh tickets, status 200 and just the
title changed. Before the rule edit the list still showed the row. With the
rule in place both readers clear their rows and offer Retry. Publishing the
muted record on the server also makes the public HTML and JSON endpoints
return 500 without its title or body. That is a display validation failure.
The ordinary withdrawal still returns 404.

On December 27, 2026 with Blood 0.0.24 on Linux x64, the generated
`vamp context Post --json` response took 1,236 bytes including the newline.
The original rule file took 649 bytes. Those two inputs total **1,885 bytes**
for locating and reading the rule. Token usage was unavailable. The one
edit added 20 bytes. Enabling fixture publication and adding the test probe
are separate setup steps.

The complete rehearsal started 20 commands directly, including setup and
verification. Twelve invoked `vamp`, seven invoked Blood and one ran the
probe. This excludes nested commands and HTTP calls. The frozen development
build of the Linux probe containing both mobile views took 26.96 seconds
with two compiler workers on a busy host. It produced no mobile binaries.

## Check the local Android toolchain

Run `vamp doctor --target android-arm64 --json` from an app. The
[Blood 0.0.24 lookup](https://github.com/anomalyco/blood/blob/v0.0.24/compiler/drive_core/toolchain/android_ndk.blood)
accepts `ANDROID_NDK_HOME`, `ANDROID_NDK_ROOT` and `NDK_HOME` for an NDK
root. It also considers versioned `ndk/` installations under `ANDROID_HOME`,
`ANDROID_SDK_ROOT` and the platform defaults. The CLI looks for executable
Clang and ld.lld, sysroot headers and the API 28 arm64 startup object.
An explicit `BLOOD_CC` takes priority. In that case the compiler probe
resolves the selected driver and its sibling tools directly, including
installations outside the SDK roots. In all cases the build still has to
produce the expected library and pass inspection.

Run `blood test --engine native vamp/android_tests.blood` from `framework/`
to test discovery with complete and incomplete directory fixtures on Linux.

## Inspect an unsigned Android package

The [development packager](../../tools/android_package/README.md) accepts
an existing NativeActivity library. On December 27 the Linux test linked
a manifest with Debian AAPT2 2.19 and API 33 resources. It verified the
package ID, API 28 minimum, API 34 target, launcher, arm64 ABI and INTERNET
permission. The library contained inert test metadata. This exercise
does not compile the Android reader or install an app.

## Evidence required before enabling a platform

1. Record the compiler pin, SDK, architecture, toolkit and dependency lock.
   Run `vamp doctor --target ios-sim-arm64` or `vamp doctor --target android-arm64`.
   Inspect the library format, CPU and embedded dependencies separately.
2. Build a local unsigned simulator or development artifact. Check the
   identifier, launcher metadata, ABI entry points, permissions and bundled
   libraries. Record packaging, installation and launch as separate results.
3. On the actual simulator or device, reach a disposable server and load a
   public post from the list. Background the app and withdraw the post with a
   second local client. Resume, verify a fresh request and check that neither
   the list nor the detail recovers the body. Test denial, an offline retry,
   sign-out and local data clearing.
4. Change display validation once in `shared/public.blood`. Repeat browser,
   desktop, iOS and Android checks. Record build times, tool calls, agent input
   and changed source paths per target. Never sign, upload or publish an app
   as part of the local proof.

The local Linux host reports no iOS Simulator and no Android SDK or emulator.
Neither platform has a verified package, installation or launch here.
