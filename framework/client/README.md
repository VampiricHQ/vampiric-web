# Portable title validation

`vamp_client.main` is an H05 build prerequisite. It shares Journal’s H01
rule and requests no platform capabilities. [Visits](VISITS.md) and
[root-local behaviors](BEHAVIORS.md) require browser adapters. This
package alone leaves native browser behavior in place.

| Wasm export | Call |
| --- | --- |
| `vamp_client_abi_v1` | Takes no arguments and returns `1`. |
| `vamp_title_utf8_v1` | Borrows a pointer and byte count for one call. Returns `0` for valid, `1` for blank, `3` for malformed UTF-8 or `4` for more than 1,024 bytes. Length is checked first. |

Pass a valid buffer in the instance’s memory or `(0, 0)` for empty input.
The caller owns the buffer and frees it after the call. See `blood guide ffi`
for constructor and allocation rules. The module imports nothing. Blood also
exports `memory`, `__wasm_call_ctors`, `blood_alloc`, `blood_free` and
`__blood_last_trap_ptr`.

Run from `framework/` with Blood 0.0.24.

```sh
blood test client/
blood test --engine native test/client_boundary_tests.blood
VAMP_TEST_WASM=1 blood test --engine native test/client_boundary_tests.blood
```

To publish the client alongside Journal's CSS, see
[Package the Blood client](https://github.com/VampiricHQ/cli/blob/main/README.md#package-the-blood-client).
Keep the package files in sync with the capability-free declarations in
[the CLI's Wasm builder](https://github.com/VampiricHQ/cli/blob/main/wasm_build.blood).

The native tests cover the shared examples, UTF-8 errors and byte limits.
The boundary test copies production Blood sources into a temporary workspace
containing only `client` and `journal_rules`. Blood 0.0.24 can resolve sibling
namespaces in a larger workspace. Use the isolated build to enforce this
boundary. It must build cleanly before the test injects forbidden references
to the server, storage and CLI and attempts filesystem and environment access.

The opt-in test needs Clang with wasm32 support, `wasm-ld`, `wasm-objdump`
and `wasmtime`. It checks the linked module’s exact exports and absence of
imports, then invokes the version and empty-input calls in Wasmtime.
