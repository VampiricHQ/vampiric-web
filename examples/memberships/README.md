# Public events and checkout in a fresh Vampiric app

Follow two workflows through a Rails-style directory tree. A visitor can browse one organization's public events and download a calendar entry. A signed Stripe Connect webhook records a checkout and queues a review job. **A webhook never activates a membership here.**

This is a sandbox exercise. All fixtures are fictional and the tests use in-memory SQLite and HTTP stubs. Blood 0.0.30's TLS and crypto are pre-alpha. Keep production identities, payment requests, real webhook traffic and email off this example.

## Check an independent subscription review

The [optional billing example](billing/reconcile.blood) takes the review one step further. It reads a separate test checkout and subscription snapshot, then compares them with the expected order. A matching trial or paid period admits an existing member until the end of that period. A cancellation, refund or overdue period denies access. The rule belongs to this example.

Run `blood test --frozen --engine native test/billing_tests.blood` from the checkout's `framework/` directory. The [disposable consumer](../../framework/test/fixtures/billing/consumer_tests.blood.in) reuses the checkout migration below, the Web queue and the local [webhook](../../extensions/vamp_webhooks/README.md) and [billing](../../extensions/vamp_billing/README.md) packages. Its Stripe requests use an HTTP stub. The independent subscription records are fictional. The base exercise below retains its review-only worker.

## Build the exercise

