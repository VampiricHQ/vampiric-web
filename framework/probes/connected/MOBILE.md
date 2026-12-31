# One story feed across four readers

Run the [headless comparison](mobile_tests.blood) from `framework/` with
Blood 0.0.24. These commands need no SDK, device, browser or network.

```sh
blood check --frozen probes/connected/
blood lint --frozen probes/connected/
BLOOD_NO_VERDICT_CACHE=1 blood test --frozen --engine native probes/connected/mobile_tests.blood probes/connected/browser/reader_tests.blood
```

Each test starts the [story routes](main.blood) with an in-memory SQLite
database. The fixture supplies session cookies through `http.call_exchange`.
Only the service resolves accounts, membership and write permissions.
The mobile models receive a status and a response body. They have no
database or session access.

| Consumer | What runs in the test |
| --- | --- |
| [iOS scene](mobile/ios_tests.blood) | Activation subscribes once. Leaving the active state cancels a pending read and clears the list. |
| [Android activity](mobile/android_tests.blood) | A resumed activity needs a rendering surface. Either can arrive first. Surface loss cancels a read. Back leaves a selected detail, and withdrawal retires that detail. |
| [Browser](mobile/web_tests.blood) | The same `StoryView` methods used by the Wasm exports emit a POST and text updates. The test checks their actual DOM command data and the HTML fallback at `/reader`. |
| API | A fresh authorized `GET /read/stories/field` provides the reference rows and cursor at each comparison. |

The [shared display rule](shared/projection.blood) accepts bounded,
nonblank, single-line titles. It preserves the wire value and trims outer
spaces for display. A title of `  Côte  ` must appear as `Côte` in every
view. Invalid rows fail the server read and put a client receiving an
invalid snapshot into retry.

The browser and [mobile feed](mobile/subscription_tests.blood) use one
[reader](browser/reader.blood) for snapshots, deltas and retry. A mobile
host can issue one read at a time. Cancellation returns the ticket the
host should abort. A delayed reply must match both the source and request
number, including when a retry keeps the same source. The test withholds
an edit across suspension, withdraws the story, then checks a fresh
snapshot on resume. A simulated disconnect, retry, later publication and
withdrawal must converge with the API. Signing out clears the subscriptions
and denies the next server read.

On Linux with Blood 0.0.24, the frozen check passed and lint reported
zero findings. Both lifecycle comparisons and both reader tests passed.
The separate SSE and two-profile Chromium tests also passed after
rebuilding the browser module with the shared rule.

These models exercise Blood state transitions on the build host. They
do not build UI targets, dispatch real OS callbacks, abort native sockets,
install packages or verify a device launch. The [Chromium and loopback
checks](README.md#ordinary-chromium-with-blood-wasm) exercise the live
web path separately. Persistent replicas are outside this test.
