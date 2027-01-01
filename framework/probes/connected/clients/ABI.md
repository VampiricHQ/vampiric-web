# Calling the mobile readers

The [iOS](ios/host.blood) and [Android](android/host.blood) adapters export
the four Blood UI callbacks plus three hooks for the reader's transport.
The [Linux driver](abi/main.blood.in) links **separately** against each
release library. It requires no UI or database dependency of its own.

## Reproduce on Linux

From `framework/` with Blood 0.0.24, system Clang and the locked packages
available, run the following in a shell.

```sh
(
set -e
export PATH="$HOME/.blood/toolchains/v0.0.24:/usr/bin:$PATH"
export BLOOD_CC=/usr/bin/clang BLOOD_JOBS=2
src=probes/connected/clients/abi
out=$(mktemp -d)
echo "$out"
for os in ios android; do
    app="$out/$os"
    mkdir -p "$app/lib"
    blood build "story_$os.main" --slot r04-export --release --frozen \
        --emit cdylib --emit-header "$app/BloodApp.h" -o "$app/lib/libreader.so"
    cp "$src/package.blood.in" "$app/package.blood"
    cp "$src/main.blood.in" "$app/main.blood"
    cp "$src/$os.blood.in" "$app/driver.blood"
    (
        cd "$app"
        blood pkg lock --offline
        blood check --frozen
        blood lint --frozen
        blood build verify.main --frozen -o check-abi
        LD_LIBRARY_PATH="$app/lib" ./check-abi
        echo "$os callbacks passed"
    )
done
)
```

On Linux x86-64 with Clang 23.1.5 both drivers built and exited zero in a
fresh workspace copy. Each called all seven symbols, delivered a snapshot
at cursor 7, exercised resize and tick, suspended a pending read, rejected a
late reply, resumed at cursor −1 and signed out. A nonzero exit identifies
the failed check in the driver. The generated Android declarations also
passed a syntax check alongside [AndroidApp.h](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/android/AndroidApp.h).
These checks use Linux host libraries with no native window. They verify
the callback boundary and request flags. They cannot verify pixels or
platform launch.

## Host contract

Use the prefix `blood_ios_` or `blood_android_`. Follow the generated
`BloodApp.h` signatures. Use the same UI thread for all seven calls and
check `blood_last_trap_code()` after each. A worker can perform the HTTP
read, then post its result back to the owning thread.

| Callback | When to call it |
| --- | --- |
| `open` | Once an active scene or resumed activity has a surface. Keep its nonzero generation-tagged handle. |
| `event` | Deliver resize and input in sixteenths of a point with monotonic nanoseconds. Apply the key reply immediately, including Android Back. Resize and tick present frames. Schedule the next tick only when requested or when new data needs a frame. |
| `poll` | On activation, refresh, retry or the host's polling timer, provide a one-element signed 64-bit cursor buffer. A nonzero result claims one read. Keep the handle and returned serial together. Send only the decimal cursor to `POST /sync/stories/field` using the host's session. |
| `reply` | Submit the same handle and serial, status and body. Status zero signals transport failure. Success requires bounded UTF-8 JSON (8,192 bytes). False means the reply was obsolete. After delivery, request a tick. Clear the displayed frame on denial. |
| `lifecycle` | Use 0 before suspension or surface loss and 2 on sign-out. Cancel the worker named by the returned serial, if any, and hide the old frame. Use 1 to resume once active and configured. It returns 1 on success. A signed-out reader must be closed and reopened. |
| `snapshot` | The reader persists nothing. The callback reports zero bytes, writes nothing and the reader never requests a save. |
| `close` | After cancelling pending work, release the handle. A second close returns false. |

A Blood host in the same build can use `open_reader()`, `activate`, `poll`,
`accept`, `suspend`, `sign_out` and `close_reader` directly. The
[loopback test](../live_mobile_tests.blood) pairs the returned tickets with
[cancellable transport](transport/client.blood). The local handle and
serial never enter the HTTP body.

## Drive a reader from a Blood host

The [poller](transport/poller.blood) connects a [scene](ios/host.blood)
or [activity](android/host.blood) to one HTTP worker. The
[live driver](../mobile/polling_tests.blood) shows each resource's lifetime.
Use either this path or the seven callbacks for a given handle.

1. On the UI thread, call `open_reader()` and bind `story_ios.Scene(handle)`
   or `story_android.Activity(handle)`. Create a fresh `Poller` and `Mailbox`
   per reader. Run `box.serve(port, account)` in a scoped worker. Only the
   loopback fixture knows these accounts. Change accounts by opening a
   new handle, mailbox and worker.
2. Pass the current foreground and surface flags to `visible` on each
   change. Both must be true to start. Hide the old frame on either loss.
   Suspension clears the screen and cancels the worker's token. If its
   reply was already queued, the UI discards it before claiming a new read.
3. Call `step(box, now_ns)` after activation, input and timer events. Use
   a monotonic clock and `wake_at(now_ns)` for the next one-shot timer.
   While a request is in flight it checks for a reply every 16 ms. The
   next refresh is 500 ms after a valid reply and two seconds after a
   failed read or bad batch. Refresh and Retry taps bypass that delay.
