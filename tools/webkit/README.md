# Blood host for the WebKitGTK browser probe

Run this test on Linux x86-64 with Blood 0.0.24. It needs GTK 3,
WebKitGTK 4.1, JavaScriptCoreGTK 4.1 and their development libraries,
`WebKitWebDriver`, Xvfb, `xvfb-run`, `xauth`, `dbus-run-session` and
the [Wasm linker](../../framework/probes/wasm/README.md). Keep the normal
native linker on PATH. Set `BLOOD_WASM_LD` to the absolute path of
`wasm-ld` when using a separate Wasm toolchain.

Run from the repository root.

```sh
(cd tools/webkit && blood check && blood lint && blood test --engine native)
cd framework
VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/webkit_tests.blood
```

The opt-in [test](../../framework/test/browser/webkit_tests.blood) builds
the host, extension and Journal probe module from this checkout into a
private directory. WebDriver starts an ephemeral, sandboxed GTK web view
on the virtual display. Use the temporary host only for these fixtures.
Normal applications have no WebKit dependency. Never point the host at
a directory of third-party extensions.

1. WebDriver navigates to a loopback page and sends real keyboard and
   button input. It reads the form, output and callback counter. The page
   contains no scripts. No driver command computes or writes feedback.
2. [The Blood extension](extension/main.blood) uses WebKit's native callbacks
   in an isolated script world. It calls the engine's fetch and
   WebAssembly.instantiateStreaming APIs through typed native functions.
   It never supplies script source. The [ABI adapter](extension/wasm_api.blood)
   checks the version, uses the module allocator, copies the UTF-8 bytes,
   reads the title decision and releases the buffer. Wasm owns validation.
   The extension owns the event listener and text update.
3. The first space must change the output before submission. Three removal
   and remount cycles, each with two connect clicks, must produce five
   callbacks total including the final accented character. A disconnected
   input must leave the count unchanged. The server records route IDs only.
4. The second page returns 404 for the module. No hint appears and ordinary
   form submission must still succeed. The test expects a single module
   request and one submission per page.

On December 27, 2026 both pages passed with WebKitGTK 2.54.3 and
WebKitWebDriver 2.54.5. An inert input callback failed on the first space.
The result depends on the native Blood extension. It grants no capability
to an ordinary browser visiting a Vampiric site. Keep the separate
[Chromium observation](../../framework/probes/wasm/README.md#chromium-host-probe).
