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

## Missing platform work

The stock hosts do not drive `poll`, `reply` or `lifecycle`. An integration
must schedule transport and explicit lifecycle notifications. A resize or
a pointer cancellation cannot reliably identify backgrounding.

* [BloodViewController](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/ios/BloodViewController.m)
  pauses the display link on suspension. It needs a UIKit application entry
  point, the generated header and static library, and Blood's Metal renderer.
* [NativeActivity](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/android/host/native_activity.c)
  handles pause and window loss internally. Its blur event can also cancel
  a touch. The [C23 host and Vulkan bootstrap](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/android/README.md#native-host-c23)
  must be linked into the Android library to supply `ANativeActivity_onCreate`
  and the renderer. The probe does not bundle those sources.

The following are target checks only. Neither produced a mobile artifact
on the Linux host. Clear a Linux-only compiler override before asking
Blood to discover the target SDK.

```sh
w=$(mktemp -d)
unset BLOOD_CC
blood build story_ios.main --release --frozen --target ios-sim-arm64 --emit staticlib --emit-header "$w/BloodApp.h" -o "$w/libreader.a"
blood build story_android.main --release --frozen --target android-arm64 --emit cdylib -o "$w/libreader.so"
```

Blood reported `no iphonesimulator SDK found; install Xcode or set BLOOD_IOS_SIMULATOR_SDK`
and `no complete Android NDK found (need clang, ld.lld, sysroot/usr/include, and API 28 crtbegin_so.o); install the Android NDK (API 28+) and set ANDROID_NDK_HOME or ANDROID_HOME, or set BLOOD_CC`.
Both installed trials remain open.
