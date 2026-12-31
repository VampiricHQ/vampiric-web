# One story feed across four readers

The [iOS](clients/ios/view.blood) and [Android](clients/android/view.blood)
packages use Blood UI surfaces. The executable entry points exercise them
on the build host with `ui.OutlineText`. These are Linux executables.
Neither platform has a verified package, installation or launch.

## Build and run

From `framework/`, use Blood 0.0.24 with the pinned dependencies available.
The Linux run used system Clang 23.1.5. A user-local compiler put its
headers outside Blood's permitted system paths for the UI package.

```sh
export PATH="$HOME/.blood/toolchains/v0.0.24:/usr/bin:$PATH"
export BLOOD_CC=/usr/bin/clang
export BLOOD_JOBS=2
blood check --frozen probes/connected/
blood lint --frozen probes/connected/
BLOOD_NO_VERDICT_CACHE=1 blood test --frozen --engine native \
  probes/connected/mobile_tests.blood probes/connected/browser/reader_tests.blood \
  probes/connected/clients/ios/view_tests.blood probes/connected/clients/android/view_tests.blood
out=$(mktemp -d)
blood build --dev --frozen story_ios.main -o "$out/ios"
blood build --dev --frozen story_android.main -o "$out/android"
"$out/ios" && "$out/android"
```

Zero means that every checkpoint ran. A nonzero exit identifies the
checkpoint in the [iOS](clients/ios/main.blood) or
[Android](clients/android/main.blood) entry point.

## Compare the clients

The [integration tests](mobile_tests.blood) start the [story routes](main.blood)
with an in-memory SQLite database. The fixture supplies session cookies
through `http.call_exchange`.
Only the service resolves accounts, membership and write permissions.
The mobile readers receive a status and a response body. They have no
database or session access.

| Consumer | What runs in the test |
| --- | --- |
| `ui.ios.Surface` | Activation subscribes once. Leaving the active state retires a pending read and clears the layout. A tap inside the rendered Retry button requests a fresh snapshot. |
| `ui.android.Surface` | Both a resumed activity and a surface are required, in either order. Pause or surface loss cancels a read. A tap opens a detail. Escape sets the host's Back reply only in detail. Withdrawal closes it. |
| [Browser](mobile/web_tests.blood) | The same `StoryView` methods used by the Wasm exports emit a POST and text updates. The test checks their actual DOM command data and the HTML fallback at `/reader`. |
| API | A fresh authorized `GET /read/stories/field` provides the reference rows and cursor at each comparison. |

The [shared display rule](shared/projection.blood) accepts bounded,
nonblank, single-line titles. It preserves the wire value and trims outer
spaces for display. A title of `  Côte  ` must appear as `Côte` in every
view. Invalid rows fail the server read and put a client receiving an
invalid snapshot into retry.

The browser and [mobile feed](shared/mobile.blood) use one
[reader](shared/reader.blood) for snapshots, deltas and retry. A mobile
host can issue one read at a time. Cancellation returns the ticket the
host should abort. A delayed reply must match both the source and request
number, including when a retry keeps the same source. The test withholds
an edit across suspension, withdraws the story, then checks a fresh
snapshot on resume. A simulated disconnect, retry, later publication and
withdrawal must converge with the API. Signing out clears the subscriptions
and denies the next server read.

## Repeatability on Linux x86-64

The frozen check passed, lint reported zero findings and all six tests
passed. Both executables returned zero. A second build used a fresh copy
of the workspace sources, `workspace.blood` and `package.lock`, without
the first workspace's local build directory. The machine's dependency
and compiler caches were available. Both outputs matched byte for byte.

| Blood entry | Executable bytes | SHA-256 in both runs |
| --- | ---: | --- |
| `story_ios.main` | 3,147,544 | `bd3cdbfaa6492326d7cf29f90ff24ab3c65da1b46c6b1d0758f2e5fe9016c64c` |
| `story_android.main` | 3,171,416 | `04098262a41689bdbb183fc040113ef2279e3c9aef93091037e1f863fbc88f9b` |

`blood pkg why ui --frozen` traces the UI dependencies to the two
client packages and the service's test dependencies. The shared package
has no capabilities or dependencies. The browser module built with
`--target wasm32-unknown-unknown --emit cdylib --opt z --lto full`
was 91,631 bytes with no imports. It matched a build from only
`probes/connected/browser`, `probes/connected/shared` and
`probes/wasm/dom` in a workspace with zero external dependencies.

### Change one rule

In a disposable source copy, prepend `row.title.trim() != "Coast" &&`
to the expression in [displayable](shared/projection.blood) and rebuild
both clients. Each executable now exits at checkpoint 3 because its
fixture title is `  Coast  `. The rebuilt Wasm also changed and validated.
An extra in-memory check in that copy set the same title in the fixture
database. The HTML, JSON and sync endpoints returned 500. Replaying the
old successful body directly to the browser and both surfaces put all
three into retry with no title visible. The original rule remains in
this checkout.

The [Chromium and loopback checks](README.md#ordinary-chromium-with-blood-wasm)
also passed with the original rule. The mobile checks simulate OS
events and deliver responses in memory. They do not verify an OS event
loop, native socket cancellation, hardware rendering or persistent storage.

## Installed checks still required

Use the [CLI host guide](https://github.com/VampiricHQ/cli/blob/main/MOBILE.md)
with the same Blood toolchain. The two `main` functions above are test
drivers. An installed host must own a window, forward lifecycle events to
`Screen`, deliver real responses for its poll tickets and cancel outstanding
requests on suspension. Keep credentials and authorization on the service.
The local Linux host reported no simulator, emulator or Android SDK.

| Target | Inputs to record | First check on the target |
| --- | --- | --- |
| iOS Simulator | `vamp doctor --target ios-sim-arm64`, macOS and Xcode versions, SDK, UIKit host and Metal renderer | Launch a local simulator bundle, background the scene during a read and confirm activation issues one fresh request. |
| Android | `vamp doctor --target android-arm64`, SDK, NDK, ABI, NativeActivity host and Vulkan renderer | Install a development APK, recreate the surface during a read and verify Back dismisses detail before leaving the list. |

For each target separately, publish a story in the disposable test service,
withdraw it while the client is suspended and compare the resumed list
with the browser and authorized API. Disconnect, retry, then sign out and
switch accounts. Check that no old title, pending response or subscription
survives. Repeat from a clean checkout with the display-rule change above.
Record the actual build inputs, launch and each observed result. Packaging
alone leaves this check open.