4. Request a tick on `Redraw` or `Clear`. A stopped feed presents an empty
   scene and accessibility tree on the next frame. Hide the native view
   immediately on denial or sign-out, even if the OS has stopped
   presenting frames. A denied reader cannot resume.
5. Close the poller inside the bound UI provider, close the mailbox to
   wake the worker, join it, release the mailbox and close the handle.

## Stage a live iOS scene

The [reader stager](../../../../tools/story_android/main.blood) also
accepts `--ios-port`. It copies the iOS screen, shared display rules and
transport to a fresh workspace. The [loopback adapter](../../../../tools/story_android/live.blood.in)
binds the worker to `Scene`. It starts suspended, ignores saved account
data and refuses external polling or replies while it owns the feed.
The ordinary iOS package keeps the seven host-driven entry points and
requires no networking capabilities.

Start a [fresh disposable service](../README.md#use-a-fixed-loopback-port-for-a-device)
on port 48327. From the Web checkout on Linux, exercise the callbacks
and worker with Blood 0.0.24. The test uses the fixture's writer, signs
out the fictional reader and needs a new service for each run.

```sh
export BLOOD_CC=/usr/bin/clang
out=$(mktemp -d)
(
    cd tools/story_android &&
    blood run stage_reader.main --frozen -- ../../framework "$out/scene" --ios-port 48327
)
cp tools/story_android/abi/ios_tests.blood.in "$out/scene/reader/loopback_tests.blood"
(
    cd "$out/scene" &&
    blood check --frozen && blood lint --frozen &&
    blood test --engine native --frozen reader/loopback_tests.blood &&
    blood build story_ios.main --release --frozen --emit cdylib --emit-header BloodApp.h -o libreader.so
)
```

For an installed trial use [the Simulator builder](../../../../tools/story_ios/README.md)
on Apple Silicon with Xcode. Its `--ios-simulator-port` stage adds the
[Blood UIKit entry and delegates](../../../../tools/story_android/uikit.blood.in).
The ordinary `--ios-port` stage above keeps those imports out of the Linux library.
The loopback account belongs only in a disposable development build.

The launcher registers a single iPhone window with the
[UIKit scene lifecycle](https://developer.apple.com/documentation/technotes/tn3187-migrating-to-the-uikit-scene-based-life-cycle).
The [scene binding](../../../../tools/story_android/scene.blood.in)
accepts activation before or after the first layout. It suspends the
worker and hides the window when the scene resigns activity. Restoring
an active scene resumes the display link. Disconnecting releases the
controller and its window. The adapter uses the pinned controller's
`BloodSurface` subview and its `suspend:` and `resume:` methods.
Recheck these private details whenever the UI dependency changes.

## Missing platform work

The stock hosts do not drive `poll`, `reply` or `lifecycle`. The Linux
driver uses simulated OS notifications. Resize and pointer cancellation
cannot reliably identify backgrounding.

* [BloodViewController](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/ios/BloodViewController.m)
  pauses the display link on suspension. The Simulator builder supplies
  the entry point and links the generated library with the pinned host
  and Metal renderer. The Apple link, signature and installed scene
  still require verification on a Mac with Xcode.
* [NativeActivity](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/android/host/native_activity.c)
  handles pause and window loss internally. Its blur event can also cancel
  a touch. The [C23 host and Vulkan bootstrap](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/android/README.md#native-host-c23)
  supply `ANativeActivity_onCreate` and the renderer in the
  [staged Android build](../../../../tools/story_android/README.md).
  The [live adapter](../../../../tools/story_android/live.blood.in) starts
  one `story_transport.Device` thread on open, checks for completions on
  requested frames and joins on close. External poll and reply calls are
  disabled while the worker owns the reader. Only the explicit lifecycle
  callback can distinguish suspension from mere loss of focus.
  The opt-in [lifecycle build](../../../../tools/story_android/README.md#forward-android-lifecycle-events)
  forwards OS pause and removal of the current window before the stock
  handler. It resumes after the host configures an active window and
  requests a redraw. This path uses a checked ARM64 layout for the pinned
  host. The installed API 34 run recorded pause, detach and attachment.

The following are standalone compiler checks. Use the staged build above
for an APK with a NativeActivity entry point. Clear a Linux-only compiler
override before asking Blood to discover the target SDK.

```sh
w=$(mktemp -d)
unset BLOOD_CC
blood build story_ios.main --release --frozen --target ios-sim-arm64 --emit staticlib --emit-header "$w/BloodApp.h" -o "$w/libreader.a"
blood build story_android.main --release --frozen --target android-arm64 --emit cdylib -o "$w/libreader.so"
```

The Linux host reported `no iphonesimulator SDK found; install Xcode or set BLOOD_IOS_SIMULATOR_SDK`.
The Android check first lacked an NDK. A separate AOSP r27 toolchain
enabled the staged ARM64 build. The [installed Android trial](../MOBILE.md#installed-checks)
used the SDK's r27 NDK. The iOS trial remains open.
