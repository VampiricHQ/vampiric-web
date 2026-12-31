# Night Journal WebAssembly probe

The optional probe compiles the [shared rule](../../journal_rules/title.blood) with no system capabilities. It runs in a standalone Wasmtime process. A passing result establishes native and Wasm agreement for the fixtures, independent of browser integration.

Run these commands from `framework/` with Blood 0.0.24. The linked test needs Clang with a wasm32 target, LLD's `wasm-ld`, Wasmtime and WABT's `wasm-objdump`. If using a local tool cache, activate it in the current shell. Adjust the directory to your installation. The test also accepts an existing toolchain on `PATH`.

```sh
tools="$HOME/.cache/vamp-wasm/llvm23-wasmtime51"
export PATH="$tools/bin:$PATH"
export LD_LIBRARY_PATH="$tools/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export BLOOD_WASM_LD="$tools/bin/wasm-ld"
```

```sh
blood test probes/wasm/
VAMP_TEST_WASM=1 blood test --engine native --show-output test/wasm_parity_tests.blood
```

The second test skips without the flag. With the flag it requires all tools, builds a fresh temporary module, checks the exact exports and rejects imports. It compares each Wasm result with the native rule. A missing export, a trap or a version other than 1 fails the test.

For manual inspection, run the following from the same directory.

```sh
mkdir -p tmp
blood build journal_wasm.root --target wasm32-unknown-unknown --emit cdylib -o tmp/journal.wasm
wasm-objdump -x tmp/journal.wasm
wasmtime run --invoke journal_version tmp/journal.wasm
wasmtime run --invoke journal_title_fixture_v1 tmp/journal.wasm 3
wasmtime run -W max-memory-size=4194304,trap-on-grow-failure=y --invoke journal_buffer_probe_v1 tmp/journal.wasm 5 4096
```

The ABI version is 1. Fixtures use the zero-based order in `journal_rules.title_examples()`. A valid title returns 0, a blank title 1 and an unknown fixture 2. The linked test ran with Clang and LLD 23.1.5, Wasmtime 51.0.0 and WABT 1.0.42 on Linux.

## UTF-8 buffer contract

`journal_title_utf8_v1(pointer, length)` borrows a byte range in the current instance during one call. Length counts bytes. The probe rejects more than 1,024 bytes with code 4 before decoding. Malformed UTF-8 returns 3. This bound applies to this probe only.

