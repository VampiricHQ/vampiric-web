# Notification inbox

[Install `vamp_notifications` v0.0.1](https://vampiric.dev/ecosystem/notifications/) with `vamp add notifications` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

Each committed event has one audience. Each member gets at most one
inbox entry and one email delivery key. Opening an item on a second device
reads the same database row. Email retries never reset its read state.

This Blood 0.0.24 package has no setup steps. Copy
`notifications.blood` and `package.blood` into a new workspace member
such as `vendor/vamp_notifications`. Add
`Dep { name: "vamp_notifications", caps: [.Clock, .Fs, .Stdio] }` to the
app, include the [SQLite test grant](workspace.blood) when using SQLite
and run `blood pkg lock`. Blood checks the package ceiling against the
test driver. Production calls borrow an application SQL transaction.
The inbox package has no network dependency.

## Commit an event

The [consumer](../../framework/test/fixtures/notification/consumer_tests.blood.in)
shows a tenant-scoped reply notification with a Web queue and a recording
transport.

1. Freeze `vamp_notifications.schema()` in an application migration.
   Supply a `Directory` layer. Resolve active membership and permission
   to access the current event from trusted tables. Return no content
   for an inaccessible or withdrawn event. Load language and destination
   from the current profile. A missing destination denies delivery.
2. Resolve the member from a verified identity and tenant. Use
   `preference` and `subscribe` to read and change one topic. Inbox
   delivery defaults on and email defaults off. Authenticate and verify
   the form before changing preferences.
3. Inside a write transaction, save the event and call `publish` with a
   stable ID in that tenant, a topic and at most 1,000 recipient IDs.
   Use a different ID for a new event. For each returned reference,
   pass its ID and key to `vamp_web.record_job` and `vamp_server.enqueue_in`.
   Propagate every error. Dispatch queue wakes only after commit.
   A replay cannot add recipients. Changing a preference affects future
   events and opting out also suppresses pending mail at its next attempt.
4. Call `inbox` for the current member. It returns the newest visible
   items first and computes a visible unread count across all pages.
   Pass the previous page's last item ID as `before`. Each database
   scan reads at most 100 rows at a time. Counting can visit the full
   inbox, so choose an appropriate retention policy. `mark_read` checks
   access again and accepts repeated reads. Keep responses private.

## Deliver a reference

Validate the job kind, payload and lease before calling `resolve`.
A missing result means that no submission is needed. For a current
target, render the permitted content in the resolved language, validate
the mail envelope and submit with the returned idempotency key. Use
`finish` to store the provider outcome while the lease is still valid.
Commit this change before acknowledging the job. The outcome and the
inbox read flag are independent.

The consumer supplies the reviewed `vamp_resend` adapter with a recording
HTTP client. Neither the queue payload nor the public wake contains
a message, address or language. The app owns translations, message
rendering and account credentials. A real provider can accept email
before an acknowledgement is lost. Reconcile ambiguous results before
retrying or changing the payload. Revocation cannot recall an accepted
message.

## Verify locally

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen`
and `blood test --frozen --engine native` here. With Blood 0.0.24 first
on PATH and `vamp_resend` v0.0.1 cached, run
`blood test --frozen --engine native test/notification_tests.blood`
from `framework/`. The [fixture manifest](../../framework/test/fixtures/notification/package.blood.in)
specifies the adapter and its grants. The trial exercises SQLite and
a stub provider. Live delivery and other database engines are unverified.
