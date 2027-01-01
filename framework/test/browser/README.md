# Night Journal browser tests

For Nightwire, Coven and Fangmates see the separate [two-reader live demo tests](../../live/README.md#run-the-two-reader-tests).

For the fixed page starter, see the [island mount and loading tests](../../web/ISLANDS.md#reproduce).
The [slots host probe](../../probes/wasm/README.md#i01--independent-title-hints-in-stock-chromium)
is a separate experiment.

Run this opt-in test from `framework/` with matching `chromium` and `chromedriver` executables on `PATH`.

```sh
VAMP_TEST_BROWSER=1 blood test --engine native test/browser/keyboard_tests.blood
```

Without the flag, Blood reports the browser test as skipped. With the flag, missing browser tools fail the test. Use a short temporary directory on Linux if Chromium reports that its socket path is too long.

The test builds its own journal binary, migrates a fresh database and starts a local editor and ChromeDriver on OS-assigned loopback ports. It creates a disposable headless profile with scripts disabled. In light and dark modes it closes and reopens the form with Enter and Space, submits a blank title and checks that the open form focuses the invalid field. This tests the HTML fallback. It does not prove Wasm can access the DOM.

Verified on Linux with Chromium and ChromeDriver 159.0.8154.112.

The [WebKitGTK probe](../../../tools/webkit/README.md) builds a separate
Blood host on Linux x86-64. It exercises actual Wasm title validation and
listener removal without adding browser scripts. Follow its setup guide
before enabling `VAMP_TEST_WEBKIT=1`.

The [SQLite worker test](../../../tools/webkit/README.md#test-sqlite-in-a-dedicated-worker)
uses the same WebKit host with a disposable storage profile. Set
`VAMP_SQLITE_WASM` to the pinned upstream asset directory. This test
reports the live database VFS separately from storage for an exported
checkpoint. The [Chromium reader check](../../probes/replica/README.md#browser-capability-boundary)
covers the ordinary application's in-memory fallback.

The [packaged client test](packaged_client_tests.blood) drives the real
Journal server with three asset configurations. See the [host setup and
command](../../../tools/webkit/README.md#test-the-packaged-client).

The separate [Wasm host probe](../../probes/wasm/README.md#chromium-host-probe) tests pre-submit feedback with scripts enabled. It reports a blocked browser capability as skipped.

The keyboard suite also verifies reader refresh with scripts disabled. It opens the draft-only list, publishes from a separate Blood client, clicks **Refresh** and follows the new post link. After withdrawal, the detail page's **Refresh** link must replace the old article with the missing-page heading. This passed on Chromium and ChromeDriver 159.0.8154.112. The dedicated [WebKitGTK trial](../../../tools/webkit/README.md#test-live-reader-updates) checks automatic refresh and reconnect in two real sessions.

The same session saves a draft via an ordinary form, follows the redirect to
edit, rejects a blank edit and checks that the body survives and title takes
focus. It follows the reader link, uses browser back and forward, and checks
the correction link, associated labels and control bounds at 390 and 1024
pixel viewport widths.

## Generated interactive Journal

The [three-mode test](interactive_journal_tests.blood) creates a fresh
app, compares its author and readers with and without enhancement, and
exercises recovery. Use the [setup and measured run](../../../bench/http/interactive-journal.md)
for the environment flags. An ordinary Chromium system run covers the
HTML path. The optional live checks require the Linux WebKitGTK host.
Request counts between actions drain server stderr only through a traced
`/up` checkpoint record: a per-server carry buffer retains complete records
read after the checkpoint for the next action, so multi-line pipe chunks
neither trip line assertions nor drop or double-count requests.

## Generated app system checks

With Blood 0.0.30, Chromium and its matching ChromeDriver on PATH, run this
separate profile from `framework/`.

```sh
VAMP_TEST_SYSTEM=1 blood test --engine native test/browser/browser_tests.blood
```

Set `VAMP_TEST_SYSTEM_CI=1` in addition to run the generated app's full
`vamp ci --system --json` profile in the same fixture.

The native [fixture](browser_tests.blood) creates a new application, runs
`vamp generate scaffold Post title:str body:str published:bool --plural articles`
and `vamp generate stream Post --plural articles`, then sets its reader predicate to
`sql"published = 1"`. The fixture changes the private examples in its generated
tests to drafts and keeps every privacy assertion. It checks the missing-driver
error using an empty PATH,
then runs `vamp test system --json`. The explicit CLI command always requires
the driver. Only the outer framework integration test has an opt-in flag.

The [shared Blood driver](../../browser/driver.blood) speaks WebDriver over
loopback. It opens a temporary Chromium profile with scripting disabled and
uses native navigation, element and tab commands. The server runs with a
private SQLite database, two workers and an OS-selected port. A ready event
and successful `/ready` request precede navigation. Failures report the
current phase and completed checks. The report omits process output, page
contents, paths, request headers, form tokens and raw driver logs.

The suite checks the stream receipt against its generated registration.
The fixture uses `/editor/articles`, `/articles`, `/articles/1`,
`/articles/events` and the `articles_changed` event. The model still owns
the `post_1` element. Unit cases cover the default `posts` plural as well.

The Post journey rejects a whitespace title, verifies that the body survives,
creates a draft and restarts with two Blood readers connected. Both reconnect.
It publishes from the editor and follows **Refresh** in a separate reader
tab. A third SSE connection leaves its data unread while a normal request
must complete within three seconds. It disconnects one reader through
withdrawal, reconciles from the current routes, clicks the detail refresh
link and verifies another publication reaches both readers.

The driver accepts the scaffold's title textarea or a single-line text
input with the same `title` ID. A saved editor can use the scaffold's
`published` checkbox or separate POST forms marked `data-vamp-action="publish"`
and `data-vamp-action="withdraw"`. If either action is present, the driver
requires the requested form at the matching record URL. A failed action
never triggers a second submission. Reader checks accept the `post_1` ID
on the article or on its enclosing section.

The two tabs use ordinary HTML. Automatic updates are unavailable pending
the [Wasm host probe](../../probes/wasm/README.md#chromium-host-probe).
The CLI reports the [cold and warm observations](../../../BENCHMARKS.md#browser-page-observations)
only after the acceptance journey succeeds.
