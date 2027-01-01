# Build the experimental iPhone Simulator reader

Use an Apple Silicon Mac with Xcode selected, an iOS 17 or newer Simulator
runtime, Blood 0.0.24 and the framework's locked dependencies cached. The
pinned Metal renderer requires Clang with C23 `#embed` and Objective-C ARC.
This is the local [R04 trial](../../roadmap/12-connected-apps.md#r04-deliver-the-same-reader-on-ios-and-android).
Use a disposable simulator and the fictional loopback account only.

## Build

From the Web checkout, use absolute paths and a new output directory outside
the source trees. The [stager](../story_android/main.blood) supplies the
Blood app delegate, scene delegate and live worker for this target.

```sh
export PATH="$HOME/.blood/toolchains/v0.0.24:$PATH"
unset BLOOD_CC BLOOD_IOS_SIMULATOR_SDK
root=$(pwd -P)
work=$(mktemp -d)
xcodebuild -version
xcrun --sdk iphonesimulator --show-sdk-version
blood --version
(
    cd tools/story_android &&
    blood run stage_reader.main --frozen -- "$root/framework" "$work/stage" --ios-simulator-port 48327
) &&
(
    cd tools/story_ios &&
    blood run story_ios_bundle.main --frozen -- "$root/framework" "$work/stage" "$work/out"
)
```

The builder checks both UI pins with `blood pkg info ui --json --frozen`.
It emits `BloodApp.h` and `libreader.a` beside `Reader.app`, links the pinned
UIKit controller and Metal renderer to the ARM64 `reader_ios_main` entry,
then applies and verifies a local ad-hoc signature. No signing identity,
profile or distribution artifact is required. A failure removes only the
new output directory. The stage stays available for inspection.

## Try the installed reader

In another terminal at the same checkout, start a fresh
[loopback service](../../framework/probes/connected/README.md#use-a-fixed-loopback-port-for-a-device).

```sh
cd framework
mkdir -p tmp/bin
blood build connected.main --dev --frozen -o tmp/bin/connected-mobile
tmp/bin/connected-mobile --mobile 48327
```

In the original terminal, select a disposable iPhone from the list. At
`read`, paste its simulator UUID and press Return.

```sh
xcrun simctl list devices available
read -r udid
xcrun simctl bootstatus "$udid" -b
open -a Simulator
xcrun simctl install "$udid" "$work/out/Reader.app"
xcrun simctl launch "$udid" dev.vampiric.reader
```

Repeat the [installed checks](../../framework/probes/connected/MOBILE.md#installed-checks)
on port 48327. Record activation, withdrawal, offline recovery, suspension
and sign-out against a fresh authorized read and the browser. The builder
does not install, launch or operate a simulator.

## Linux checks

Run these from `tools/story_ios/` with Blood 0.0.24 and the pinned UI cached.

```sh
blood check --frozen
blood lint --frozen
blood test --frozen --engine vm plan_tests.blood
blood test --frozen --engine native
```

The VM covers command arguments, pins, header, paths and property list.
Native tests also inspect the real cached UI and use recorded tool behavior
to check packaging and failure cleanup. Linux reached the Xcode preflight
with a real simulator stage. The Apple link, signature, installation and
lifecycle on Simulator remain unverified.
