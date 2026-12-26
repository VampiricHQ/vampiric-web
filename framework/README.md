# Vampiric Web for Blood

Use Blood 0.0.24 and Clang 16 or later. Work from this directory. The workspace pin and package lock travel with the checkout.

- `web/` provides the framework library `vamp_web`. Its version is shared by the executables.
- `test/` provides `vamp_test`, an independent harness with fictional Night Journal fixtures. It never imports the application.

Run `blood check`, `blood lint`, `blood test --list` and `blood test`. Use `blood test --engine native` for native coverage.

## Run the executables

```sh
mkdir -p tmp/bin
blood build vamp.main -o tmp/bin/vamp
blood build journal.main -o ./journal-app
./tmp/bin/vamp
./journal-app
```

Both smoke commands print their name and the framework version. The journal does not open a port yet. Remove the two binaries after testing. Their paths are ignored.
