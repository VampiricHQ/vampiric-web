# Automatic enhancement and Wasm islands

## New projects with Web and CLI 0.0.19

Use [Vamp CLI 0.0.19](https://vampiric.dev/cli/#install)
and Blood 0.0.24. Choose **Automatic** in the wizard, accept the defaults
with `vamp new journal --yes`, or omit the frontend flag on `--static` or
`--full-stack`. JSON APIs have no browser layer. Existing projects keep
their previous behavior.

| What the page renders | What the browser loads |
| --- | --- |
| Plain markup, links or ordinary forms | No enhancement script or Wasm |
| Toggle or copy buttons | One 2,155-byte Blood Web tap script, shared by all the buttons |
| Blood components | One DOM host plus each required Wasm group on its schedule |
| Both kinds of control | Both scripts once, plus the scheduled groups |

The default Hemocortex blog adds **Archive details** to `/posts/`.
The story list and details are visible without scripting. The home page
and individual articles need neither script. Edit `archive_tools` in
`app/pages/publication.blood`. Use `--static --hemocortex --islands`
to add the reading goal example. For a server with the fixed-page examples,
choose `--full-stack --hemocortex --islands`.

Use one collector for a whole page. For example, keep the text available
to readers even when clipboard access is unavailable.

```blood
let page = vamp_web.IslandPage.new()
let toggle = vamp_web.IslandPage.toggle(mut page, "details", "Show or hide details")?
let copy = vamp_web.IslandPage.copy_text(mut page, "North pier", "Copy place")?
let host = page.host()?
html.strict"""
    $toggle<p id="details">North pier</p>$copy$host
    """?
```

Give each toggle a unique, initially visible target. Place the value of
`page.host()?` once, after all controls. Use `IslandPage.at(site)` when
serving under a path prefix. The build can stage assets for other routes
without causing a browser request from this page.

## Build the island examples

Plain pages and tap buttons need no Wasm toolchain. To compile Blood
components use a Wasm linker and WABT's `wasm-validate`. The 0.0.19 CLI
bundles both pinned hosts and their license. **Only the 0.0.18 CLI requires
a separate checkout.** For that version set `VAMP_BLOOD_WEB` to a local
[Blood Web checkout at 6c5bf35](https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa).
The builder verifies the SHA-256 of the unmodified
[DOM host](https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/js/blood-dom.min.js)
and [MIT license](https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/LICENSE).
It ships both files. Keep the license with redistributions. All application
logic, generated declarations and tests are Blood.

Try the same application in both modes.

```sh
vamp new soundings --static --islands
cd soundings
blood test test/archive_filter_tests.blood test/compact_tests.blood
vamp build --release
vamp preview
```

Visit `/archive`, then try `/browse`, `/search` and `/compare`. These
links work in both modes. Static preview redirects to the directory URL
with a trailing slash. The generated server registers each route without
the slash and returns 404 for `/archive/`.

Stop the preview before changing builds. To start with a server, use
`--full-stack --islands` in place of `--static --islands`. To switch a
disposable static project to a server, move `config/static.blood` outside
the project and run `vamp build --release` again. Use the reported binary
and public files together. An unpackaged development server without
`public/assets/islands.json` renders the native controls.

The ordinary HTML starter needs neither a Wasm linker nor a host.
Existing `--wasm` projects keep the v1 title module and loader.
Choose just one of `--islands`, `--no-wasm`, `--preact` or `--wasm`.
The 0.0.18 island starter supports fixed pages without Hemocortex.

## Change an interaction

1. Declare a component in `app/interactions/NAME.blood`. Put the literal
   name, group, view, source, output, event and version in `NAME_island`.
   Define `NAME_component` with a pure initializer, handler and typed view.
   The generator shows both an input and a click handler.
2. Keep the focused test in `test/NAME_tests.blood`. With the
   `// vamp:automatic v1` marker in `config/interactions.blood`, the CLI
   discovers each file with a matching `priv fn NAME_island()` declaration.
   Existing explicit entries take precedence. Without the marker add one
   keyed entry to the islands block. Keep the editor behavior block intact.
   Inspection reads these declarations without running the application.
3. In the owning page create a single `vamp_web.IslandPage`. Pass a
   different instance key to each `IslandPage.render` call. Reusing
   local target names across forms is safe. The renderer creates the
   label, local control, live output and ordinary GET form. It accepts no
   nested HTML. Render `page.host()?` once after collecting the forms.
4. Use `page.references()` for the [publication report](publishing.blood).
   `IslandPage.at(site)` uses a validated `SiteMount` for host, module and
   form URLs. Continue to use `site.url` for the surrounding layout and links.

[The input contract](island.blood) allows a single-line UTF-8 text value up to
1,024 bytes or a boolean. Keep secrets, sessions and private models out
of these public fields. The server and module initialize from the same
canonical v1 envelope. Unknown fields, stale versions, invalid target keys,
duplicate keys and mismatched event types fail locally. The pure adapter
supports other private state types. The first browser adapter uses
`IslandComponent<IslandValue>` and updates a text hint of at most 2,048
bytes and a button's pressed state.

The CLI stages only the registered sources for each group and the two
portable framework files. A fresh package has no capabilities. The CLI
checks all staged definitions, validates compiled Wasm, rejects imports
and start functions, checks exact typed exports and fingerprints the
bytes. `islands.json` is separate from the generic asset allowlist.
The server verifies file digests before serving them. Missing modules
leave sibling modules available. Missing or changed host bytes leave
the HTML intact. Restrictive sites must allow same-origin script and
fetch URLs and `'wasm-unsafe-eval'` for compilation.

## Choose a schedule

| Schedule | Trigger | Fallback and scope |
| --- | --- | --- |
| `.Immediate` | Start after parsing | Default. Keeps focus, selection and typed text in existing controls. |
| `.Visible` | Intersection within the host's 200 px margin | Falls back to immediate without IntersectionObserver. A closed disclosure keeps the filter hidden. |
| `.Idle` | requestIdleCallback | The host uses a timer when the API is absent. |
| `.Interaction` | First click, including keyboard activation | Click handlers only. The host can fetch on pointer entry. An input registration rejects this schedule. |
| `.Explicit` | Another button's typed `activate` target | The name and instance key must match. A page with no declared trigger fails before emitting the host. |

There are no module preload links. The host shares compilation by URL,
keeps separate state handles and observes removal and replacement of roots.
All submit buttons sit outside the captured controls. The toggle uses
a separate button for the local action. Keyboard submission remains
native. The host preserves text entered before adoption
and sends the full value on the next input. It cannot replay a keystroke
that preceded attachment. Unavailable enhancement leaves the list and
links visible. An unresolved download can delay the optional toggle.
Use the ordinary link or submit for navigation.

The fixed-page `--static --islands` starter writes `tmp/static-report.json` outside public output. It
shows each page's source, references and reasons, eager and deferred
response body bytes. A digest shared by eager and deferred instances counts
once as eager. Set `PAGE_BUDGET` to `.Some(bytes)` in `config/static.blood`
to reject an oversized eager payload before publishing. This byte budget
does not estimate compression, browser CPU time or actual cache hits.

## Edit a record

The [inline editor](../probes/wasm/edit/main.blood) is a separate example.
It starts with a server-rendered, revision-checked form. The test generates
an owned Note, its HTML actions and its JSON controller. The [test-only
adapter](../test/fixtures/publication/editor.blood.in) reads through the
same owner policy and sends writes to the generated controller. Keep its
deterministic sign-in and response-loss switch out of an application.

[IslandEditor](../client/island_action.blood) holds the authorized ID,
title, body and lock version. The form retains the unsaved input and the
token. On a stale revision or missing acknowledgement the editor reads the
current title and asks the author to review it. **Keep my edit** accepts
the displayed revision. Only a new **Save** sends another write. Lost
access clears the projection. A rejected title stays in the input and
receives focus. If Wasm fails to load, the original form still submits.

The standalone browser test reads the pinned host checkout directly. From `framework/` with Vamp CLI 0.0.19, run

```sh
blood test client/island_action_tests.blood
VAMP_CLI=/absolute/path/to/vamp VAMP_BLOOD_WEB=/absolute/path/to/blood-web BLOOD_NO_VERDICT_CACHE=1 blood test --engine native test/browser/island_action_tests.blood
```

## Share a read across a layout and two islands

The [navigation fixture](../probes/http_bench/navigation.blood) constructs
one [RequestLoader](island.blood) inside each render. The layout, reader
and revision badge ask for the same typed note ID, viewer and locale.
The first lookup runs the query. A repeated lookup in that response
returns its projection or the same denial. Obtain the viewer from the
authenticated request and keep the loader local to that response.

The query picks the ID, title, body and lock version from the authorized
row. Only these four fields go into each escaped `data-bw-state` attribute.
The [Blood module](../probes/wasm/navigation/main.blood) validates the
projection, removes the consumed attributes and activates both roots
without another read. The badge retains only the revision.

The [reader](../client/island_visit.blood) can prefetch one public note
on keyboard focus. The route declares a maximum response size. Reserve
that many bytes from the page budget before issuing a GET and enforce the
same limit on the server. The fixture reserves 128 bytes and sends a
67-byte JSON body. The budget covers representation bytes and excludes
transport headers, scripts and user-initiated navigation. The server
checks the public route allowlist independently.

On use, send a new GET with the candidate revision in `If-None-Match`.
Recheck access and publication before comparing the revision. A 304
confirms the candidate. A 200 supplies a fresh projection. A denial or
invalid reply clears the reader. Superseding a read aborts its fetch,
and obsolete request numbers cannot install a late response. Changing
accounts clears the reader and badge before the browser submits the
ordinary form once. No navigation operation replays a mutation.

To run the [browser test](../test/browser/navigation_data_tests.blood)
from `framework/`, use matching Chromium and ChromeDriver and set
`VAMP_BLOOD_WEB` to the [pinned checkout](#build-the-island-examples).

```sh
blood test --frozen --engine native web/island_tests.blood client/island_action_tests.blood client/island_visit_tests.blood
BLOOD_NO_VERDICT_CACHE=1 blood test --frozen --engine native --show-output test/browser/navigation_data_tests.blood
```

The fixture uses loopback-only test memberships and deterministic data.
Its controls and counters stay out of generated applications. With the
module blocked, the same links and form work through ordinary HTML.

## Reproduce

Run from `framework/`. The native tests use a disposable generated
application, a fresh profile and matching stock Chromium and ChromeDriver.
Each test can generate its own pair of releases. For a repeat run against
a prepared disposable `soundings` project with both outputs, also set
`VAMP_ISLAND_PROJECT` and `VAMP_ISLAND_RELEASE` to the absolute project
directory and unpacked server release directory.

The mount test uses a second, disposable static preview under `/notes/`.
It stages a copy of the archive with prefixed links plus a separate
Blood module that traps on startup. This checks the host's diagnostic
and the other roots in isolation. Neither release contains the broken
entry point. The renderer tests exercise `IslandPage.at` directly.

```sh
blood test web/island_tests.blood web/island_runtime_tests.blood browser/island_measurement_tests.blood
export VAMP_ISLAND_CLI=/absolute/path/to/vamp
BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --show-output test/browser/island_mount_tests.blood
BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --show-output test/browser/island_loading_tests.blood
```

The [earlier slots experiment](../probes/wasm/README.md) uses BWOP v4
and a smaller host. The packaged adapter uses BWOP v1 and a different
external host to obtain root removal and scheduling. The module entry
points are `bw_open_entry`, `bw_mount`, `bw_resume`, `bw_event` and
`bw_close`. The ABI also permits a typed `bw_notify` for asynchronous
work. Firefox and ordinary WebKit have not been verified.

## Observed in Chromium

One local run on Linux x86-64 with Chromium and ChromeDriver
159.0.8154.112 and the 0.0.18 development builds used the same app and
the same module digests in both releases. The uncompressed host body
was 41,106 bytes, the filter 90,908 bytes and the summary 83,655 bytes.
Two filters shared a single transfer. ChromeDriver reported the following
encoded network bytes for the host and modules, including response
overhead. The first number is the cold load and the second is a repeat
navigation with the browser cache intact.

| Page | Initial modules | Modules after action | Static preview bytes | Server bytes | Static ms | Server ms |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| Article | None | None | 0 / 0 | 0 / 0 | 1,045 / 110 | 633 / 271 |
| Native disclosure | None | None | 0 / 0 | 0 / 0 | 386 / 670 | 340 / 291 |
| Archive | Filter and summary | None | 216,498 / 216,498 | 216,827 / 0 | 832 / 1,283 | 672 / 435 |
| Search | Idle summary | Visible filter | 216,498 / 216,498 | 216,827 / 0 | 1,169 / 1,419 | 605 / 604 |
| Compare | None | Button, then filter | 216,498 / 216,498 | 216,827 / 0 | 526 / 1,743 | 801 / 554 |

The totals include deferred transfers. On the cold server visit to
`/compare`, only the 41,490-byte host arrived before keyboard activation.
The 175,337 Wasm bytes arrived later. On `/search`, the filter's 91,295
bytes arrived only after opening the disclosure. Preview sends
`no-store`, while the packaged server allows caching fingerprinted files.
HTML and CSS are separate fields in the test output.

The elapsed time runs from driver navigation to finding the heading,
opening the native disclosure or reading the result after typing
`about`. These are different journeys and include WebDriver overhead.
Other builds ran concurrently. An earlier run with the same asset
digests but different button markup used the same network bytes for
the host and modules and took 144 / 111 ms for the server archive.
These timings cannot establish a speed advantage. The [loading test](../test/browser/island_loading_tests.blood)
checks the number and timing of asset requests independently of these
local timings.
