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
VAMP_TEST_WASM=1 blood test --engine native test/wasm_parity_tests.blood
```

The second test skips without the flag. With the flag it requires all tools, builds a fresh temporary module, checks the exact exports and rejects imports. It compares each Wasm result with the native rule. A missing export, a trap or a version other than 1 fails the test.

For manual inspection, run the following from the same directory.

```sh
mkdir -p tmp
blood build journal_wasm.root --target wasm32-unknown-unknown --emit cdylib -o tmp/journal.wasm
wasm-objdump -x tmp/journal.wasm
wasmtime run --invoke journal_version tmp/journal.wasm
wasmtime run --invoke journal_title_fixture_v1 tmp/journal.wasm 3
```

The ABI version is 1. Fixtures use the zero-based order in `journal_rules.title_examples()`. A valid title returns 0, a blank title 1 and an unknown fixture 2. The linked test ran with Clang and LLD 23.1.5, Wasmtime 51.0.0 and WABT 1.0.42 on Linux.
