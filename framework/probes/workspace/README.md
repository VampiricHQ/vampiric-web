# A client-rendered task board

This opt-in [loopback fixture](../http_bench/workspace.blood) compares two
ways to browse the same two tasks. Visit `/fixture/login` in the test to
set a disposable membership. The fixed cookies and form keys are specific
to this fixture.

* `/island` renders the list and detail pages on the server.
  The [filter island](island/main.blood) updates the list and its links
  locally. Opening a task loads a new document.
* `/workspace` also starts with usable HTML. The [workspace](main.blood)
  replaces the content with its own DOM controls after successful startup.
  It renders both views from fresh authorized projections in one document.
  `/about` loads neither the DOM host nor a Wasm module.

Both modes expand the task links and completion action from named routes.
The [client state](../../client/island_visit.blood) follows only the
declared read paths and optional `?open=1` filter. The selected task stays
in memory when returning to the board. A direct visit or reload reopens
the URL's task and filter. Unknown task IDs and filter values return 404.

The server checks membership for each read and checks the request origin,
form key and edit permission on completion. An unavailable record or
denied edit clears the mounted state. Leaving the board cancels pending
reads, removes click handlers and returns navigation to ordinary links.
The host releases its history listener with the document. An uncertain
write never retries automatically.

## Reproduce

Use Blood 0.0.30, matching Chromium and ChromeDriver binaries and the
[pinned DOM host checkout](../../web/ISLANDS.md#build-the-island-examples)
in `VAMP_BLOOD_WEB`. Run from `framework/`.

```sh
blood test --frozen --engine native client/island_visit_tests.blood browser/measurement_tests.blood
BLOOD_NO_VERDICT_CACHE=1 blood test --frozen --engine native --show-output test/browser/workspace_tests.blood
```

The [test](../../test/browser/workspace_tests.blood) disables the browser
cache. It counts encoded response bytes for the initial document, DOM
host and module, then for the task document or equivalent JSON request.
Both interaction times include WebDriver's click and visible-text checks.

One Linux loopback run used Chromium and ChromeDriver 159.0.8154.112.

| Mode | Initial bytes | Task bytes | Filter | Open task |
| --- | ---: | ---: | ---: | ---: |
| Filter island | 84,151 | 758 | 217 ms | 265 ms |
| Workspace | 121,471 | 347 | 197 ms | 199 ms |

The workspace transferred an additional 37,320 bytes at startup and
saved 411 bytes on this one detail request. The timings describe one
correctness run on a shared build machine. A representative benchmark
would need repeated samples and controlled load.
