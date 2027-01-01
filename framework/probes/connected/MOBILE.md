# One story feed across four readers

The [iOS](clients/ios/view.blood) and [Android](clients/android/view.blood)
packages use Blood UI surfaces. The executable entry points exercise them
on the build host with `ui.OutlineText`. These are Linux executables.
The [Android cross-build](../../../tools/story_android/README.md) also
produces a reproducible unsigned ARM64 APK with NativeActivity and Vulkan.
The live build ran on an Android 14 emulator. The
[iOS Simulator trial](../../../tools/story_ios/README.md) still needs a Mac with Xcode.
The [host callbacks](clients/ABI.md) also run in separate Linux libraries.
They expose requests and cancellation to a platform host. The
[staged iOS scene](clients/ABI.md#stage-a-live-ios-scene) can also own
the loopback worker and receive explicit scene events.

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
BLOOD_NO_VERDICT_CACHE=1 blood test --frozen --engine native probes/connected/
out=$(mktemp -d)
blood build --dev --frozen story_ios.main -o "$out/ios"
blood build --dev --frozen story_android.main -o "$out/android"
"$out/ios" && "$out/android"
```

Zero means that every checkpoint ran. A nonzero exit identifies the
checkpoint in the [iOS](clients/ios/main.blood) or
[Android](clients/android/main.blood) entry point.

## Compare the clients

The [in-process tests](mobile_tests.blood) start the [story routes](main.blood)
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

## Schedule reads without blocking the UI

The [Blood host driver](clients/ABI.md#drive-a-reader-from-a-blood-host)
binds a scene or activity to one bounded worker. The
[transport tests](clients/transport/poller_tests.blood) hold an old denial
across a surface change, check the retry timer, close the mailbox before
and after displaying a reply and verify cancellation on sign-out. The
[iOS](clients/ios/view_tests.blood) and
[Android](clients/android/view_tests.blood) frame tests reproduce a
stopped reader that previously skipped the entire frame. Both now submit
an empty scene after denial. These tests inspect the Blood frame and
accessibility data. They cannot check a device's display.

## Run both readers and Chromium on one service

The [live test](live_mobile_tests.blood) binds a real HTTP listener on
loopback. Without browser assets it still runs both mobile clients,
the API, socket cancellation, disconnect and sign-out. To add Chromium,
install the [browser prerequisites](README.md#ordinary-chromium-with-blood-wasm)
and run the following from `framework/`.

```sh
VAMP_BLOOD_WEB=/absolute/path/to/blood-web BLOOD_NO_VERDICT_CACHE=1 \
  blood test --frozen --engine native --show-output probes/connected/live_mobile_tests.blood
```

Each [transport](clients/transport/client.blood) call owns a cancellation
source and sends a decimal cursor to the fixed sync path. The test host
supplies one of three fictional sessions. The view never handles a cookie.
Only the local reader handle, subscription and request number together
identify an outstanding operation. None of them goes in the request body.

| Exercise | Observed result |
| --- | --- |
| Start the [polling worker](mobile/polling_tests.blood) with one of two readiness flags missing | No HTTP read started. After both flags arrived, repeating activation preserved the scheduled refresh time. |
| Background an iOS scene or drop an Android surface during a scheduled read | The UI queued a new read before the fixture released the original response. Reconnection after a dropped poll respected the two-second retry delay. A revoked account cleared and stopped. |
| Suspend two readers with real responses held open | Both requests reported cancellation before release. The service released both slots. Reopening showed Lake and Ridge for one tenant and Harbour for the other. |
| Publish, edit, suspend and withdraw | Both screens and Chromium matched authorized reads at cursors 0, 1 and 3. Late responses could not restore Fresh snow. |
| Drop poll connections before headers | The two mobile screens offered Retry. Chromium displayed Retrying. The disconnected source's titles disappeared in all three readers. |
| Publish while offline and tap Retry on each mobile screen | Both clients requested a fresh snapshot independently. All three readers displayed Snow and Lake at cursor 4. |
| Sign out on the service | Each mobile poll and a fresh API read returned 403. The browser reported Signed out. All views cleared and both mobile subscriptions stopped. |

The host driver uses a controlled monotonic timer for scheduling and
real sockets for HTTP. The two mobile surfaces run on Linux. Real loopback cancellation and
ChromeDriver test the transport and the browser. The OS events are
simulated. Device scheduling, hardware rendering and OS backgrounding
still need installed trials.

## Repeatability on Linux x86-64

After the denial fix, two fresh workspace copies with the same dependency
cache produced identical startup executables. Both exited zero and both
release libraries passed their separate [ABI drivers](clients/ABI.md).

| Blood entry | Bytes | SHA-256 in both runs |
| --- | ---: | --- |
| `story_ios.main` | 3,209,544 | `ba948aed0426c75a78583a6a78b55eee211ab2a7d718160ef70742a53c329909` |
| `story_android.main` | 3,234,352 | `bad2e3b6cc613eb5b8f03bbdc68d4e1ac004683585c8c6ab65127ef8658f4420` |

### Earlier three-target comparison

The paired Web and CLI development workspace passed the frozen check,
lint and all 21 connected tests. The Chromium trial ran separately.
Both executables returned zero. A second build used a fresh copy
of the workspace sources, `workspace.blood` and `package.lock`, without
the first workspace's local build directory. The machine's dependency
and compiler caches were available. All three outputs matched byte for byte.

| Blood entry | Bytes | SHA-256 in both runs |
| --- | ---: | --- |
| `story_ios.main` | 3,189,104 | `e134f195766afbe10fe7f37e756a60071b9c87eeea7f409aaa6a80addc3a11bc` |
| `story_android.main` | 3,218,008 | `c7a2d41f248eec3763409ce02e003914da5cddfb89152ae9032fb1f9215e866a` |
| `story_browser.bw_open_entry` | 92,009 | `f8440e6783c414badc919da7b0bc672dfc5f00bda0b139460d3301dd159409a1` |

`blood pkg why ui --frozen` traces the UI dependencies to the two
client packages and the service's test dependencies. The shared package
has no capabilities or dependencies. The browser module built with
`--target wasm32-unknown-unknown --emit cdylib --opt z --lto full`
passed `wasm-validate`. It matched a build from only
`probes/connected/browser`, `probes/connected/shared` and
`probes/wasm/dom` in a workspace with zero external dependencies.

### Change one rule

In a disposable copy, change only the display expression in
[`story_titles`](shared/projection.blood) to
`titles.push("~${row.title.trim()}")`. Rebuild the two native executables.
Both stopped at checkpoint 3 because their fixture still expected Coast.
In the [live test](live_mobile_tests.blood) and its
[scheduled trials](mobile/polling_tests.blood), prefix each expected
display title with `~` and rerun with
Chromium enabled. The rebuilt Wasm and both screens displayed
`~Lake · ~Ridge` and then `~Snow · ~Lake`. The raw JSON rows stayed the same.
The original display expression remains in the project.

## Installed checks

The [loopback build](../../../tools/story_android/README.md#run-the-live-fixture)
ran on a Pixel 6 API 34 emulator with ARM64 translation, KVM and Vulkan.
The initial build placed the first title under the status bar. After a
regression test and layout correction, the device displayed both rows
below the status strip. Android Back closed detail. With Chromium away
from the reader, the fixture reported one held request before Home and
zero after it. Returning to the app showed the newly published row.

The changed display build and Chromium both showed the prefix while the
API returned unmodified titles. An edit updated the open detail and a
withdrawal closed it. A dropped connection cleared the rows and showed
Retry. Restoring the service and tapping Retry showed the new window.
Signing out in Chromium cleared the installed view and the API denied
the next request. The default display build was restored afterward.
These are emulator observations. The host did not expose interactive
accessibility nodes, so device input tests used screen coordinates.

A second Pixel 6 emulator ran the [lifecycle build](../../../tools/story_android/README.md#lifecycle-build).
The reader started with Lake and Ridge. It displayed Snow after publication
and Fresh snow in its open detail after an edit. Back returned to the list.
With Chromium away from the page, Home reduced the held request count
from one to zero. The activity logged pause and window destruction.
After withdrawal, reattaching the window restored Lake and Ridge without
a tap. Chromium and the API matched at cursors 0 through 4. A second
outage confirmed automatic recovery without input. Browser sign-out
cleared the screen and the next read returned 403. Backgrounding and
reopening after sign-out left the screen empty.

Use the [CLI host guide](https://github.com/VampiricHQ/cli/blob/main/MOBILE.md)
with the same Blood toolchain. The two `main` functions above are test
drivers. An installed host must own a window, forward lifecycle events to
`Screen`, deliver real responses for its poll tickets and cancel outstanding
requests on suspension. Keep credentials and authorization on the service.
The [live Android stage](../../../tools/story_android/README.md#run-the-live-fixture)
uses the activity's frame requests to drive a dedicated worker. The
default upstream activity handles pause and window loss internally.
Use `--lifecycle-port` for the explicit [callback adapter](clients/ABI.md#missing-platform-work).

| Target | Inputs to record | First check on the target |
| --- | --- | --- |
| iOS Simulator | `vamp doctor --target ios-sim-arm64`, macOS and Xcode versions, SDK, UIKit host and Metal renderer | [Build and launch the bundle](../../../tools/story_ios/README.md#build), background the scene during a read and confirm activation issues one fresh request. |
| Android | API 34, NDK r27, ARM64, NativeActivity and Vulkan | Home, pause, window destruction and reattachment passed. Android recreated the window each time. Resume with a retained window was tested only in the Linux driver. |

For each target separately, publish a story in the disposable test service,
withdraw it while the client is suspended and compare the resumed list
with the browser and authorized API. Disconnect, retry, then sign out and
switch accounts. Check that no old title, pending response or subscription
survives. Repeat from a clean checkout with the display-rule change above.
Record the actual build inputs, launch and each observed result. Packaging
alone leaves this check open.
