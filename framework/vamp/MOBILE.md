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
`blood test --engine native shared/mobile_tests.blood clients/ios/view_tests.blood clients/android/view_tests.blood`.

The host-side tests lay out both surfaces with Blood's headless text renderer,
tap the rendered controls and inject Escape. Escape returns a detail to the
public list, including while a refresh is pending. Android NativeActivity sends
Back as Escape and needs the `Screen.requests()` flags immediately after
`Screen.input`. At the list root Android handles Back. iOS leaves the Android
reply bit clear. These checks use simulated events and responses. Real gestures,
transport, packaging and launch still require the platform walkthroughs below.

Mobile template 2 includes the Back binding and immediate reply. A project
with a template 1 receipt keeps its existing files. Compare the generated
views in a fresh app before adapting hand-edited controls.

The public transport contract exposes a ticket and a relative path. The host
owns server selection and cancellation. Never persist a response, hand the
client editor permission or let it read the server database. Before suspending
the host, clear the reader and cancel its active request. Refetch on resume.
The reader rejects replies for a previous generation or a closed session.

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
