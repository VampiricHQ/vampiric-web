# Keep a public filter while editing

Vamp CLI can update one existing Chromium session after an
application restart. It still waits for a successful server build and
readiness announcement. Without a session, the ordinary restart loop
works as before.

## Try it locally

Use a disposable ChromeDriver session with scripts enabled. Point
`VAMP_DEV_SESSION` at that session, on the same machine as the CLI.
Choose a fixed port. Use Vamp CLI 0.0.19 with Blood 0.0.30. For registered
islands, install `wasm-validate` and `wasm-ld`. The CLI bundles the Blood
Web DOM host and license. If you set `VAMP_BLOOD_WEB`, the CLI verifies
that your copy matches the bundled files.

```sh
export VAMP_DEV_SESSION="http://127.0.0.1:9515/session/$session_id"
vamp dev --port 3000
```

In that session, open `http://127.0.0.1:3000/`. The URL must match
exactly. A different page, query string, scheme, hostname or port
disables the update. ChromeDriver must be listening on IPv4 loopback
and use a 32-character lowercase hexadecimal session ID.

* **Styles** — Include one local stylesheet link under `/assets/`.
  A CSS edit replaces its URL on the existing page. Focus stays put.
* **One public filter** — Register the component in
  `config/interactions.blood` and edit `app/interactions/NAME.blood`.
  Use an immediate input binding named `query`, with the ordinary typed
  GET form in the public home page and a document title. Opt in at
  the call to [IslandPage.render](../web/island_view.blood) by passing
  the key `"public_filter_v1"` and initial value `.Text("")`. This key
  is reserved for non-sensitive public search text. The page includes
  the usual `page.host()`. Only a focused field with at most 128 printable
  ASCII bytes is eligible. The CLI publishes checked, fingerprinted
  modules under `public/assets/` and switches the manifest last.
* **Other edits** — Shared types, server code, mixed changes, a different
  control or an incompatible public input cause a refresh prompt. Save
  unsaved work before refreshing. Compiler errors leave the running
  process in place and identify the source to repair.

The [adapter](dev_reload.blood) requests the anonymous home page. The
replacement must use a new local Wasm digest and the same versioned
public input. The old root stays mounted while the new one starts.
The adapter checks focus and the current value again before transferring
the text, then removes the old root. It keeps no value across calls.
There is no replay after navigation or sign-out, no new client script,
and no development route on the app server. ChromeDriver is a local
development dependency. This path does not handle arbitrary forms,
off-origin pages, other browsers, or authenticated application state.

## Verify

Run from `framework/` with Chromium and its matching driver available.
The standalone browser test starts its own session and reads the host
from [a pinned Blood Web checkout](https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa).

```sh
blood test --frozen browser/dev_reload_tests.blood
VAMP_BLOOD_WEB=/path/to/blood-web blood test --frozen --engine native --show-output test/browser/island_reload_tests.blood
VAMP_CLI=/path/to/vamp blood test --frozen --engine native test/release_smoke_tests.blood
```

One shared-host run of the [Chromium test](../test/browser/island_reload_tests.blood)
measured 86 ms from a stylesheet write to the computed style and 1,323 ms
from repairing a Blood source file through Wasm compilation to the new
label and output. The old module handled input during the compiler error.
The new one restored four bytes and counted exactly one additional event
on the next key. Both an incompatible field and a shared contract change
left the edited value in place. Navigation to a signed-out path suppressed
further updates. These timings cover the typed fixture and its loopback
server. They exclude CLI polling, native recompilation and server restart.
The CLI tests separately check classification and manifest conflicts.
The [release smoke test](../test/release_smoke_tests.blood) checks a
relocated bundle and requests the absent development routes.
The [island browser test](../test/browser/island_mount_tests.blood)
also checks the static and server manifests, HTML and responses for
development artifacts. Set `VAMP_ISLAND_CLI` to the matching executable
and run that test with the native engine to build both variants.

## Reproduce a full restart

The separate watcher smoke run used a disposable copy of the generated
`soundings` island example, with the static exporter removed for server
delivery. In `config/routes.blood`, select the existing `archive_page`
handler for the site page whose path is `/`. In `app/pages/archive.blood`,
change that page's first filter key from `primary` to `public_filter_v1`.
Prepare the development SQLite database, start the CLI as above and type
`tide` into the first filter. In `app/interactions/archive_filter.blood`,
change the label and the first article title, leaving `tide` in the title.
Check that both changes appear and the field still reads `tide`. Add
a public type in `shared/public.blood` and check the refresh prompt and
the same unsaved query.

On this shared host, the matching 0.0.18 development CLI took 44.442 s
to announce initial readiness. The interaction edit took **50.365 s**
to become visible, including the watcher, native rebuild, two registered
Wasm modules and process restart. The refreshed filter retained all four
characters. The shared type edit prompted a refresh and left the field
untouched. These are single observations. The shorter Chromium fixture
timings above omit the full server build.
