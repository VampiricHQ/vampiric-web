# Reviewed bulk changes

[Install `vamp_audit` v0.0.1](https://vampiric.dev/ecosystem/audit/) with `vamp add audit` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

The [staff fixture](../../framework/test/fixtures/audit/consumer_tests.blood.in)
publishes draft events. It renders the saved selection with `vamp_admin`,
checks `vamp_permissions` at each use, and commits a Web queue checkpoint,
the event updates and the history in one SQLite transaction.

This is a Blood 0.0.24 package. Copy `audit.blood` and `package.blood`
into a workspace member such as `vendor/vamp_audit`. Add
`Dep { name: "vamp_audit", caps: [.Clock, .Fs, .Stdio] }` to the app,
use the [workspace grants](workspace.blood) for SQLite, and run
`blood pkg lock`. Blood checks the package capability ceiling against
SQLite's test dependencies. The production code uses SQL transactions
supplied by the app. There are no setup actions.

## Define a staff action

1. Freeze `vamp_audit.schema()` in a numbered migration. Give each request
   a unique positive database ID. Supply a `vamp_audit.Store` layer with
   named operations. Each declaration names one saved filter and one
   approved field transition. The staff fixture permits only a draft to
   published change. Keep submitted values, private fields and credentials
   out of declarations.
2. Load current active membership and role rules in `rules`. Apply the
   supplied tenant and owner scope in both record queries. Select up to
   1,001 records in stable order so the 1,000-record bound can reject
   oversized selections. The worker must load the current row by ID.
   Bind tenant, owner, version, old field value and live membership in
   the conditional update and increment the version exactly once.
3. Authenticate the request and verify its form token and origin. Bind
   the tenant and actor from this context. Pass only a checked operation
   name to `prepare`. Render `review` for that same actor and request ID
   with a private, non-cacheable response. Both functions borrow a
   transaction. A changed filter result cannot expand the snapshot.
4. On confirmed submission call `approve` and `vamp_server.enqueue_in` in
   one write transaction. Send only the run ID in the job payload.
   Dispatch pending changes after commit. Use `begin_batch`, `process`
   and `finish_batch` in one worker transaction. Propagate errors to roll
   back the whole batch and acknowledge only when the last batch commits.
   The worker accepts a trusted queue record. Never expose `process`
   directly as a request handler.
5. Call `history` for an authenticated reviewer. The separate `audit`
   permission restricts both entries and counts by tenant and snapshot
   owner. No visible targets yields `sql.Error.NotFound`. Each applied
   target and its immutable run describe one committed change, including
   the old version. A missing or inaccessible row is skipped. A changed
   version, changed owner or failed conditional update counts as a
   conflict. A retry leaves terminal outcomes alone.

The app controls retention, operation definitions and any compensating
changes. Keep audit tables private and disallow other writers. The fixture
covers local SQL effects. It makes no guarantee for external side effects.

## Verify locally

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen` and
`blood test --frozen --engine native` in this directory. With Blood 0.0.24
first on PATH, run `blood test --frozen --engine native test/admin_audit_tests.blood`
from `framework/` for the [queue trial](../../framework/test/admin_audit_tests.blood).
