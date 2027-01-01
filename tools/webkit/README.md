# Blood host for the WebKitGTK browser probe

Run this test on Linux x86-64 with Blood 0.0.24. It needs GTK 3,
WebKitGTK 4.1 (2.42 or later), JavaScriptCoreGTK 4.1 and their development libraries,
`WebKitWebDriver`, Xvfb, `xvfb-run`, `xauth`, `dbus-run-session` and
the [Wasm linker](../../framework/probes/wasm/README.md). Keep the normal
native linker on PATH. Set `BLOOD_WASM_LD` to the absolute path of
`wasm-ld` when using a separate Wasm toolchain.

Run from the repository root.

```sh
(cd tools/webkit && blood check && blood lint && blood test --engine native)
cd framework
VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/webkit_tests.blood
```

The opt-in [test](../../framework/test/browser/webkit_tests.blood) builds
the host, extension and Journal probe module from this checkout into a
private directory. WebDriver starts an ephemeral, sandboxed GTK web view
on the virtual display. Use the temporary host only for these fixtures.
Normal applications have no WebKit dependency. Never point the host at
a directory of third-party extensions.

The [native builder](builder/main.blood) stages the extension in a fresh
Blood workspace. It copies the declared private policies from
`framework/client/` and changes only their namespace for native use.
Edit each policy at its source. The builder excludes the client entry,
client tests and server packages. The temporary directory is removed
after each build. This keeps the browser adapter outside the Wasm bundle.
The first command above also runs check, lint and native tests on the
staged extension. Use it for changes to the adapter or shared policies.

1. WebDriver navigates to a loopback page and sends real keyboard and
   button input. It reads the form, output and callback counter. The page
   contains no scripts. No driver command computes or writes feedback.
2. [The Blood extension](extension/main.blood) uses WebKit's native callbacks
   in an isolated script world. It calls the engine's fetch and
   WebAssembly.instantiateStreaming APIs through typed native functions.
   It never supplies script source. The [ABI adapter](extension/wasm_api.blood)
   checks the version, uses the module allocator, copies the UTF-8 bytes,
   reads the title decision and releases the buffer. Wasm owns validation.
   The extension owns the event listener and text update.
3. The first space must change the output before submission. Three removal
   and remount cycles, each with two connect clicks, must produce five
   callbacks total including the final accented character. A disconnected
   input must leave the count unchanged. The server records route IDs only.
4. The second page returns 404 for the module. No hint appears and ordinary
   form submission must still succeed. The test expects a single module
   request and one submission per page.

