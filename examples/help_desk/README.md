# Lamp repair desk

Ash sends a photo of a faulty lamp. The assigned team adds a private
note, replies by email and closes the ticket after Ash confirms the fix.
The email provider, addresses, accounts and recordings are fictional.

## Repeat the journey

Use Blood 0.0.30 and Vamp CLI 0.0.19. Set `VAMP_CLI` to the absolute CLI
executable if needed. Cache the pinned dependencies of
[webhooks](../../extensions/vamp_webhooks/README.md) and
[media](../../extensions/vamp_media/README.md). Run this from `framework/`.

```sh
blood test --frozen --engine native test/help_desk_tests.blood
```

The [trial](../../framework/test/help_desk_tests.blood) creates a new
SQLite app, copies these editable files and registers the [routes](config/routes/tickets.blood),
[schema and seed](database/changes/001_desk.blood) and two record jobs.
It adds local source packages for webhooks, media,
[mail ingress](../../extensions/vamp_mail_ingress/README.md) and
[notifications](../../extensions/vamp_notifications/README.md). The
[release helper](../../framework/test/application_trial_tests.blood)
checks the app, runs its own [ticket test](test/tickets_tests.blood),
builds a release and moves the package. The release runs the server and
`jobs once` on loopback without the CLI or compiler on its path.

## Follow the ticket

1. The trial provisions a random mailbox key and independent random
   sessions in the disposable database. A signed request to
   `/mail/receive` stores the provider receipt and queues only its ID.
   The [mail worker](app/jobs/receive_mail.blood) requires both an active
   provider principal and a matching address. A sender string never grants
   web access.
2. The provider supplies the opening text and a separate base64 PNG.
   The trial withholds approval once, then records approval for the exact
   customer, message and image digest. The next delivery opens the ticket.
   The [reader](app/data/ticket.blood) checks the current session, team
   and review again for `/tickets/1/image`. Removing approval hides the
   URL and denies further reads.
3. In the [ticket view](app/pages/tickets.blood) Ash selects email. A
   staff member saves a private note and replies publicly. A stale
   submission returns 409. Only the public reply can publish a notification.
   The [recording worker](app/jobs/record_reply.blood) resolves the current
   preference and recipient before saving the delivery. The default inbox
   option is exercised separately in the generated app.
4. The next delivery carries the original MIME reply. Its parent must be
   a recorded message in the customer's open conversation. Replaying
   the receipt or rewrapping the same Message-ID leaves one follow-up.
   A staff member closes the case. The customer sees the public
   conversation without staff notes.

This example uses one mailbox, local sessions, a trusted review fixture
and one PNG of at most 16 KiB and 256 by 256 pixels. The provider
normalization, media review and delivery are local fixtures. A live
service would need its own identity verification, isolated image review,
receipt retention and provider integration.
