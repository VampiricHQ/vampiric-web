# Night Journal browser tests

Run this opt-in test from `framework/` with matching `chromium` and `chromedriver` executables on `PATH`.

```sh
VAMP_TEST_BROWSER=1 blood test --engine native test/browser/keyboard_tests.blood
```

Without the flag, Blood reports the browser test as skipped. With the flag, missing browser tools fail the test. Use a short temporary directory on Linux if Chromium reports that its socket path is too long.

The test builds its own journal binary, migrates a fresh database and starts a local editor and ChromeDriver on OS-assigned loopback ports. It creates a disposable headless profile with scripts disabled. In light and dark modes it closes and reopens the form with Enter and Space, submits a blank title and checks that the open form focuses the invalid field. This tests the HTML fallback. It does not prove Wasm can access the DOM.

Verified on Linux with Chromium and ChromeDriver 159.0.8154.112.

The separate [Wasm host probe](../../probes/wasm/README.md#chromium-host-probe) tests pre-submit feedback with scripts enabled. It reports a blocked browser capability as skipped.

The keyboard suite also verifies reader refresh with scripts disabled. It opens the draft-only list, publishes from a separate Blood client, clicks **Refresh** and follows the new post link. After withdrawal, the detail page's **Refresh** link must replace the old article with the missing-page heading. This passed on Chromium and ChromeDriver 159.0.8154.112. Automatic browser refresh remains gated by the [Wasm host probe](../../probes/wasm/README.md#chromium-host-probe).

The same session saves a draft via an ordinary form, follows the redirect to
edit, rejects a blank edit and checks that the body survives and title takes
focus. It follows the reader link, uses browser back and forward, and checks
the correction link, associated labels and control bounds at 390 and 1024
pixel viewport widths.
