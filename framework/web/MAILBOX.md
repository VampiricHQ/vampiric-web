# Inbound mail fixtures

From an application with private storage installed, preview the change, install
the mailbox and run the generated test.

```sh
vamp generate storage
vamp generate mailbox Replies --dry-run --json
vamp generate mailbox Replies
vamp db migrate
vamp test test/replies_mailbox_tests.blood
```

The generator registers `replies@example.invalid` in `config/mailboxes.blood`
and a `RouteReplies` job in `config/jobs.blood`. Each new mailbox reuses the
application's receipt migration. No public route, network ingress or MIME
parser ships with this adapter. Do not decode HTTP input into a
`vamp_web.MailFixture`. Its verification flag simulates a provider in a local
test and cannot establish trust on the public internet.

The optional [mail ingress trial](../../extensions/vamp_mail_ingress/README.md)
checks a signed fixture before decoding its multipart body. It also checks
the account, recipient and conversation before storing a reply.

## Delivery and routing

* Call `vamp_server.receive_fixture(app_mailboxes(), app_jobs(), fixture, grant, now)`
  with Unix seconds, a pre-parsed fixture and a separate `vamp_web.MailPermit`.
  Supply the grant from application-owned state. Never construct it from the
  envelope. One registered recipient, a verified fixture, a matching grant,
  at most eight attachments and at most 1 MiB combined input are required.
* File storage completes before one transaction stores a unique provider and
  delivery ID, links the private objects and queues the routing job. The
  return value is the committed receipt ID. Replays do not create another job.
  The private receipt uses an internal owner namespace, outside the public
  attachment download range. Periodically reclaim abandoned uploads as
  described in [private storage](STORAGE.md).
* The worker runs with `vamp jobs work --queue inbound`. Customize
  `handle_replies_mailbox` in `app/mailboxes/replies.blood` and keep database
  work in its transaction. Recheck the application grant for each affected
  record. The generated handler rejects all changes. Return `.Delivered` only
  when authorized work has succeeded, or `.Rejected` or `.Failed` with no
  changes. Fail the transaction for a transient error after a partial write.
* Schedule `vamp_server.expire_inbound(now, retention_seconds)` to remove
  retained sender and recipient addresses and enqueue private file purges.
  Each call handles up to 50 receipts. Unprocessed expired messages become
  rejected. The delivery ID and outcome remain for deduplication. Run
  `vamp jobs work --queue default` for the purge jobs.
