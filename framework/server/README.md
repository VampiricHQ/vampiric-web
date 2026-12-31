# Loopback HTTP

`vamp_server` owns the listener and the HTTP dependency grants. The general
`vamp_web` package remains usable by the CLI without inheriting them.

Call `bind(Config {})` to let the OS allocate a loopback port. The defaults
allow 256 connections and a 1 MiB body, with 15-second read and write deadlines
and five seconds to drain. Applications may impose lower form limits.

Check storage before calling `serve`. The app supplies its exchange and signal
watcher. The server reports readiness after the reactor accepts the route
configuration. Listen for the JSON line with the assigned port. On shutdown
the handle leaves ready state before finishing admitted work. Persist changes
before returning a response because an immediate stop can interrupt cleanup.

From the framework workspace run `blood test --engine native server/server_tests.blood`.
The suite exercises invalid routes, early stop, bounded bodies and graceful and
forced shutdown on real sockets. The journal smoke test covers app-level restart.

## TLS workers on loopback

For local HTTPS, call
`serve_tls_workers(move server, signals, pool, certificate, key, limits)`
after binding. Supply the same HTTP services and pool as `serve_workers`,
plus `std.sys.Fs` and `std.sys.Random`. The caller closes the signal watcher
and releases the pool after return. The existing HTTP entry point is unchanged.

Pass two regular file paths outside the application and public asset roots.
The certificate file holds a leaf-first PEM chain up to 256 KiB. The key
file holds its matching unencrypted PEM private key up to 64 KiB. Blood
accepts PKCS#8, SEC1 EC and PKCS#1 RSA keys. A final symbolic link, invalid
PEM, oversized input or mismatched key closes the listener before readiness.
Keep the key private. Restart the process to pick up changed files.

The listener serves HTTP/1.1 over Blood TLS 1.3 only. It uses one identity
and retains worker admission, the caller's stream hub, the JSON readiness
line and graceful drain. Use a certificate valid for the requested host
and a client that trusts its issuer. Clients check names, dates and trust.
Use this experimental transport for local development.

Run `blood test --engine native server/tls_worker_tests.blood` from the
framework workspace. The tests generate a disposable authority and leaf
in memory, check an HTTPS worker response and a streamed refresh, reject
plaintext, and exercise invalid credentials without changing host trust.

## A development error in a generated HTML app

When a registered resource returns 500 or 503 and a development request
explicitly accepts `text/html`, Vampiric shows a local diagnostic. Follow
**Prepare agent handoff** to review the prompt. It uses the declared route
pattern, handler and available source locations from the app’s resource
registry. It includes a server-issued request ID when available. Raw URLs,
record IDs from the request, cookies, submitted values, exception messages
and response bodies stay out of the page.

**Copy prompt** copies only after a click. On supported browsers, **Share prompt**
opens the system share sheet so you can choose a destination. Only the reviewed
prompt text is passed to the share sheet. The text area also supports manual
selection. The page makes no external requests and runs no suggested command.
For example, a failing Post detail page can point to the reader in
`app/data/post.blood` and suggest the following checks.

```sh
vamp context Post
vamp db status
vamp test test/posts_tests.blood
vamp check
```

Both inline and worker actions use `vamp_server.finish_action` in the generated
`config/routes.blood`. The application passes its server profile through
`AppConfig`. Test and release profiles and non-HTML requests get generic
responses. API errors keep a JSON body. Ordinary form validation, missing
records, health probes and admission failures keep their existing responses.
The diagnostic identifies the failing action. Check the suggested paths and
reproduce with synthetic data to establish the cause.

Run `blood test --engine native web/action_error_tests.blood server/action_error_tests.blood`
from the framework workspace to check the disclosure boundary and the copy
action’s content security policy.

## Optional client assets

`load_assets` accepts one compiled client named `vamp.wasm` in the published
manifest. Only its matching fingerprint URL can return `application/wasm`.
Development declarations cannot include Wasm files. A missing, linked,
unreadable or changed client drops out of the in-memory manifest. The server
continues to serve HTML, CSS and images. Invalid manifests or broken required
assets still fail startup. The asset handler never requests or runs a module.

