# Cross-build the connected Android reader

This [R04 experiment](../../roadmap/12-connected-apps.md#r04-deliver-the-same-reader-on-ios-and-android)
builds an unsigned ARM64 package for inspection. It links the
[Blood reader](../../framework/probes/connected/clients/android/host.blood)
with Blood UI's unmodified NativeActivity and Vulkan renderer. The stock
activity does not start a subscription. Use the opt-in loopback build
below to start a dedicated HTTP worker in Blood. The same tool can
[stage the iOS scene](../../framework/probes/connected/clients/ABI.md#stage-a-live-ios-scene)
without linking the Android host or using the NDK. For a UIKit entry
point use the [separate Simulator build](../story_ios/README.md).

## Reproduce the build

Start in the Web checkout on Linux x86-64. Have the framework dependencies
cached for Blood 0.0.24. Set `ANDROID_NDK_HOME` to a complete NDK root and
`VAMP_ANDROID_FRAMEWORK` to the absolute path of an API 33 or newer
`android.jar` or `framework-res.apk`. Put AAPT2 on PATH.

```sh
export PATH="$HOME/.blood/toolchains/v0.0.24:$PATH"
unset BLOOD_CC
out=$(mktemp -d)
(
    cd tools/story_android &&
    blood run stage_reader.main --frozen -- ../../framework "$out/app"
)
(
    cd "$out/app" &&
    blood check --frozen &&
    blood lint --frozen &&
    blood build story_android.main --frozen --release --target android-arm64 \
        --emit cdylib --emit-header BloodApp.h -o libreader.so
)
(
    cd tools/android_package &&
    blood run android_package.main --frozen -- --connected \
        "$VAMP_ANDROID_FRAMEWORK" "$out/app/libreader.so" "$out/reader-unsigned.apk"
)
sha256sum "$out/app/libreader.so" "$out/reader-unsigned.apk"
```

The staging tool creates a new directory and refuses to overwrite one.
It copies the current shared rules and Android reader, omits tests and
gets the host paths from `blood pkg info --frozen --json` for `ui` and
`ui.android`. Only the staged package receives the six C23 sources listed
in the [upstream guide](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/android/README.md#native-host-c23),
their headers and the Vulkan bootstrap. The staging tool runs
`blood pkg lock --offline` and compares each resolved entry with
the framework lock. The full workspace and its Linux builds stay unchanged.

## Run the live fixture

Follow the [fixed-port service instructions](../../framework/probes/connected/README.md#use-a-fixed-loopback-port-for-a-device).
Choose the same port for the service, stage and device loopback. The
following example uses 48327. Set `out` to a fresh directory. In the
build above replace the staging command with

```sh
blood run stage_reader.main --frozen -- ../../framework "$out/app" --live-port 48327
```

This adds the locked HTTP dependencies and replaces only the staged
entry points with [the fixture adapter](live.blood.in). Its test account
is always `b`. Only the port is configurable. No writer session is used
by the worker. Never distribute a build with fixture accounts. The
default build has no transport capabilities or fixture session.

### Forward Android lifecycle events

For the installed lifecycle trial use this staging command in place of
`--live-port`. Keep the same build, packaging and signing steps.

```sh
blood run stage_reader.main --frozen -- ../../framework "$out/app" --lifecycle-port 48327
```

This experimental option requires the Linux x86-64 NDK r27 toolchain.
The [stager](platform.blood) compiles the locked NativeActivity source
with the ARM64 API 28 compiler. It renames the entry point and exposes
the original pause, resume, window creation, window destruction and
redraw functions in a private archive. It checks the compiler's structure
sizes, field types and byte offsets before copying the [Blood adapter](platform.blood.in).
An unknown layout stops staging and removes the partial workspace.
No changes are made to the dependency cache or the SDK.

The adapter calls the original entry before installing four callbacks in
the activity's table. It cancels delivery before pause or removal of the
current window. It starts suspended, requires an active, configured
renderer after resume or attachment and requests a redraw so the first
poll can start without a tap. Callback arguments do not outlive the call.
The adapter depends on private Blood UI 0.0.24 fields and is specific to
this experiment. Recheck both the layout and callback order before
changing the NDK or host. A failed renderer setup leaves delivery suspended.

### Install and exercise the reader

Use a disposable development signing key and an isolated Android API 34
target with ARM64 support and Vulkan 1.1. With the selected emulator's
serial in `serial`, JDK tools on PATH and the SDK build tools available,
run from the checkout root after packaging. Use a new output directory
and reuse the disposable key only for repeat installs in the same trial.

```sh
keytool -genkeypair -keystore "$out/trial.p12" -storetype PKCS12 \
    -storepass android -keypass android -alias androiddebugkey -keyalg RSA \
    -keysize 2048 -validity 14 -dname "CN=Android Debug, O=Local Test, C=CA"
zipalign -p 4 "$out/reader-unsigned.apk" "$out/aligned.apk"
apksigner sign --ks "$out/trial.p12" --ks-key-alias androiddebugkey \
    --ks-pass pass:android --out "$out/trial.apk" "$out/aligned.apk"
apksigner verify -v "$out/trial.apk"
zipalign -c -p 4 "$out/trial.apk"
adb -s "$serial" reverse tcp:48327 tcp:48327
adb -s "$serial" install "$out/trial.apk"
```

Open Vampiric Reader. Compare Lake and Ridge with Chromium and the API.
Publish, open the first row, test Back, and check withdrawal after
backgrounding. Simulate disconnection with the fixture's `offline`
control, restore it with `online`, try Retry and sign out in Chromium.
The two readers share the test account. Stop the service and remove the
forward with `adb -s "$serial" reverse --remove tcp:48327` after the trial.

For the lifecycle trial, leave Chromium on a different page. Use the
fixture writer's `hold` action and wait for `GET /fixture/held` to return
one. Press Home. Check for zero held requests and the `pause` and
`detach` messages in `adb -s "$serial" logcat -d -s VampReader:I`.
Change the visible rows, send `resume` to the fixture, and reopen the app
without touching its content. Compare the new titles with the API and
Chromium. Expect `attach` when a window is recreated or `resume` when
Android kept the window during suspension. The log records only fixed
event names.

## Test the live callbacks on Linux

Run the same fresh fixture on port 48327. Use a new staging directory
and the same release entry points without the Android C link. The driver
links to the emitted library and injects no data. A successful Back reply
requires a story fetched over HTTP and opened through pointer input.

```sh
export BLOOD_CC=/usr/bin/clang
out=$(mktemp -d)
mkdir -p "$out/verify/lib"
cp tools/story_android/abi/main.blood.in "$out/verify/main.blood"
cp tools/story_android/abi/package.blood.in "$out/verify/package.blood"
cp framework/probes/connected/clients/abi/android.blood.in "$out/verify/driver.blood"
(
    cd tools/story_android &&
    blood run stage_reader.main --frozen -- ../../framework "$out/host" --host-test-port 48327
)
(
    cd "$out/host" &&
    blood build story_android.main --release --frozen --emit cdylib -o "$out/verify/lib/libreader.so"
)
(
    cd "$out/verify" &&
    blood pkg lock --offline && blood check --frozen && blood lint --frozen &&
    blood build verify.main --frozen -o check-abi &&
    LD_LIBRARY_PATH="$out/verify/lib" ./check-abi
)
```

The [driver](abi/main.blood.in) also checks that blur stops the frame
request, focus reactivates the feed, explicit suspension wins over focus,
resize after resume restarts frames without a new focus event,
sign-out is terminal and closing the handle twice is safe.

## Check the packages

Use `blood check --frozen`, `blood lint --frozen` and
`blood test --engine native --frozen` in both tool directories. The
[packager](../android_package/README.md) checks the NativeActivity entry,
all seven exported reader functions and the APK metadata. To compare the
generated header with the pinned UI contract on Linux, run from `$out/app`.

```sh
"$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android28-clang" \
    -std=c23 -include BloodApp.h -x c-header -fsyntax-only reader/android/AndroidApp.h
```

## Local evidence

Two builds with `--live-port 48327`, Blood 0.0.24, Android NDK
27.0.12077973, build tools 34.0.0 and API 34 produced identical headers,
locks and the following files. The [display edit](../../framework/probes/connected/MOBILE.md#change-one-rule)
in a disposable copy changed the APK to 866,544 bytes with the same
header and lock. Signing and alignment were checked separately.

| Live output | Bytes | SHA-256 |
| --- | ---: | --- |
| `libreader.so` | 1,728,536 | `83fbb66b0e799fbecdd42e125846a7a0b92846ec26585fe8bdd928d0a222bb78` |
| `reader-unsigned.apk` | 866,423 | `81c6461d4f449ecfcaaed612bd9476a902dedf5e131d672bd162a0da8872cb6e` |

Both the normal display and changed-rule builds were installed and
compared with Chromium and the API in the [Android trial](../../framework/probes/connected/MOBILE.md#installed-checks).

### Lifecycle build

Two fresh stages with `--lifecycle-port 48327`, one from a separate
source copy, used the same Linux SDK and the same pinned dependencies.
The headers, locks, private host archives and both outputs matched.
The NDK compiler also checked the generated header with `AndroidApp.h`.

| Lifecycle output | Bytes | SHA-256 |
| --- | ---: | --- |
| `libreader.so` | 1,730,464 | `836115b286f75a2777ac3a1dbb41728a7a3db6c0a183a386befa10a90a4d6ab3` |
| `reader-unsigned.apk` | 867,226 | `a1dde20072055474338e8bce38eed51063fbc5c2ea66aa32d0d3484c16a33cb4` |

On Android 14 the installed app logged `pause`, `detach` and `attach`
on the same UI thread across Home and return. The system recreated the
window each time. The retained-window sequence ran in the Linux driver only.

### Earlier build without a worker

Two fresh staging directories used the same dependency cache, Blood 0.0.24,
[AOSP NDK r27](https://android.googlesource.com/toolchain/prebuilts/ndk/r27/+/c1f08c69904869adc0759667e0ffa683d57025fa)
(27.0.12077973, Clang 18.0.1), Debian AAPT2 2.19 and API 33 resources.
The app targets API 34, with API 28 as its minimum. The generated headers,
11-dependency locks, libraries and unsigned packages matched byte for byte.

| Output | Bytes | SHA-256 |
| --- | ---: | --- |
| `libreader.so` | 1,183,680 | `2a07f1af4f8b1d0f82bffe2baaafb69d292947c23d268068249c73abca245027` |
| `reader-unsigned.apk` | 598,860 | `ab76a4e6f48216b9ad22a7fe59e5131d5446cfb0efb39ff11d7d0e8cb5e14eab` |

The library had 16 KiB aligned load segments. The manifest declared
NativeActivity, Vulkan 1.1 and only the INTERNET permission. Clang 23.1.5
checked all six sources against the NDK sysroot. Blood UI's JNI text,
Vulkan text, renderer and scene tests passed with Linux stubs.
Repeating the [display-rule edit](../../framework/probes/connected/MOBILE.md#change-one-rule)
in a disposable stage changed the package to 599,145 bytes. Its header
and lock stayed identical. That check establishes a rebuild only.

## Lifecycle limits

The live build uses the [reader callbacks](../../framework/probes/connected/clients/ABI.md)
and requests frames while the worker is active. The UI checks the
mailbox without waiting on the HTTP read. Blur clears the reader and
focus or a new touch can reactivate it. A cancelled touch can also cause
blur. Explicit suspension blocks reactivation until a resume arrives.
The upstream host handles pause and surface loss internally. The
`--live-port` build relies on focus. Only the [lifecycle build](#forward-android-lifecycle-events)
forwards OS pause and window loss directly to the reader.
