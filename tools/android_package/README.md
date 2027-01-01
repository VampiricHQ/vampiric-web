# Unsigned Android development package

This N04 tool packages an existing Blood UI NativeActivity library for local
inspection. The [R04 build guide](../story_android/README.md) links the
connected probe with Blood UI's NativeActivity and Vulkan renderer.
The [generated mobile reader](https://github.com/VampiricHQ/cli/blob/main/MOBILE.md)
has its own host requirements. Installed behavior remains experimental.

## Inputs

- Use Blood 0.0.30 with the committed package lock. Put
  [AAPT2](https://developer.android.com/tools/aapt2) on PATH and supply an
  API 33 or newer platform `android.jar` or equivalent `framework-res.apk`.
- Supply a trusted local build of `libreader.so`. The
  [pinned host contract](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/ui/android/README.md#native-host-c23)
  requires an Android NDK, the upstream C23 NativeActivity and Vulkan host,
  and the Blood application callbacks. The generator supplies the views.
  This tool never downloads or adds host code to your project.
- Use absolute input paths and a new output path. From `tools/android_package/`,
  with `VAMP_ANDROID_FRAMEWORK` pointing to the platform resources, run

  ```sh
  blood run android_package.main --frozen -- "$VAMP_ANDROID_FRAMEWORK" /absolute/libreader.so /absolute/reader-unsigned.apk
  ```

The input must be a little-endian AArch64 shared object with SONAME
`libreader.so`, 16 KiB compatible load segments and no executable interpreter.
The inspector requires defined global functions for `ANativeActivity_onCreate`
and `blood_android_{open,close,event,snapshot}`. Direct imports must include
`libandroid.so` and `libc.so` and may also include `liblog.so`, `libm.so` or
`libdl.so`. This checks ELF metadata only. Function signatures, dynamic loads
such as Vulkan and actual behavior require a real host.

For the connected probe, place `--connected` before the three paths.
This also requires defined global functions for
`blood_android_{poll,reply,lifecycle}`. It checks the exported symbols
only. The stock activity does not call those three hooks.

AAPT2 compiles a fixed manifest with no resource references. Blood builds a
fresh ZIP with just that binary manifest and the compressed library at
`lib/arm64-v8a/libreader.so`. Native library extraction is enabled. The
packager checks the application ID, SDK levels, launcher, ABI and single
INTERNET permission with AAPT2 before creating a new file. It prints a JSON
report with the direct imports and separate packaging, installation and
launch results. Exit 2 indicates incorrect arguments. Exit 1 indicates a
failed check, unavailable tool or output error.

## Test the package format

From `tools/android_package/`, run `blood check --frozen`, `blood lint --frozen`
and `blood test --engine native --frozen`. Set `VAMP_ANDROID_FRAMEWORK` to
enable the AAPT2 test. The other three tests need no Android tools.

The fixture is an inert ELF with empty text. It exercises packaging, wrong
architectures, alignment, hidden or missing callbacks, forbidden imports,
permission and launcher metadata, and refusal to replace an existing file.
It cannot run the reader. Unsigned APKs are for inspection only. The tool
never installs, starts, signs, uploads or publishes a package.