On December 27, 2026 both pages passed with WebKitGTK 2.54.3 and
WebKitWebDriver 2.54.5. An inert input callback failed on the first space.
The result depends on the native Blood extension. It grants no capability
to an ordinary browser visiting a Vampiric site. Keep the separate
[Chromium observation](../../framework/probes/wasm/README.md#chromium-host-probe).

## Observed browser operations

The command above exercised these operations on December 27, 2026 in
WebKitGTK 2.54.3 on Linux x86-64 with WebKitWebDriver 2.54.5. The driver
read the resulting document and server counters. The extension supplied
the behavior. Each test used a disposable session.

| Operation | Observed result |
| --- | --- |
| Startup and fallback | The linked H02 module ran. A second page received a module 404 and still submitted. |
| Input binding and removal | Three removals silenced input. Two reconnect clicks per cycle restored exactly one handler. |
| DOM reads and writes | A space displayed `Enter a title.` before submit. An accented letter cleared it. Typing issued no HTTP requests. |
| Forms | The submit event identified the clicked button. Each page issued one ordinary GET to the form action. |
| Focus and scrolling | The title input became the active control. The root scroll offset reached 96 CSS pixels. |
| History | After push and replace, Back, Forward and Back restored the expected URL and event state each time. |
| Page lifecycle | The next page consumed a one-use session marker written by `pagehide` after one submit. Leaving an extra submit observer attached failed this check. |
| HTML parsing | A detached document returned `Day & night` from an entity and nested markup. Only text reached the fixture. |
| SSE | One `posts_changed` event carried `refresh`. The extension closed the EventSource before reading the page again. |
| Same-origin fetch | A single GET to the fixed `/fresh` route yielded `Fresh reader.` after HTML parsing. Event data never selected a URL. |
| Cancellation | The host aborted a second body read after the server sent headers. The browser reported `AbortError` and both server subscriber counts returned to zero. |

See the [page callbacks](extension/page_ops.blood), [network callbacks](extension/network.blood)
and [WebDriver checks](../../framework/test/browser/page_ops_tests.blood).
These fixtures do not install click interception or automatic refresh
in generated applications.

## Edit a structured document

From `framework/`, run the [document trial](../../framework/test/browser/document_editor_tests.blood)
with Chromium, ChromeDriver and the Linux dependencies above.

```sh
VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/document_editor_tests.blood
```

Only the loopback path `/vamp-document` binds the
[native keyboard listener](extension/document.blood). Its one form has
ID `document-editor` and the field name `body`. The listener reads
`selectionStart` and `selectionEnd` from one textarea, sets the hidden
command fields and calls `requestSubmit`. WebKit handles clipboard input.
Use a private X display for the clipboard check. See the
[server operations](../../framework/web/RICH_TEXT.md#apply-a-selection-to-a-structured-part).

The [pinned Blood DOM keyboard event](https://github.com/anomalyco/blood-web/blob/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa/js/blood-dom.js#L1432-L1441)
reports keys and modifiers but omits the textarea offsets. The stock
Chromium trial uses ordinary controls with scripts disabled. The WebKit
extension is fixture-only. The January 1, 2027 Linux x86-64 run used
Blood 0.0.24, WebKitGTK 2.54.3, WebKitWebDriver 2.54.5 and Chromium 159.

| Operation | Ordinary controls | Native WebKitGTK trial |
| --- | --- | --- |
| Apply emphasis | Style selector | Ctrl+I |
| Link selected text | Style and link fields | Destination field and Ctrl+K |
| Make a list item | Block selector | Ctrl+Shift+L or Ctrl+Shift+N |
| Undo a formatting command | No command history | One server snapshot |
| Paste plain text | Native textarea, clipboard untested here | Ctrl+C and Ctrl+V on the private display |
| Resolve a stale save | Review and resubmit | Review and resubmit |
| Select across parts or blocks | Unsupported | Unsupported |
| Import HTML or preserve pasted styles | Disabled | Disabled |

Touch selection and other browser engines remain untested.

## Test the packaged client

Use the dependencies above plus `wasm-validate` on PATH. From `framework/`,
run the following with Blood 0.0.24.

```sh
VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/packaged_client_tests.blood
```

The [test](../../framework/test/browser/packaged_client_tests.blood) builds
`vamp` and Journal and runs `vamp assets build --wasm` in two temporary
workspaces. The second client has the same signatures but returns version
2. A third run removes the working module before server startup. Each run
uses a separate SQLite database, a fresh port and the real Journal CSS.

On December 27, 2026, WebKitGTK 2.54.3 with WebKitWebDriver 2.54.5 visited
`/posts`, then `/editor/posts/new`. The reader fetched only CSS. On the
new form the host looked for one declared title behavior, accepted only
a local fingerprinted path and rejected redirects. A space produced a
hint and an accented letter cleared it. A missing file left no binding.
Version 2 produced no hint. In every case the server trace showed one
ordinary POST and a redirect to the first edit page with the original
title and body. The host never submits the form.

The Linux test executable accepts only the named loopback fixtures and
Journal routes. It uses the page's real input and output elements.
It does not add runtime dependencies to the CLI or generated applications.

## Test reader visits

From `framework/` with the prerequisites above, run

```sh
blood test --engine native client/visit_tests.blood
VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/visit_tests.blood test/browser/visit_order_tests.blood
```

[Journal navigation](../../framework/test/browser/visit_tests.blood) checks
the same header element, a focused main, the URL and title after each visit.
End scrolls a long story. A single Back and Forward must recover the exact
position. Withdrawal through a separate POST forces a fresh 404 on Forward.
Each incompatible response must produce two detail GETs and a new header.

[Overlapping visits](../../framework/test/browser/visit_order_tests.blood)
hold the first HTTP worker until the second story is visible. The first
response cannot change the winner or add an entry. Unmarked links and
`data-vamp-visit="false"` must still replace the document.

The [isolated host](extension/reader_host.blood) handles only the marked
list and canonical positive Post IDs. It requires the same language, CSS
path and layout revision. It stages the detached main and admits only
the reader's element and attribute vocabulary before installing it.
No client module download is required for this native adapter.

## Exercise two local title behaviors

Run the following from `framework/` with the WebKit prerequisites above.

```sh
blood test --engine vm client/behavior_tests.blood
blood test --engine native client/behavior_tests.blood client/behavior_native_tests.blood
VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/behavior_tests.blood
```

The [two-editor test](../../framework/test/browser/behavior_tests.blood)
loads one fingerprinted H05 client on a loopback page without scripts.
The editors have distinct HTML IDs and reuse the local targets `title`
and `feedback`. A space produces the view's own English or French hint.
A typed letter clears only that form's output. The shared Blood lifecycle
cancels superseded timers and runs the Wasm title rule after 80 ms.
The native extension writes only the local output's text content.

Three times the driver removes one form, types into its surviving input
and inserts a fresh form from an inert template. The [observer](extension/behavior_mounts.blood)
releases the old input handler and pending work. The [callback](extension/behavior.blood)
counts input events before checking ownership, so a leaked listener
cannot hide behind the stale mount check. The second form stays mounted
through all three cycles. The server must see only the page and module.
The driver then leaves for a blank document and goes Back. A persisted
return reuses the Wasm module and disconnected observer, mounts fresh
listeners and handles another keystroke without a second HTTP request.
The separate packaged Journal test checks ordinary form submission.

## Exercise frame editing and recovery

Run both tests from `framework/` with the WebKit prerequisites.

```sh
VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/frame_form_tests.blood test/browser/frame_recovery_tests.blood
```

The comparison test starts ordinary and enhanced WebKit views against
separate Journal databases. Each withdraws a story, submits a blank
title, corrects the draft and publishes it. The enhanced view sends two
Enter presses in one command. Both paths must issue four POSTs and make
exactly three database updates. The rejected save keeps the escaped
multiline body and focuses the title. Both paths persist CRLF line
endings, including blank lines, and retain literal `%0A` text. The
test waits for the saved title before locating the new Publish button.
Only the enhanced path retains the original
header and story URL.

The recovery test uses controlled HTTP replies on a loopback fixture.
It records a save and closes the connection before sending a response.
The editor must block another save and offer a single manual read-back.
Next, a delayed 422 arrives after the reader and editor have been
replaced at the same URL. The fresh draft must remain untouched.
A final 403 must clear the protected controls and prevent reopening
the dismissed editor on that mount.

## Test live reader updates

From `framework/` with the host prerequisites, run

```sh
VAMP_TEST_WEBKIT=1 xvfb-run -a dbus-run-session -- blood test --engine native test/browser/live_posts_tests.blood
```

Each marked Journal reader opens one EventSource on `/posts/events`.
Only a fixed `posts_changed` signal with data `refresh` triggers a
same-origin read. The host revalidates on connection and every 30
seconds. It retries from 500 ms up to eight seconds. A region has at
most one pending GET plus one queued refresh. Closing a stream retires
its callbacks before a new connection can start.

The [test](../../framework/test/browser/live_posts_tests.blood) keeps
two WebKit sessions open. It compares the list and detail to fresh GETs
after save, publish and withdraw. The active draft stays outside the
public region. When the server restarts without editing access, the
republished story loses the old form and token. A soft visit replaces
one subscription. Two departures reduce the count to zero while both
WebDriver sessions are still open. This test needs the dedicated Linux
host. Ordinary web pages retain their Refresh links.

## Test SQLite in a dedicated worker

The [worker experiment](../../framework/test/browser/sqlite_worker_tests.blood)
uses the unmodified [SQLite Wasm 3.55.0 archive](https://sqlite.org/2026/sqlite-wasm-3550000.zip).
Download the archive separately and check the SHA3-256 digest before extracting it.

```text
68eef3b3770c4ef772997ebd304d1a2eb0e9a6076118f290675c233877013b6a
```

Use the prerequisites above and run from `framework/`.

```sh
export VAMP_SQLITE_WASM=/absolute/path/to/sqlite-wasm-3550000/jswasm
BLOOD_NO_VERDICT_CACHE=1 xvfb-run -a dbus-run-session -- blood test --frozen \
  --engine native --show-output test/browser/sqlite_worker_tests.blood
```

The fixture checks the SHA-256 of each of four bounded regular files before
serving them at fixed paths. No SQLite assets enter a framework release or
application. SQLite [deprecated Worker1](https://sqlite.org/wasm/doc/trunk/api-worker1.md)
in April 2026. Here it provides a fixed upstream protocol for an experiment.
The [Blood adapter](extension/sqlite.blood) correlates one request at a time,
ignores unrelated replies and terminates the worker on page departure.

Only this check starts a sandboxed disk context. Its home, cache, data and
extension directories belong to one temporary directory. The view opts in
to WebKit's storage, estimate, filesystem and writable stream features where
available. The document and assets use COOP `same-origin`, COEP `require-corp`
and CORP `same-origin`. Other fixtures keep their ephemeral contexts.

The test reads the worker's VFS list and checks the actual database open.
An advertised `opfs` must open as persistent and retain the row and cursor
after a reload. With no such VFS the test instead requires a fresh empty
database in a second window and after reload. Both paths force an SQL
rollback and a real `SQLITE_FULL` using a page limit. A browser storage
estimate alone cannot establish that a database will survive eviction.

The [checkpoint adapter](extension/checkpoint.blood) can store one public
export of at most 256 KiB. It selects a writable OPFS file when available,
otherwise a dedicated Cache API entry or no storage. A failed write ends
the check. It never switches storage after a failure. Set
`VAMP_SQLITE_CHECKPOINT=cache`, `opfs` or `none` to require a particular
backend. This setting checks the actual selection.

### WebKitGTK 2.54.3 on Linux

The page reported cross-origin isolation and access to the OPFS directory.
SharedArrayBuffer was unavailable and SQLite did not register its
[OPFS VFS](https://sqlite.org/wasm/doc/trunk/persistence.md). The file handle
also lacked `createWritable`. SQLite opened `:memory:` with `unix-none`.
After a forced full database the saved story was still Oak at cursor 7.

The browser reported a quota of 1,048,576,000 bytes. Usage rose from zero
to 3,072 bytes after the Cache API stored the exported database. The
second window and a replacement document read exactly those bytes.
Deleting the checkpoint made reads report it missing, including after
another reload. The next usage estimate still showed 3,072 bytes, so
this verifies loss of access only. Native
SQLite opened a copy of the identical image, passed `integrity_check`
and read the same row and cursor. The live database itself remained
volatile. Automatic storage eviction, live multi-writer locks and
crash recovery are unverified.
