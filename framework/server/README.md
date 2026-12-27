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
