# Hemocortex provider contract

Run from `framework/` with Blood 0.0.24. The ordinary workspace has no
Hemocortex dependency. The opt-in tests create temporary full-stack apps
with `vamp new trial --full-stack --no-wasm --hemocortex`. Each app needs
the pinned Git packages available when the CLI locks its dependencies.

To exercise jobs on a disposable embedded journal without running a
standalone server, use

```sh
VAMP_TEST_HEMOCORTEX_EMBEDDED=1 BLOOD_NO_VERDICT_CACHE=1 \
  blood test --engine native --frozen test/hemocortex_tests.blood
```

The [queue fixture](jobs.blood.in) generates a Post scaffold, job and
schedule. It checks lease expiry, parking, retry, coalesced ticks and
completed effects across reopen. The default worker unit tests exercise
the claim logic without fetching the adapter.

Build `demo_db.main` from the adapter checkout matching the CLI catalog.
The initial fixture uses [adapter 80f44d0](https://github.com/VampiricHQ/vamp_hemocortex/tree/80f44d0c6e953e8eaf6f032cc5328f6141d9adb7)
and [engine 860d7cd](https://github.com/VampiricHQ/hemocortex/tree/860d7cdb43cec4db24e9a4a384fb1182da647bab).

```sh
blood test --engine native --frozen web/database_tests.blood journal/test/query_tests.blood journal/test/transaction_tests.blood
VAMP_TEST_HEMOCORTEX_SERVER=/absolute/path/to/demo_db BLOOD_NO_VERDICT_CACHE=1 \
  blood test --engine native --frozen test/hemocortex_tests.blood
```

With neither variable set, only the verdict check runs. Setting the server
path enables both generated tests. The transport test requires all four
child cases to execute and pass.
The test starts its own loopback servers with assigned ports. Never pass
an existing server address or a database filename.

Each transport has two stores. The first runs the same adapter assertions
as SQLite and PostgreSQL and reopens the connection after a failed inner
write and a committed outer write. The second uses the generated Post
model, one public reader predicate and the journal event recorder.
It checks title ties, withdrawal, nested transactions, notifications
and visibility after reconnecting. PostgreSQL has its own opt-in suite.

At the revisions above, the transport test passed all four generated
contract cases with Blood 0.0.24 and the server configured.

For the combined contract run, add PostgreSQL's `initdb`, `pg_ctl` and
`createdb` to PATH. The PostgreSQL test owns a fresh cluster and port.

```sh
VAMP_TEST_PG=1 VAMP_TEST_HEMOCORTEX_SERVER=/absolute/path/to/hc_server \
  BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --frozen \
  web/database_pg_tests.blood web/database_tests.blood \
  journal/test/query_tests.blood journal/test/transaction_tests.blood \
  test/hemocortex_tests.blood
```

On Linux with PostgreSQL 18.7 and the revisions above, the combined run
passed 13 of 13 tests with zero skips and zero refusals. These tests cover
reconnecting after rollback. Process interruption is covered in the engine
repository's separate recovery suite.
