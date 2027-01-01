# Knowledge desk

Two teams have a procedure called **Arrival**. Asking “Where do visitors check in?” returns the cedar gate and revision 3 for one team, the birch lodge and revision 7 for the other. The same actor and procedure numbers occur on both teams. Only a server-side session selects the team.

## Run the trial

Use Blood 0.0.30 and Vamp CLI 0.0.19. From `framework/`, set `VAMP_CLI` to the absolute path of the CLI binary if the default installation differs. The package cache must contain the Git dependencies pinned by [search](../../extensions/vamp_search/package.lock) and [retrieval](../../extensions/vamp_retrieval/package.lock). Running `blood test --frozen` in each package primes a new cache.

```text
blood test --engine native --frozen test/knowledge_desk_tests.blood
```

The [test](../../framework/test/knowledge_desk_tests.blood) generates a new SQLite server outside Web with `vamp new knowledge_desk --no-seo --local` and the absolute path of `framework/web`. Its `install_desk` function contains the complete installation steps. It copies these files, adds the two production packages as local workspace members under `vendor/`, registers routes and migrations, and connects the seed function. It then locks dependencies offline, tests the generated app and runs `vamp build --release`.

The test moves the release, prepares and seeds a disposable database, provisions two random session cookies and starts the server on loopback with no developer tools on its path. It sends real form submissions and follows the links in the responses. No fixed login or public route grants access.

## What to edit

- [Reader query](app/data/procedure.blood) checks the session, team, actor and current read grant for every lookup. [Search](../../extensions/vamp_search/README.md) selects at most one hit from those rows.
- [Answer handling](app/data/answer.blood) passes that revision to [retrieval](../../extensions/vamp_retrieval/README.md). The deterministic local model can only quote the supplied excerpt. It has no database, network or tool capability.
- [Routes](config/routes/questions.blood) expose the form at `/desk`, submission at `/questions`, history at `/history` and revision-specific source pages. [Actions](app/actions/questions.blood) bind only the question. [Pages](app/pages/questions.blood) escape answer text and build links from approved sources.

The test holds the third response after recording its input. A separate database connection revokes the reader's grant and releases the hold. The delayed answer must disappear. Reopening history hides the earlier turn, its citation returns 404, and asking again produces an explicit unanswered message without another model call. The other team keeps access.

This is a local fixture with fictional data. For inspection, SQLite retains the latest prompt per reader and the completed turns until teardown. A real app needs its own authenticated sessions, retention policy and model adapter. This example does not contact a hosted provider or register a reusable CLI recipe.
