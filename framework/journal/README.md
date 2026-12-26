# Night Journal

The journal keeps its own schema in [db/migrate/](db/migrate/) and registers each version in [db/migrations.blood](db/migrations.blood). Leave applied migrations intact. Add the next version to change the schema.

Run the checks from `framework/`.

```sh
blood check
blood lint
blood test journal/test/migrations_tests.blood
blood test
```

Each test gets a fixed UTC clock and a fresh in-memory SQLite database. The migration suite applies the registry twice, checks that new posts default to private and rejects an invalid publication flag. No database file or listener is needed.
