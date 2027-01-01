# Private story subscriptions

This loopback experiment publishes a single collection using Blood 0.0.30.
Run it from `framework/` with

```sh
BLOOD_NO_VERDICT_CACHE=1 blood test --engine native test/connected_tests.blood
```

[The independent client](../../test/connected_tests.blood) starts the probe
on an ephemeral port. Two readers see the same tenant. A third sees a
different story with the same ID. Fixed fixture accounts, control routes,
an in-memory SQLite database and short deadlines keep the experiment
repeatable. Do not deploy this listener.

- `/read/stories/{section}` and `/subscribe/stories/{section}` accept only
  `field` or `city`. The server resolves membership through the session
  and access policy. The wire projection is ID, revision and title, ordered
  by descending ID with a two-row limit.
- The [transaction](storage.blood) records each changed public window and
  its cursor with the row mutation. Each tenant and section has independent
  history. Three committed windows are retained. A missing next revision
  produces a fresh authorized snapshot, so a client never merges across a gap.
- The private SSE route starts with `snapshot`. Apply `delta` in cursor order
  using `added`, `changed` and `removed`, then sort by descending ID. Replace
  the entire window on `reset`. Stop on `cancelled` or `expired` and clear
  the view on `revoked`. A new connection starts from a fresh snapshot.
  The existing public refresh stream continues to carry only invalidations.
- The listener accepts at most three active subscriptions. Each holds a
  single projected window. Each delivery rechecks channel permission and
  membership. The connection close callback removes its registration.
  A 50 ms reactor tick enforces a four-second lifetime on idle streams.

The test commits a publish after reading the snapshot and before registering
the first reader of that connection. It checks ordered catch-up, rollback,
an edit, withdrawal, a full backlog, a row leaving the filter, membership
loss, an explicit cancellation, disconnect and expiry. It checks the active
count after each close. The probe uses a single reactor with bounded
in-memory SQL reads. Production storage scheduling, browser reconnection,
cross-process delivery and offline persistence remain separate work.

## Ordinary Chromium with Blood Wasm

Point `VAMP_BLOOD_WEB` at a local checkout of anomalyco/blood-web at
`6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa`. The fixture checks the same
host digest as the island generator. Install Chromium and matching
ChromeDriver, and put `wasm-ld` on PATH. From `framework/`, run

```sh
blood test --engine native probes/connected/browser/reader_tests.blood
VAMP_BLOOD_WEB=/absolute/path/to/blood-web BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --show-output test/browser/connected_tests.blood
```

The [Wasm adapter](browser/main.blood) uses the unmodified DOM host's
timer, fetch, abort and text commands. It polls one private endpoint per
mounted view at 150 ms intervals, dropping to 400 ms during retries.
The server rechecks membership and channel policy on each poll. The
finite responses carry the same [public types](shared/projection.blood)
as the SSE stream. A missed interval requests a fresh snapshot. The
ordinary HTML reader renders server data before enhancement. It retains
its navigation link, refresh form and sign-out form if Wasm fails.

The [reader](shared/reader.blood) tracks up to four distinct sources,
retains at most three buffered updates per source, reconciles by ID and
revision and forgets retired subscriptions. It shares the [wire checks](shared/projection.blood)
with the SQLite replica. Snapshots contain at most two rows in descending
ID order. A new delta must change the window, use each ID only once and
advance each edited row by one revision. A repeated delta is ignored.
Each reply contains a snapshot, up to three deltas, or neither when idle.
The reader commits the cursor only after accepting the entire reply and
any updates buffered before the snapshot. A failed poll or invalid update
clears just that source's titles. A retry requires a fresh snapshot before
showing them again. Native tests cover overlapping
sources and late deliveries. The [browser test](../../test/browser/connected_tests.blood)
uses two independent Chromium profiles. It redelivers an update,
disconnects one profile through network controls, withdraws a story,
reconnects and compares both profiles with independent JSON reads.
It checks navigation, logout, a different tenant and blocked Wasm.

One Linux run reached a consistent view in both profiles in 283 ms after
opening the first reader. Recovery took 419 ms after unblocking the second
reader. Each mounted view reported one subscription. These are single-run
observations including page loads, polling and WebDriver. This adapter is a
dedicated full-stack fixture. The generated application defaults are unchanged.