## Database action handoff

Generated applications give each database task its own connection and use
a bounded queue. By the time `ActionWorkers` runs, Blood's HTTP worker has a
single-use request detached from the socket. The worker transfers that request
to the database task in one move. Headers, route parameters and body spans
stay with their original byte buffer. The final owner wipes it on completion
or discard. A closed or full queue returns 503 with `Retry-After: 1`.

Run `blood test --engine native server/action_worker_tests.blood` in
`framework/`. The test checks a route parameter, small and large bodies,
release of the sender's allocation and refusal after close. This removes one
copy between tasks. HTTP parsing and response serialization still have costs.

## Parallel listeners for short requests

Use `bind_reactors` for a stateless, nonblocking `http.Exchange`. A listener
task parses, routes, handles and writes each request on the same reactor. This
removes the worker queue and reply handoff on every request. On Linux the
kernel distributes **new connections** across listeners with `SO_REUSEPORT`.
Requests on one keep-alive connection stay on its listener. A few busy clients
can therefore leave the load uneven.

Inside the application's runtime and signal scope, with `Routes` providing
`http.Exchange`, serve an ephemeral loopback port like this.

```blood
let group = vamp_server.bind_reactors(.{ port: 0, max_connections: 128 }, 4)?
provide { Routes } { group.serve(signals)? }
```

- Pick a count from 1 through 256 below the Blood task carrier limit. Reserve
  one carrier for supervision. A single listener uses an exclusive bind. Use
  a dedicated port for a group since another reuse-port service could join it.
- The connection limit is **per listener**. The example admits at most 512
  connections across four tasks. Budget memory accordingly. Body limits,
  deadlines and drain time use the same `Config` as `bind`.
- All sockets bind before any fork. Port zero resolves once. On setup failure
  previously bound sockets close. Call `group.close()` to abandon a successful
  bind before serving. Otherwise `serve` consumes it. Each scoped task takes
  ownership of one listener through a startup channel.
- Watch stdout for one line such as
  `{"event":"ready","port":4101,"reactors":4,"connections_per_reactor":128}`.
  All reactors must have accepted the routes. A single signal watcher starts
  all drains before joining the tasks. A failed reactor stops its peers.

Keep database access, filesystem calls, expensive computations and streaming
on the worker or stream paths. A slow inline handler stalls every connection
assigned to its reactor. The group supplies no worker, pipe, ticker or SSE
lane. Generated database apps keep their existing worker pools.

Run `blood test --engine native server/reactors_tests.blood` from
`framework/` to check port selection, cleanup and limits.

## Read-only JSON services

Use a separate public struct with `@derive(std.Json, std.JsonSchema)`. Map each
field explicitly from the database record. Keep inputs separate. A service
derived with `@derive(http.Api)` provides the endpoint table, handler and
Blood client. Pass its `Http.contract()` and the public type to
`vamp_server.api_schema<T>` for the version 1 list and detail contract.
Unsupported return types and nested response fields fail schema export.

After routing and before invoking the handler, check `api_guard(request, collection)`.
The list accepts unique decimal query keys `limit` (1–100, default 20)
and `offset` (0–100000, default 0). Detail takes one positive path ID
and no query. An explicit Origin must match the local HTTP Host. No CORS
permissions are issued. The routes reject bodies and set a 64 KiB wire limit.
For input validation, `vamp_web.api_object` also enforces that limit before
decoding an object with an explicit allowlist. It rejects unknown and duplicate
keys. There are no write handlers.

Return `api_reject` from service methods or `api_error` from handlers.
The JSON error object has one public `error` string. Use
`invalid_input` (400), `forbidden` (403), `not_found` (404),
`too_large` (413), `unsupported_media_type` (415),
`invalid_fields` (422) and `internal_error` (500).
Use exactly the same missing response for hidden and absent rows.
