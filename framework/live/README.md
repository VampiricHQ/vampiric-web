# Live pages for signed-in readers

The [public stream layer](../server/streams.blood) can broadcast the same notice to every subscriber. A vote on a private board, a post for friends or a message between two people needs a narrower audience. Even the timing of a broadcast can reveal activity. `vamp_live` lets the app decide who can see a change on every request.

## Reader contract

1. Offer **Watch live** on a normal page. Open a separate read-only view at the canonical path with `?live=1`. Keep forms on the normal page and include manual **Refresh** and **Back** links. The live route must never register a visitor, renew a session, seed data or write anything.
2. In a single consistent read transaction, look up the existing session, check expiry and permissions and render only the rows this viewer can read. Use a stable projection without clocks or random form values. On loss of access return `vamp_live.closed()`.
3. Supply a `Reader` with the canonical local path, a random secret specific to the session and an audience that includes the actor, mode, room, generation and permissions. Rotate a secret or permission revision on revocation, including a pause that could end before the next poll. Never take scope or secret from the request URL.
4. Pass the raw query and a fresh `http.Response.html(200, ...)` to `respond`. Return the result only after the read transaction succeeds. Use `retry()` for temporary unavailability. The live responses set private no-store caching and suppress referrers. Omit query strings, credentials and raw browser traces from logs.

An HTTP `Refresh` header asks the browser to recheck after two seconds. The watch cursor authenticates the rendered version under the current reader scope. Unchanged HTML schedules another check. A visible change produces one empty 303 with `X-Vamp-Event: refresh`. The destination rechecks permission and renders the latest committed view, even if another commit landed during the redirect. Invalidated watches and stale redirect targets return 404 with no timer. Busy readers get a 503 with a three-second retry.

This design replaces the whole read-only document and can coalesce several changes between checks. A check still costs a query and a page transfer. Leaving the page retires its timer. If a browser suspends background tabs or replaces the page with a network error, reload the previous watch URL or reopen the normal view. No JavaScript, browser extension or custom WebKit host is required. This package provides neither delivery receipts nor a history of events.

## Run the two-reader tests

Use Blood 0.0.24 and matching Chromium and ChromeDriver executables on Linux. Put [Nightwire](https://github.com/VampiricHQ/nightwire), [Coven](https://github.com/VampiricHQ/coven) and [Fangmates](https://github.com/VampiricHQ/fangmates) under the same directory. In each app, substitute its lowercase name for APP and build both binaries.

```sh
mkdir -p tmp
blood build APP.main --frozen --release -o tmp/live_app
blood build demo_db.main --frozen --release -o tmp/demo_db
```

From the Web repository's `framework/` directory run

```sh
blood test --frozen --engine native live/live_tests.blood
blood test --frozen --engine native browser/refresh_tests.blood
VAMP_LIVE_ROOT=/absolute/parent/of/apps BLOOD_NO_VERDICT_CACHE=1 blood test --frozen --engine native test/browser/live_demo_tests.blood
```

The [journeys](../test/browser/live_demo_tests.blood) use fresh loopback listeners, disposable databases, random moderator keys and separate browser profiles. Desktop and 390 × 844 touch-emulated Chromium switch roles between embedded and server runs. Scripts are disabled. Only counts leave the [browser log reader](../browser/refresh.blood).

| Application | Expected browser behavior |
| --- | --- |
| Nightwire | A private vote and a rejected reply produce no peer notice. A shared vote increments the score once. Reopening a disconnected watch retrieves a missed comment. Leaving in another tab ends the old view. |
| Coven | Accepting an invitation makes a friends-only update visible. Removing the friend ends the view. |
| Fangmates | The reciprocal like reveals a match. A greeting reaches the other reader. Blocking closes the conversation. |

These checks cover desktop Chromium and its mobile emulation. A physical handset and Safari remain separate checks.

## Replay packaged releases behind local HTTPS

Use separate, disposable copies of the three Linux x64 release bundles. Run
`vamp build --release --json` in the matching source checkout. Copy each
unpacked bundle into a directory named after the app under a temporary parent.
Keep its `bin/`, `public/` and `release.json`. Inside that copy, make `tmp/`,
link `tmp/live_app` to `../bin/APP` (substitute the lowercase app name), and
copy in the matching `tmp/demo_db` built above. Do not put a database or any
secrets in the bundle.

The extra check uses OpenSSL, curl, NSS certutil, a local Docker daemon and
the HAProxy 3.2 Alpine image pinned below. Run on Linux with port access to
loopback. From `framework/` run

```sh
docker pull haproxy@sha256:eafff59d618230cbbfac285637a1d4e8320b44f36d5fafde41926e86b2bb126e
VAMP_LIVE_ROOT=/absolute/parent/of/bundles VAMP_LIVE_HTTPS=1 BLOOD_NO_VERDICT_CACHE=1 blood test --frozen --engine native test/browser/live_demo_tests.blood
```

The [fixture](../test/browser/demo_proxy_tests.blood) creates a one-day test
CA, trusts it only in two temporary Chromium homes and mounts only the proxy
configuration and server certificate with its key into the container. A local
HAProxy listener on an ephemeral loopback port checks the incoming host
and the exact browser form origin before translating them to the app's HTTP
loopback address. The operator and editor paths are closed. Both health
probes must succeed. The first profile also verifies Secure and HttpOnly on
the session cookie, returns to its private view and checks the reset result.

This exercises a local TLS boundary. Public hosting, domain certificates,
off-machine recovery and ongoing moderation require separate verification.

## Optional island visit experiment

The [connected reader](../probes/connected/README.md#visits-validation-and-read-only-refresh)
tests same-document visits and a content-free invalidation signal in stock
Chromium. It owns a separate loopback route and checks authorization on the
subsequent projection request. The ordinary watch above remains independent
of Wasm, JavaScript, and the probe's fixture controls.