Follow the [Blood Wasm ABI](https://github.com/anomalyco/blood/blob/v0.0.24/docs/guide/ffi.md#webassembly). Call `__wasm_call_ctors` once if exported. For a nonempty input, allocate with `blood_alloc(length, 16)`. Stop on zero. Copy the bytes to that valid range, call the export and release the same range with `blood_free(pointer, length)`. No pointer is retained. Pass `(0, 0)` for an empty input. A null pointer with a nonzero length violates the ABI and may trap.

The CLI checks the empty buffer directly. It then calls `journal_buffer_probe_v1(fixture, rounds)` to exercise nonempty buffers within one Wasm instance. Fixtures 0–6 cover empty input, whitespace, Café, a truncated sequence, an invalid byte, exactly 1,024 bytes of multibyte text and 1,025 ASCII bytes. The probe returns 2 for an unknown fixture or a round count outside 1–4,096. Every fixture runs 4,096 times with a 4 MiB linear memory limit and trapping enabled on failed growth.

One Linux run produced 23,902 bytes and took 22.35 ms for the first version call. The reported time includes launching Wasmtime, loading and instantiating the module, calling the export and process exit. It does not measure browser startup.

## Chromium host probe

**Direct Chromium startup is blocked.** On Linux with Chromium and ChromeDriver 159.0.8154.112, the browser fetched the linked module as `application/wasm` and rejected it as a module script. The console reported “Failed to load module script” and named the Wasm MIME type. The output next to the title field stayed empty after a space. An ordinary form submission reached the server successfully, including when WebDriver blocked the module request.

The [separate WebKitGTK probe](../../../tools/webkit/README.md) loads the
same module with a native Blood extension. It verifies real input events,
listener removal, output changes and ordinary form fallback in that host.
The table below applies to Chromium.

With the linker active and matching `chromium` and `chromedriver` on `PATH`, run this from `framework/`.

```sh
VAMP_TEST_WASM_BROWSER=1 blood test --engine native --show-output test/browser/wasm_host_tests.blood
```

The [probe](../../test/browser/wasm_host_tests.blood) builds the real module, starts a Blood loopback fixture and opens a temporary browser profile. A plain HTML module script references the Wasm file directly. WebDriver submits keystrokes and reads the feedback element. It never writes feedback. A recognized loader rejection counts as skipped only after the ordinary form works on both runs. Other failures remain test failures.

The fixture records only the page, module and form route IDs. Before the
first submit it saw one page and one module request. With the module
blocked it saw only the page request. Typing caused no form request in
either pass. Each click produced one successful submission. Blocking an
unrelated URL instead caused the probe to fail before the second submit.
The loader diagnostic must identify the same asset, error and MIME type
in a single console entry.

The H02 artifact exports pure validation functions and imports no DOM
operations. A browser that accepts the file still needs a Blood binding to
connect the input and output. If the loader error disappears without
working feedback, the probe fails and the host capabilities remain unknown.

| Operation | Observed result |
| --- | --- |
| Fetch the Wasm asset | Reached the browser with the correct MIME type |
| Start the module from HTML | Blocked by module script handling |
| Update a named output after a keystroke | No feedback before submit |
| Submit the ordinary HTML form | One submission per pass, with one module GET on the first pass and zero on the second |
| Attach or remove handlers, read or write the DOM from Blood | Unknown |
| Fetch and cancellation, HTML parsing and form interception from Blood | Unknown |
| Focus, history, scroll, page lifecycle and SSE from Blood | Unknown |

The [pinned Blood browser adapter](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/web/README.md) uses separate host scripts for startup, canvas rendering and input. It cannot establish this direct DOM path under the Blood-only constraint. Keep W02 navigation native and S07 browser streaming disabled until those capabilities have separate proofs. The [keyboard test](../../test/browser/README.md) covers native disclosure and focus separately.

## I01 · Independent title hints in stock Chromium

The [island probe](island/main.blood) loads a Blood 0.0.24 module through
the unmodified [Blood Web slots runtime](https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/js/blood-boot-slots-pure.min.js).
This is an optional external JavaScript dependency. Its [MIT license](https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/LICENSE)
requires keeping the notice with copies. The test reads a local file,
checks its SHA-256 digest and serves it unchanged on loopback. It never
downloads a script or adds a script to generated projects.

With the Wasm linker, Chromium and ChromeDriver available, run from
`framework/` against a checkout of Blood Web at that commit.

```sh
blood test probes/wasm/island/
VAMP_ISLAND_HOST=/absolute/path/to/blood-web/js/blood-boot-slots-pure.min.js \
  BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --show-output test/browser/island_host_tests.blood
```

On December 31, 2026 the [WebDriver test](../../test/browser/island_host_tests.blood)
passed on Linux x86-64 in stock Chromium and ChromeDriver 159.0.8154.112.
Two independent labelled forms shared one host request (18,468 bytes)
and one module request (24,930 bytes with `--opt z --lto full`). These
are uncompressed response body bytes, excluding headers and HTML.
Typing and three form removal and replacement cycles made no requests.
Each keystroke delivered one callback and the other input kept its identity.
Each of the four cases submitted once through native HTML, including
when ChromeDriver blocked the host, the module returned 404 or the
server supplied the incompatible v1 client. No test code injected events
through script or wrote feedback.

| Path exercised | Startup | Input, local output and removal |
| --- | --- | --- |
| Static starter from Vamp CLI 0.0.17 | A fresh `vamp new field_notes --static --wasm` and `vamp build --release` reached `data-vamp-wasm="ready"` in Chromium via `vamp preview`. Wasmtime returned 1 for the ABI version and 1 for `vamp_title_utf8_v1(0, 0)`. | Page-wide rule only. The loader binds no fields. |
| Direct module script | Chromium rejected the Wasm script as above. Both fallback submissions passed. | Unavailable |
| Dedicated Linux WebKitGTK | The separate [native extension test](../../../tools/webkit/README.md) passed. | Input, output and disconnect passed only in the dedicated host. |
| Slots host in ordinary Chromium | One module for two separate roots. | Independent input and hints, removal and recreation of the form inside one stable root. |
| Slots host in Firefox or ordinary WebKit | Untested | Untested |

The v1 title export accepts a borrowed pointer and length and returns a
decision. The slots host instead calls `bw_call` with an operation, handle,
root ID and borrowed input and output buffers allocated through Blood.
It retains the buffers across calls. The module keeps a small state handle
per root, validates the versioned name and event epoch, calls the journal
rule and writes a BWOP v4 response. No form values or buffers survive the
call. The host adopts the markup inside `data-bw-island` wrappers and
delegates input and click events. The module imports nothing.

The fixture uses same-origin script, module and form URLs, allows
`'wasm-unsafe-eval'` for compilation and requires no inline script.
It proves removal of a **form subtree**. The [packaged island starter](../../web/ISLANDS.md)
uses a different unmodified host for whole-root disposal, scheduling and
both release formats. Keep this opt-in probe out of application builds.
