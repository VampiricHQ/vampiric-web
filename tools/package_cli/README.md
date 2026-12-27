# Build a local vamp distribution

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
The archive contains `bin/vamp`, the license, CLI guide and a manifest.
The executable embeds its generator templates and offline recipe index.

Verify a local build before extraction. Verification requires the precise
set of regular files, file order, modes, byte counts, SHA-256 digests and
manifest for this format. It detects corruption. It cannot authenticate an
archive from someone else. Use a new directory and keep the archive local.

```sh
installation=$(mktemp -d)
tar -xf tmp/vamp-0.0.1-linux-x64.tar -C "$installation"
"$installation/bin/vamp" version --json
"$installation/bin/vamp" docs scaffold
"$installation/bin/vamp" docs compatibility
```

The executable can move between directories on this host. Version and
documentation lookup work without launching Blood. To create a project, run
`vamp new garden --local /absolute/path/to/framework/web` from the destination
parent. Use the matching `framework/server` beside that path. The CLI copies
both packages into the app. Preparing the lock, checking, running tests and
building a release require Blood and its dependencies. Keep the compiler and
linker available to the child process. No shell configuration is changed.

From the framework workspace run the [independent installation test](../../framework/test/distribution_smoke_tests.blood).

```sh
blood test --engine native --show-output test/distribution_smoke_tests.blood
```

It verifies the archive twice, rejects damaged bytes, moves the extracted
tree to a path containing a space and resolves the new executable first
on a temporary PATH. It creates a fresh app, checks it, runs its tests and
builds a release. A library version mismatch must then make `vamp doctor`
identify the exact manifest. The test cleans up its own temporary files.
