# Render weekly mail in a generated app

The first release records local test deliveries. It has no network transport
or outbound account configuration. Keep every preview fictional.

```text
vamp generate mailer Digest --dry-run --json
vamp generate mailer Digest
vamp db migrate
vamp mail preview Digest weekly
vamp test test/digest_mailer_tests.blood
```

The preview renders both views using an address under `.invalid`. It has
no database or delivery capability. Append `--json` to read the sender,
recipient, subject, text and HTML from `data.mail`. Use
`vamp context --command "generate mailer" --json` in the framework checkout
to find the planner and its focused tests.

## Where to edit

| Change | File |
| --- | --- |
| Current consent and issue visibility | `app/mailers/digest.blood` |
| HTML body | `app/views/digest/weekly_html.blood` |
| Plain text | `app/views/digest/weekly_text.blood` |
| Registry and fictional preview binding | `config/mail.blood` |
| Job binding | `config/jobs.blood` |
| Rollback, revoked consent, hidden content, replay and transient failure | `test/digest_mailer_tests.blood` |

The default subject is a fixed single line. Keep user strings in the body.
The helper accepts one ASCII mailbox per address and a dotted domain.
It rejects display names, recipient lists, empty labels and control
characters. Keep text and HTML bodies under 64 KiB each. Use typed HTML
to escape inserted text exactly once.

## Immediate and queued delivery

In tests create a `vamp_web.RecordingMail.new()` and pass it by mutable
borrow to `deliver_digest` with a stable key and the latest
`vamp_web.MailTarget`. Read `mailbox.messages()` after the call. Set
`vamp_web.RecordingMail.new(1)` to fail the first eligible attempt. Repeating a
successful key with different content is rejected.

The queued example expects a subscription row. Generate the example
resource or change the lookup to query your existing data model.

```text
vamp generate resource DigestSubscription address:str title:str consent:bool=false visible:bool=false
vamp db migrate
vamp jobs work --queue mail --once
vamp jobs list --queue mail --json
```

Inside the transaction that changes the application, call
`enqueue_digest_mail(tx, subscription_id, mut pending, "weekly:2026-12-26:7")`.
Use a key unique to the issue and subscription. Dispatch pending events
only after commit. The queue contains only the subscription ID. On
delivery the generated SQLite handler reloads the address, title,
consent and current visibility. A missing table parks the job as
unconfigured. A missing record parks it for inspection. Revoked
consent or hidden content finishes without a delivery.

The worker retains only the job and source IDs in `vamp_job_effects`
after a recorded delivery. It keeps no message body after the process
exits. The recording effect and job progress share the application
transaction. The CLI never connects to an email provider. A future
external adapter will need explicit timeouts, retry classification,
provider idempotency and isolated transport tests.
