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

## Observed browser operations

The command above exercised these operations on December 27, 2026 in
WebKitGTK 2.54.3 on Linux x86-64 with WebKitWebDriver 2.54.5. The driver
read the resulting document and server counters. The extension supplied
the behavior. Each test used a disposable session.

| Operation | Observed result |
| --- | --- |
| Startup and fallback | The linked H02 module ran. A second page received a module 404 and still submitted. |
| Input binding and removal | Three removals silenced input. Two reconnect clicks per cycle restored exactly one handler. |
| DOM reads and writes | A space displayed `Enter a title.` before submit. An accented letter cleared it. Typing issued no HTTP requests. |
| Forms | The submit event identified the clicked button. Each page issued one ordinary GET to the form action. |
| Focus and scrolling | The title input became the active control. The root scroll offset reached 96 CSS pixels. |
| History | After push and replace, Back, Forward and Back restored the expected URL and event state each time. |
| Page lifecycle | The next page consumed a one-use session marker written by `pagehide` after one submit. Leaving an extra submit observer attached failed this check. |
| HTML parsing | A detached document returned `Day & night` from an entity and nested markup. Only text reached the fixture. |
| SSE | One `posts_changed` event carried `refresh`. The extension closed the EventSource before reading the page again. |
| Same-origin fetch | A single GET to the fixed `/fresh` route yielded `Fresh reader.` after HTML parsing. Event data never selected a URL. |
| Cancellation | The host aborted a second body read after the server sent headers. The browser reported `AbortError` and both server subscriber counts returned to zero. |

See the [page callbacks](extension/page_ops.blood), [network callbacks](extension/network.blood)
and [WebDriver checks](../../framework/test/browser/page_ops_tests.blood).
These fixtures do not install click interception or automatic refresh
in generated applications.
