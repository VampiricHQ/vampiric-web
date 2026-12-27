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