[Install Vamp CLI](https://vampiric.dev/cli/#install) and put `~/.local/bin` on your `PATH`.

Run from the Vampiric Web checkout root on Linux with Blood 0.0.30, Clang, Git and `patch`. This creates a new application under a fresh temporary directory. The first package fetch needs GitHub access. The exercise uses the exact app name `memberships` and starts with the queue as migration 001.

```sh
repo="$PWD"
sample="$repo/examples/memberships"
vamp version
trial=$(mktemp -d)
cd "$trial"
vamp new memberships --local "$repo/framework/web"
cd memberships
vamp generate job ReconcileCheckout
blood pkg add github:VampiricHQ/vamp_stripe@v0.0.1 --caps Clock,Fs,Net,Process,Random,Scheduler
blood pkg add github:VampiricHQ/vamp_resend@v0.0.1 --caps Clock,Fs,Net,Process,Random,Scheduler
blood pkg add github:VampiricHQ/vamp_pagination@v0.0.1
blood pkg add github:VampiricHQ/vamp_filters@v0.0.1
blood pkg add github:VampiricHQ/vamp_calendar@v0.0.1
blood pkg add github:VampiricHQ/vamp_archive@v0.0.1
blood pkg add github:VampiricHQ/vamp_throttle@v0.0.1 --caps Clock,Fs,Stdio
blood pkg add github:VampiricHQ/vamp_markdown@v0.0.1
patch --dry-run -p1 < "$sample/register.patch"
cp -R "$sample/app" "$sample/config" "$sample/database" "$sample/test" .
patch -p1 < "$sample/register.patch"
blood check --frozen
vamp doctor
vamp check --lint
vamp test
vamp db prepare
vamp db seed
vamp routes
vamp context Event
vamp ci --parallel 2
```

The [registration patch](register.patch) edits the generated app, including the job's initially disabled handler. Apply it once to the clean app. A subsequent generation of the same job should report the app-owned edit. The extension code stays in independently pinned repositories. The six packages beyond Stripe and Resend add no HTTP clients.

## Browse public events

Run `vamp test test/events_tests.blood` to exercise the [request tests](test/events_tests.blood). The seed command adds two fictional organizations and four events. It can be run twice without adding duplicates. The database starts empty until you explicitly seed it.

Try `vamp test test/events_tests.blood --watch` while changing the reader. The list accepts a case-sensitive title search such as `/events?q%5Btitle_cont%5D=workshop`. The next-page link keeps the search terms. The public query cannot change the host, visibility or ordering.

In the app directory, allow the two fictional hosts for this development server. The default profile only allows loopback names.

```sh
VAMP_HOSTS=orchard.test,studio.test vamp server --port 3000
```

In a second terminal use the exact test hosts below. No DNS changes are needed.

```sh
curl -i -H 'Host: orchard.test' http://127.0.0.1:3000/events
curl -i -H 'Host: orchard.test' http://127.0.0.1:3000/events/open-house
curl -i -H 'Host: studio.test' http://127.0.0.1:3000/events/open-house/calendar
curl -i -H 'Host: studio.test' http://127.0.0.1:3000/events/grafting/calendar
```

The first page shows two Orchard events. Follow **More events** for the third. The two workshops start at the same time, so the next page uses both the UTC start and the unique ID. Both organizations have an `open-house` slug. The Studio calendar must contain `Studio tour`, and the final request must return 404 because the grafting workshop belongs to Orchard.

| Responsibility | File |
| --- | --- |
| Map the index, detail and calendar routes | [config/routes/events.blood](config/routes/events.blood) |
| Select the active organization and restrict every reader to public events | [app/data/event.blood](app/data/event.blood) |
| Decode `public_events_page` and export one UTC event | [app/actions/events.blood](app/actions/events.blood) |
| Render the list, next link and detail | [app/pages/events.blood](app/pages/events.blood) |
| Inspect tenant and slug uniqueness and the public event index | [database/changes/003_create_events.blood](database/changes/003_create_events.blood) |

The reader includes kept, published events with a publication timestamp, public visibility and an end strictly after the current time. It includes an event already in progress. The sample applies this same rule to list, detail and calendar downloads. For apps with past events, cancellations or member access, keep those paths on Rails until their separate policies have tests. The sample stores fixed-width UTC seconds. The seeded events expire in May 2030. Only the two exact hosts are accepted. The sample omits custom domains, private previews, ticket sales and named-zone calendars.

## Follow a Stripe request

The controller verifies the exact bytes, a service reads the session ID and the model resolves the local checkout by account and session together. One SQL transaction stores a receipt and enqueues a record ID. The worker flags the selected checkout for review.

| Responsibility | File or command |
| --- | --- |
| Inspect the new endpoint | `vamp routes` shows `POST /webhooks/stripe` registered in `config/routes.blood` |
| Check the signature and return status | [app/actions/webhooks/stripe.blood](app/actions/webhooks/stripe.blood) |
| Decode the verified snapshot | [app/services/commerce/receive_checkout.blood](app/services/commerce/receive_checkout.blood) |
| Match the account and session, deduplicate events and queue work | [app/data/checkout.blood](app/data/checkout.blood) |
| Review local IDs, tenant binding and unique keys | [database/changes/002_create_checkouts.blood](database/changes/002_create_checkouts.blood) |
| Run the local effect in a leased job | `app/jobs/reconcile_checkout.blood` in the generated application |
| Test replay, rollback and the two-tenant boundary | [test/stripe_tests.blood](test/stripe_tests.blood) |
| Inspect an outbound subscription request | [test/start_checkout_tests.blood](test/start_checkout_tests.blood) |
| Exercise a named list, ICS archive, rate-limited mail and a guide | [test/extensions_tests.blood](test/extensions_tests.blood) |

Run `vamp test test/stripe_tests.blood` to repeat the signed request and worker checks. The test seeds two organizations with the same session ID on different connected accounts. Only one should be flagged. A missing checkout or unavailable queue returns 503 so delivery can be retried. Failure to enqueue rolls the receipt back.

## Schedule recurring events

The optional [reminder example](calendar/reminders.blood) uses the [recurrence package](../../extensions/vamp_recurrence/README.md) to plan notifications in a venue's time zone. Run `blood test --frozen --engine native test/recurrence_tests.blood` in `framework/` to try a reschedule during delivery. The test copies this example into a separate consumer. The basic membership starter keeps its original calendar dependencies.

## Boundaries

* The route needs a server-supplied `VAMP_SECRET_STRIPE_WEBHOOK` and stays unavailable without it. The tests inject a fictional value directly. The app accepts up to 64 KiB per request, below the library's 1 MiB verifier cap. Review that ceiling against actual event sizes.
* Only test-mode Connect snapshot events for `checkout.session.completed` enter this workflow. The example stores identifiers and leaves full provider payloads out of jobs and logs. Keep receipts for the replay period. The idempotency constraint is scoped to connected account and event ID.
* Outbound Checkout is demonstrated in a test. A real application must persist the authorized order and its account/session mapping, arrange reconciliation of early deliveries and verify currency, totals, payment status and refunds before granting access. No public purchase endpoint, live worker transport or production account is configured.
* The package tests also demonstrate a ZIP archive, a guide and a rate-limited mail stub. The public download serves only the selected event. See the [extension catalog](../../extensions/README.md) for available integrations.

## Race for a seat in two workspaces

The [workspace exercise](workspaces/) uses its own fresh app so account activation, changing a subscription and accepting an invitation can be tested separately. Use Blood 0.0.30, cached packages and an absolute `VAMP_CLI` path to the matching local development build. From `framework/` run

```sh
blood test --frozen --engine native test/membership_service_tests.blood
```

The [recipe and acceptance test](../../framework/test/membership_service_tests.blood) generate `memberships` with `--no-seo --local /absolute/path/to/web/framework/web`. They register the [routes](workspaces/config/routes/workspaces.blood), the Workspace handler, migration `create_workspaces_001()` and `workspace_seed()`. The local Audit and Billing 0.0.1 packages each receive Clock, Fs and Stdio. Permissions uses the 0.0.1 Git pin. The signed checkout exercise above stays independent.

One enrolled owner can switch between Orchard and Meadow with the same device. The [seat policy](workspaces/app/data/workspace.blood) checks membership on each read and replay. It compares test provider terms with the order for that workspace and checks the end of its trial or paid period. Opening the second workspace cannot extend the first plan. Two invitees race for Orchard's last seat. [Removal](workspaces/app/admin/membership.blood) must leave one audited change, even on retry. The teammate's account and device stay active while the workspace denies further reads.

The private fixture supplies the test clock and fictional provider snapshots. Account enrollment and invitation delivery are supplied by the harness. No live charges, authentication service or outbound email are configured.
