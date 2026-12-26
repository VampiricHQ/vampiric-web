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

## Reader and editor operations

[Post](app/models/post.blood) holds the row. A `Draft` accepts only title and body. Saving with `save_draft(.None, draft)` creates a private post. Saving with `save_draft(.Some(id), draft)` returns an existing post to drafts. A blank title raises `DraftError.BlankTitle` before a write. Use `publish_post(id)` or `withdraw_post(id)` for explicit visibility changes.

Use `visible_posts(.None)` for the reader list and `visible_posts(.Some(id))` for one reader lookup. Both exclude drafts. A hidden post and an unknown ID produce the same empty result. Only the editor uses `post_for_editor(id)`. It and the single-record writes report `sql.Error.NotFound` for an unknown ID.

Run `blood test journal/test/post_model_tests.blood` from `framework/` to check both query shapes, edit validation, publication changes and rollback.
