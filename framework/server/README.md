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