## Mobile lifecycle checks

The [mobile comparison](MOBILE.md) builds separate iOS and Android Blood
UI readers. The [live journey](live_mobile_tests.blood) drives both
through independent cancellable HTTP requests to one loopback service.
With the browser prerequisites above, Chromium joins the same run.
The writer can drop polls before headers with `POST /control/offline`
and restore them with `POST /control/online`. Only this disposable fixture
provides these controls. The [callback trials](clients/ABI.md) exercise the
two libraries from separate Linux processes. The [Android staging
tool](../../../tools/story_android/README.md) builds an unsigned APK from
the same reader and the locked NativeActivity and Vulkan sources.
The [installed Android checks](MOBILE.md#installed-checks) passed on API 34.
The iOS Simulator run still requires macOS with Xcode.

### Use a fixed loopback port for a device

Run the disposable fixture from `framework/`. Choose the same port for
the reader and the device's loopback bridge.

```sh
blood build connected.main --dev --frozen -o tmp/bin/connected-mobile
tmp/bin/connected-mobile --mobile 43127
```

This binds only `127.0.0.1:43127` and enables polling and logout. To
compare Chromium with the device, use this invocation instead with the
pinned host checkout above.

```sh
blood build story_browser.bw_open_entry --frozen --target wasm32-unknown-unknown \
  --emit cdylib --opt z --lto full -o tmp/bin/connected-mobile.wasm
tmp/bin/connected-mobile --mobile 43127 \
  "$VAMP_BLOOD_WEB/js/blood-dom.min.js" tmp/bin/connected-mobile.wasm
```

Open `/fixture/login/b` in Chromium. Both clients then share the same
fictional session, including sign-out. Omitting `--mobile PORT` keeps
the original ephemeral port.

In a second terminal, publish a story as the fixture writer, then read
the authorized projection as the device account.

```sh
curl -i -X POST -H 'Origin: http://127.0.0.1:43127' \
  -b vamp_session=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa http://127.0.0.1:43127/control/publish
curl -H 'Origin: http://127.0.0.1:43127' \
  -b vamp_session=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb http://127.0.0.1:43127/read/stories/field
```

Expect HTTP 204 followed by `Snow` and `Lake` at cursor 1. Use `edit`,
`withdraw`, `offline` or `online` in place of `publish` to change the same
fixture. Stop and restart it for a fresh database and sessions.

## Visits, validation and read-only refresh

Use the same pinned host and browser prerequisites to start the separate
[visit adapter](visits/main.blood).

```sh
blood test --engine native client/island_visit_tests.blood client/visit_tests.blood client/forms_tests.blood client/reconcile_tests.blood
VAMP_BLOOD_WEB=/absolute/path/to/blood-web BLOOD_NO_VERDICT_CACHE=1 blood test --engine native test/browser/island_visit_tests.blood
```

The [fixture server](visit_routes.blood) advertises two compatible shell
descriptions with no row data. The [client policy](../../client/island_visit.blood)
checks origin, revision, region and media before advancing. Each change
retires the old region and cancels outstanding fetches. Back and Forward
reuse the shell and reauthorize the rows. A different media type keeps
ordinary browser navigation. The test holds one real request until the
client disconnects and reverses another callback with a same-URL visit.

| Stock Chromium capability | Observed in the fixture |
| --- | --- |
| Visits | Six consecutive mounts with one active region and seven handlers per shell. Ctrl+click opened a separate tab. Back and Forward preserved the input element. |
| Validation | A 422 response refocused the title and retained its value. Ordinary submission still worked with the module blocked. This form validates a title without saving it. |
| Read-only updates | Two profiles rechecked an authorized projection after a content-free `refresh` signal. One reconnected after a missed withdrawal. The other kept its focus and scroll during an update. |
| Teardown | Access loss cleared rows, the local draft, subscriptions and event bindings. A pending request returned to zero when its region retired. A normal link worked while the Wasm download was held. |

The browser polls for a change marker on this route. It can coalesce
changes and makes no delivery guarantee. It never receives row data in
that marker. Keep the [ordinary read-only watch](../../live/README.md)
available independently. WebKit and mobile browsers were not exercised
with this adapter. These visitor routes and controls exist only in the
isolated probe when supplied with its local host and module.
