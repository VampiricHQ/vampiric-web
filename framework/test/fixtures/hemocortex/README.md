# Hemocortex provider contract

Run from `framework/` with Blood 0.0.24. The ordinary workspace has no
Hemocortex dependency. The live test creates a separate full-stack app
with `vamp new trial --full-stack --no-wasm --hemocortex`. Only that
temporary app needs access to the pinned Git packages.

Build `demo_db.main` from the adapter checkout matching the CLI catalog.
The initial fixture uses [adapter 80f44d0](https://github.com/maplepreneur/vamp_hemocortex/tree/80f44d0c6e953e8eaf6f032cc5328f6141d9adb7)
and [engine 860d7cd](https://github.com/maplepreneur/hemocortex/tree/860d7cdb43cec4db24e9a4a384fb1182da647bab).

```sh
blood test --engine native --frozen web/database_tests.blood journal/test/query_tests.blood journal/test/transaction_tests.blood
VAMP_TEST_HEMOCORTEX_SERVER=/absolute/path/to/demo_db blood test --engine native --frozen test/hemocortex_tests.blood
```

With the variable unset, only the verdict check runs and the live case
skips. A configured run requires all four child cases to execute and pass.
The test starts its own loopback servers with assigned ports. Never pass
an existing server address or a database filename.

Each transport has two stores. The first runs the same adapter assertions
as SQLite and PostgreSQL and reopens the connection after a failed inner
write and a committed outer write. The second uses the generated Post
model, one public reader predicate and the journal event recorder.
It checks title ties, withdrawal, nested transactions, notifications
and visibility after reconnecting. PostgreSQL has its own opt-in suite.

At the revisions above, Blood 0.0.24 passed both native harness tests
with the server configured. The live case required four executed, four
passed and zero skipped or refused generated tests. With the server unset,
the combined workspace run of this file, the SQLite adapter, and journal
query and transaction tests passed 11 and skipped the one opt-in case.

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
