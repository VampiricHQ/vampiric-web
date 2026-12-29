# Build and verify a Vampiric release

Use Linux x64, Blood 0.0.24, a compatible Clang toolchain, the checked-in lock
and the local Blood package store. Run these commands in this directory.

```sh
blood check
blood lint
blood test
blood run
blood run -- --verify tmp/vamp-0.0.1-linux-x64.tar
```

To choose another output directory, use `blood run -- --out DIRECTORY`.
The packer builds `vamp.main` with frozen dependencies, reads the CLI version
and checks the CLI, web and server package versions before publishing.
The archive contains `bin/vamp`, the matching `web/` and `server/` runtime
sources, the license, the CLI guide and a manifest. The executable embeds
the generator templates and offline recipe index. Keep the whole directory
together when moving the installation.

This directory is a launcher for [the shared Blood packer](../../framework/distribution/pack/main.blood).
You can also run it directly from `framework/` with
`blood run --frozen --slot pack-build vamp_pack.main -- --out tmp/releases`.
The packer and updater use [the same archive verifier](../../framework/distribution/archive.blood).

Verify a local build before extraction. Verification requires the precise
set of regular files, file order, modes, byte counts, SHA-256 digests and
manifest for this format. The manifest detects corruption. For a downloaded
archive, also compare its full SHA-256 digest to the matching asset on the
[official GitHub release](https://github.com/maplepreneur/vampiric-web/releases).
Each release tagged `vX.Y.Z` supplies `vamp-X.Y.Z-linux-x64.tar`. The online
updater performs both checks before installation.

```sh
installation=$(mktemp -d)
tar -xf tmp/vamp-0.0.1-linux-x64.tar -C "$installation"
"$installation/bin/vamp" version --json
"$installation/bin/vamp" docs scaffold
"$installation/bin/vamp" docs compatibility
```

The executable can move between directories on this host. Version and
documentation lookup work without launching Blood. Run
`"$installation/bin/vamp" new garden --full-stack --no-wasm` in the
destination parent to create an app with the bundled libraries.
Preparing the lock, checking, running tests and
building a release require Blood and its dependencies. Keep the compiler and
linker available to the child process. No shell configuration is changed.

From the framework workspace run the [archive tests](../../framework/distribution/archive_tests.blood)
and [independent installation test](../../framework/test/distribution_smoke_tests.blood).

```sh
blood test --engine native distribution
blood test --engine native --show-output test/distribution_smoke_tests.blood
```

It verifies the archive twice, rejects damaged bytes, moves the extracted
tree to a path containing a space and resolves the new executable first
on a temporary PATH. It creates a fresh app, checks it, runs its tests and
builds a release. A library version mismatch must then make `vamp doctor`
identify the exact manifest. The test cleans up its own temporary files.
