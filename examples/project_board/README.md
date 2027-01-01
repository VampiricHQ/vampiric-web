# Trail crew

Ari and Bea share a board for a volunteer trail crew. Both open the same task at revision 1. Ari saves **Print trail map** while Bea is writing **Print trail map & signs**. Bea can see the committed revision and her original draft together. Only **Reapply my draft** submits that draft against the revision she reviewed. A third intervening edit would cause another conflict.

## Run the trial

Use Blood 0.0.30, Vamp CLI 0.0.19, matching Chromium and ChromeDriver executables and the [pinned Blood Web host](../../framework/web/ISLANDS.md#build-the-island-examples). Set `VAMP_CLI` to the CLI executable and `VAMP_BLOOD_WEB` to the Blood Web checkout. Run this from `framework/`.

```text
VAMP_TEST_BROWSER=1 blood test --engine native --frozen test/browser/project_board_tests.blood
```

The [trial](../../framework/test/browser/project_board_tests.blood) starts with a fresh `vamp new project_board --no-seo --local` project, passing the absolute path of `framework/web`. Its `install_board` function copies this overlay, adds the [presence extension](../../extensions/vamp_presence/README.md), Web client, journal rules and DOM frame packages under `vendor/`, registers the migrations and seeds and wires the loopback listener into the generated entry point. No additional grants are needed.

`board_release` locks the workspace offline, runs the [app test](test/board_tests.blood), builds the editor for Wasm and runs `vamp build --release`. It adds the editor and digest-checked host as a separate `board/` directory beside the CLI release contents, then moves the package. The trial prepares and seeds SQLite with the moved binary and starts `bin/project_board board DATABASE` with no developer tools on its path.

The example uses a dedicated HTTP exchange so it can stream the first page and cancel the summary on disconnect. The generated `server` command and `vamp context --route` inspect a separate route table. Follow `BoardServer.routes` in [config/board.blood](config/board.blood) for this listener.

## Follow the request

- The [listener](config/board.blood) serves the task list immediately. A bounded worker sends the summary after a second membership check. The trial holds this read until Chromium displays both the first card and the loading message.
- The [page](app/pages/board.blood) links to a complete HTML detail document. The [Blood editor](clients/board/main.blood) uses Web’s board navigation to open the task in place, keeping the server URL. Another profile reloads that address with scripts disabled.
- Each [action](app/actions/board.blood) looks up a hashed session handle and checks the tenant policy. The [SQLite update](app/data/board.blood) checks both membership and the expected revision. The server accepts only a title, revision and form token. The client never submits a tenant, actor or room.
- During a network break, the client hides its stale view. Removing Bea’s membership also removes her from Ari’s next roster. When Bea reconnects, the client discards the board and editor state. The trial verifies that the list, detail, heartbeat and write all deny her old session.

This local example uses two fictional accounts with one session and tab each. The trial provisions random cookies and form tokens directly, without a public login route. Presence and polling run in one process. SQLite stores the cards and memberships. Character-level merging, production sign-in, cross-process fanout and a reusable CLI recipe are outside this trial.
