# Extension roadmap

Start with the [reviewed catalog](../extensions/README.md#extension-catalog) for `vamp add` or the [local source packages](../extensions/README.md#local-source-packages) to try an adapter in a disposable app. A checked brief records the tested scope. See the [ecosystem comparison](../extensions/ECOSYSTEM.md) for familiar equivalents.

- [x] Publish 25 independent Blood packages at v0.0.1 and add editable starters, offline previews and package guides to [Vamp CLI 0.0.22](https://github.com/VampiricHQ/cli/releases/tag/v0.0.22). X01 covers a separate development workflow for the existing Image package. X20 and X21 each supply two new packages.

Use the [Rails engine](https://guides.rubyonrails.org/engines.html), [Gatsby plugin](https://www.gatsbyjs.com/docs/plugins/) and [Nuxt module](https://nuxt.com/modules) ecosystems to find useful workflows. Keep optional capabilities independently pinned. Web owns shared contracts and the integration tests below. Each runtime package owns its Blood API, adapters, fixtures and [setup declaration](../CONTRIBUTING.md#extension-setup). [Vamp CLI](https://github.com/VampiricHQ/cli) owns reviewed setup, grants and starters. Vampiric.dev lists verified revisions. Apps own business rules and database changes.

| App need | Extension trials | Further candidates |
| --- | --- | --- |
| Project maintenance | [X01 upgrades and removal](#x01-upgrade-and-remove-extensions-without-losing-app-edits), [X02 themes](#x02-share-a-theme-between-independently-editable-sites) | Component previews, accessible field groups, icon sets and local font subsets |
| Publishing | [X03 local documents](#x03-turn-local-documents-into-typed-content), [X04 CMS sources](#x04-import-incremental-snapshots-from-a-headless-cms), [X05 feeds](#x05-publish-feeds-and-localized-discovery-files), [X06 search](#x06-search-a-static-publication-and-a-private-directory) | WordPress, Contentful, Sanity and Strapi adapters, syntax highlighting, translation catalogs and social image cards |
| Staff and access | [X07 audit](#x07-audit-administrative-changes-and-bulk-actions), [X08 identity](#x08-add-a-second-sign-in-method-to-an-organization) | Directory provisioning, organization SSO, approval queues, moderation and data retention |
| Clients and partners | [X09 OpenAPI](#x09-describe-a-public-http-api-for-outside-clients), [X10 webhooks](#x10-receive-and-deliver-webhooks-reliably), [X24 GraphQL](#x24-expose-an-optional-graphql-reader) | OAuth client grants, scoped service credentials, import mappings and change feeds |
| Payments and orders | [X11 billing](#x11-reconcile-subscriptions-and-entitlements), [X12 carts](#x12-quote-a-cart-and-reserve-inventory) | Tax quotes, shipping rates, inventory sync, marketplace settlement and additional payment providers |
| Messaging | [X13 notifications](#x13-deliver-notifications-through-an-inbox-and-email), [X14 mailbox](#x14-turn-inbound-email-into-a-threaded-reply) | SMTP, inbound provider adapters, SMS, Web Push, digests, mailing lists and suppression sync |
| Files, events and data | [X15 private media](#x15-resume-a-private-media-upload-and-publish-approved-variants), [X16 scheduling](#x16-schedule-recurring-events-in-local-time), [X17 reports](#x17-import-a-spreadsheet-extract-and-export-a-scoped-report), [X23 maps](#x23-find-nearby-listings-with-an-accessible-list-fallback) | Malware scanning adapters, captions and video previews, PDF rendering, charts, spatial search and address lookup |
| Interactive services | [X18 presence](#x18-show-who-is-present-in-a-shared-workspace), [X19 shared caches](#x19-share-a-cache-and-request-budget-across-processes), [X20 operations](#x20-export-service-telemetry-and-inspect-queued-work) | Cross-process pub/sub adapters, error trackers, metrics exporters and database-specific connection diagnostics |
| Personalization and AI | [X21 flags and consent](#x21-roll-out-a-feature-and-measure-voluntary-usage), [X22 retrieval](#x22-answer-questions-from-permitted-documents) | Experiment analysis, privacy-aware analytics, vector indexes and approved tool integrations |

Each row's last column is a backlog of **independent** follow-ups. Give each adapter a consumer, explicit grants and a failure case when promoting it to a numbered brief. Reuse Blood's libraries first, including `sql.pg`. Keep the existing test runner and explicit registration. Exercise optional database adapters against the same model tests where their capabilities overlap.

Use Blood 0.0.30. Test each package in isolation, then with a disposable consumer. Run the integration suites from `framework/`. Use fictional data, local services or recorded responses. Report native dependencies, unsupported targets and hosted trials separately. Passing a fixture never enables a production provider.

Browser trials need matching Chromium and ChromeDriver binaries. For X06 and X18 set `VAMP_BLOOD_WEB` to the absolute path of the [pinned Blood Web checkout](../framework/web/ISLANDS.md#build-the-island-examples). Check for skipped cases when a dependency or service is missing.

## X01 Upgrade and remove extensions without losing app edits

- [x] The development CLI's [Image workflow](../extensions/README.md#upgrade-or-remove-image) passed the [offline release trial](../framework/test/extension_lifecycle_tests.blood) with a shared dependency and an edited starter.

**Requires** P03 P05 G07

**Files** [Installation guide](../extensions/README.md), CLI extension registry and receipts, new `framework/test/extension_lifecycle_tests.blood`.

1. Start from the reviewed Image starter. Record compatible Blood, Web, CLI and package versions, required grants, native dependencies and the installed starter revision. Resolve a pair of extensions with a shared dependency against the app lock.
2. Preview an upgrade and removal. Preserve edited starters, shared grants and applied migrations. Explain conflicts before writing, recover from interruption and require separate review for changed setup. Keep skipped setup recoverable.

**Verify** Set `VAMP_CLI` to a development executable that supports `vamp help extension upgrade`. Run `blood test --engine native test/extension_lifecycle_tests.blood`. CLI 0.0.19 reports an unknown command and the trial skips. Compare preview and actual files, repeat offline with cached inputs, reject a conflicting pin without changes, check noninteractive JSON and boot the packaged consumer without the CLI.

**Stop** Preserve manual package installation. Removing code never drops user data.

## X02 Share a theme between independently editable sites

- [x] [Theme package](../extensions/vamp_theme/README.md) and [two-brand trial](../framework/test/theme_tests.blood) verified ordinary CSS, upgrade behavior and script-free Chromium at two widths.

**Requires** P08 W02 I04

**Files** New `vamp_theme` package, [CLI templates](https://github.com/VampiricHQ/cli), `framework/web/assets.blood`, new `framework/test/theme_tests.blood`.

1. Package typed layouts, slots, design tokens and fingerprinted assets using [Nuxt layers](https://nuxt.com/docs/4.x/getting-started/layers) as a workflow reference. Extend `vamp_daisyui` and `vamp_icons` only for missing controls. Keep ordinary CSS usable alone.
2. Resolve named overrides explicitly from base to brand to app. Show each origin, reject cycles and duplicate assets, and preserve one locally customized header across an upgrade.

**Verify** Run `blood test --engine native test/theme_tests.blood`. Build two brands, compare keyboard navigation, labels, focus, contrast and asset requests at narrow and wide sizes. Remove one theme and rebuild the other.

**Stop** Styles cannot install routes or override authorization.

## X03 Turn local documents into typed content

- [x] [Local content package](../extensions/vamp_content/README.md) and [Web integration](../framework/test/content_source_tests.blood) verified with Markdown, structured authors and responsive image references.

**Requires** V08

**Files** New `vamp_content`, existing `vamp_markdown`, [static publishing](../framework/web/STATIC.md), new `framework/test/content_source_tests.blood`.

1. Read Markdown front matter and structured JSON records into declared page and data collections. Track source locations, locale, stable IDs and referenced media. Report missing fields, broken anchors and duplicate slugs together.
2. Let authors insert a named callout or gallery with typed properties. Render through registered Blood views and the existing image adapter. Escape unknown markup and reject executable expressions.

**Verify** Run `blood test --engine native test/content_source_tests.blood`. Move a file, rename a heading, break a reference and repair it. Compare navigation, generated HTML and dependencies against a clean build.

**Stop** Keep the simple Markdown renderer usable without collections or components.

## X04 Import incremental snapshots from a headless CMS

- [x] [CMS adapter](../extensions/vamp_cms/README.md) and [collection trial](../framework/test/cms_source_tests.blood) verified with recorded pages and a fresh embedded Hemocortex app.

**Requires** V08 A03

**Files** New `vamp_cms` source adapter, [Field Notes](../framework/APPLICATIONS.md), new `framework/test/cms_source_tests.blood`.

1. Map a paginated fictional JSON API and the existing Hemocortex reader into the same collection type. Handle bounded pagination, stable upstream IDs, revision checks, deletions and a full refresh when a cursor expires.
2. Commit records, media references and cursor together. Separate draft and public snapshots. Cache a reproducible offline input with credentials removed and support rebuilding without source access.

**Verify** Run `VAMP_TEST_HEMOCORTEX_EMBEDDED=1 blood test --engine native test/cms_source_tests.blood` with Vamp CLI 0.0.19. Repeat a page, interrupt a sync and remove a linked author. Require no partial promotion, identical clean output after recovery and no private bytes in the export.

**Stop** Keep the adapter independent of hosting. Each consuming CMS owns its editorial approvals and publication. Record each external provider separately.

## X05 Publish feeds and localized discovery files

- [x] [Feed package](../extensions/vamp_feeds/README.md) and [mounted Web publication](../framework/test/feed_tests.blood) verified locally in English and French.

**Requires** V08 W06

**Files** New `vamp_feeds`, extend `vamp_seo`, `framework/web/SEO.md`, new `framework/test/feed_tests.blood`.

1. Project one public collection into RSS, Atom and JSON Feed with stable entry IDs, bounded windows, escaped summaries, absolute links and deterministic tie breaking.
2. Use the V02 publication plan and app-supplied translation links to derive canonical URLs, alternate languages, structured article metadata and sitemap entries. Define the behavior for a missing translation.

**Verify** Run `blood test --engine native test/feed_tests.blood`. Parse each output under a subpath. Change a slug, publish two translations and withdraw one. Compare fresh and incremental files, including removal of old links.

**Stop** Exclude private, draft and unlisted entries. Document that downloaded copies persist.

## X06 Search a static publication and a private directory

- [x] [Search package](../extensions/vamp_search/README.md) and [browser trial](../framework/test/search_tests.blood) verified public and private search, Chromium activation and the ordinary HTML fallback.

**Requires** V08 W06

**Files** New `vamp_search`, existing `vamp_filters` and `vamp_pagination`, new `framework/test/search_tests.blood`.

1. Build a bounded, language-specific public index of title, heading, URL and excerpt. Serve a plain alphabetic index alongside the enhanced finder. Declare index and query budgets.
2. Exercise the same query inputs against a small server-side directory. Apply its current model scope before scoring, highlighting or paging. Remove old revisions after a rename or withdrawal.

**Verify** Run `blood test --engine native test/search_tests.blood`. Compare ranked results after a clean build and an edit. Inspect public bytes and query two organizations with equal titles, including empty and overlong queries.

**Stop** Keep private indexes server-side. Defer hosted search adapters until they pass the same visibility cases.

## X07 Audit administrative changes and bulk actions

- [x] [Audit package](../extensions/vamp_audit/README.md) and [staff approval trial](../framework/test/admin_audit_tests.blood) verified with the Web queue, pinned permissions and SQLite.

**Requires** A05 W05 B04

**Files** New `vamp_audit`, extend `vamp_admin` and `vamp_permissions`, [staff example](../examples/staff/README.md), new `framework/test/admin_audit_tests.blood`.

1. Add a reviewable bulk action over a saved filter. Snapshot selected IDs and versions, then recheck membership and permission per item in a resumable job.
2. Record actor, organization, operation and allowlisted changes in the same transaction. Give reviewers a scoped history and counts of applied, skipped and conflicted rows.

**Verify** Run `blood test --engine native test/admin_audit_tests.blood`. Revoke a role halfway through, roll back a write and retry a batch. Require one history entry per committed change and no submitted secrets or foreign rows.

**Stop** Leave retention, reversible operations and which fields can change to the app.

## X08 Add a second sign-in method to an organization

- [x] The [optional account link](../extensions/vamp_signin/README.md) and [two-part trial](../framework/test/identity_adapter_tests.blood) passed locally. Chromium attached and removed a virtual authenticator. The application host still needs a credential bridge and relying-party verifier for real passkeys.

**Requires** A04 A05

**Files** [`vamp_signin`](../extensions/vamp_signin/README.md) combines `vamp_auth` and `vamp_oidc`. See the [identity contract](../framework/web/IDENTITIES.md) and `framework/test/identity_adapter_tests.blood`. The separate `vamp_passkeys` adapter remains a candidate.

1. Exercise an organization-approved issuer alongside local accounts. Bind provider identity to an explicit account after confirmation. Test issuer changes, factor loss, unlinking and user deactivation.
2. Probe a maintained WebAuthn provider with a local authenticator fixture and a Blood-compatible browser host. Reuse account enrollment, recovery and revocation. Report missing platform capabilities explicitly.

**Verify** Run `blood test --engine native test/identity_adapter_tests.blood`. Check two organizations, cancelled enrollment, access after unlinking and a recovery attempt without the required approval. Record browser results separately.

**Stop** No implicit email-based linking, custom cryptography or default live provider.

## X09 Describe a public HTTP API for outside clients

- [x] The [source package](../extensions/vamp_openapi/README.md) and [mounted contract trial](../framework/test/openapi_tests.blood) produced identical exports, matched a write and its validation error, excluded private metadata and identified the consuming list operation when a field was removed.

**Requires** W08

**Files** New `vamp_openapi`, `framework/web/api.blood`, CLI schema output, new `framework/test/openapi_tests.blood`.

1. Export a versioned OpenAPI document from existing route, parameter, error and response declarations. Include operation IDs, pagination, required authorization and examples from public fixtures.
2. Generate offline reference pages and compare the exported operations with a running app. Surface unsupported types at their declaration and show the consuming operation when an update breaks a client.

**Verify** Run `blood test --engine native test/openapi_tests.blood`. Compare two exports byte for byte, exercise success and validation errors on a mounted resource and detect one removed field. Inspect the public specification for private routes.

**Stop** Never infer public types from database columns or maintain a second schema by hand.

## X10 Receive and deliver webhooks reliably

- [x] [Webhooks package](../extensions/vamp_webhooks/README.md) and [Web job consumer](../framework/test/webhook_tests.blood) passed with signed fixtures, SQLite and an idempotent local receiver.

**Requires** B02 A03

**Files** New `vamp_webhooks`, existing Stripe and Resend adapters, [job contract](../framework/web/JOBS.md), new `framework/test/webhook_tests.blood`.

1. Accept verified provider events into a durable inbox with a provider, account and event ID. Couple receipt and enqueue in one transaction. Keep provider verification in its adapter.
2. Add an outbound delivery record for registered destinations, bounded retries, per-attempt status and an authorized replay action. Retain the event ID across retries.

**Verify** Run `blood test --engine native test/webhook_tests.blood`. Drop an acknowledgement, repeat an event across two accounts, reorder two revisions and disable a destination. Check committed jobs and attempt history against a local receiver.

**Stop** Treat delivery as at least once. A receipt alone cannot grant a subscription.

## X11 Reconcile subscriptions and entitlements

- [x] [Billing history](../extensions/vamp_billing/README.md) and [membership review](../examples/memberships/billing/reconcile.blood) verified with a recorded checkout and a fixed clock.

**Requires** X10 A05

**Files** New `vamp_billing`, existing `vamp_stripe`, [membership fixture](../examples/memberships/README.md), new `framework/test/billing_tests.blood`.

1. Extend the review-only checkout example with an app-owned grant decision. Reconcile test provider customer, account, currency, amount and current subscription revision with the expected order.
2. Project trial, paid, overdue, cancellation and refund into a dated history. Recompute entitlements from that history. Make replay and periodic reconciliation converge after missed events.

**Verify** Run `blood test --engine native test/billing_tests.blood`. Reorder renewal and cancellation, repeat a refund and substitute another organization's customer. Compare the final grants to a fresh provider snapshot using a fixed clock.

**Stop** Keep live payments disabled. Price plans, grace periods and permissions belong to the app.

## X12 Quote a cart and reserve inventory

- [x] [Cart package](../extensions/vamp_cart/README.md) and [checkout trial](../framework/test/cart_tests.blood) verified using SQLite, a last-item race and a stubbed Stripe session.

**Requires** D11 W07 X10

**Files** New `vamp_cart`, existing `vamp_stripe`, new `framework/test/cart_tests.blood` and a fictional product catalog.

1. Edit several cart lines in a nested form. Accept item IDs and bounded quantities. Recalculate currency-aware totals, variant availability, discounts and delivery from current server data. Expire old quotes.
2. Reserve stock before sandbox checkout. Correlate payment, expiration and cancellation with the reservation. Make repeated release and fulfillment callbacks safe.

**Verify** Run `blood test --engine native test/cart_tests.blood`. Change a price, race two carts for one variant, expire a hold and deliver a late confirmation. Assert consistent totals, no negative stock and at most one fulfillment.

**Stop** Separate provider adapters from the app's pricing and return policies. No live orders.

## X13 Deliver notifications through an inbox and email

- [x] [Notifications](../extensions/vamp_notifications/README.md) and [Web trial](../framework/test/notification_tests.blood) verified with two SQLite consumer cases and recorded Resend requests.

**Requires** A05 B05

**Files** New `vamp_notifications`, existing `vamp_resend`, `framework/web/mail.blood`, new `framework/test/notification_tests.blood`.

1. Create an unread inbox entry from a committed event. Key each delivery by event, recipient and channel. Track read state across devices and support per-topic preferences.
2. Queue email by reference. Resolve current membership, language, destination and consent when sending. Record outcomes separately so an email failure leaves the inbox readable.

**Verify** Run `blood test --engine native test/notification_tests.blood`. Replay one event, read on another device and opt out before retry. Expect one entry per eligible member, matching counts and no delivery after revocation.

**Stop** Use recording transports. Keep notification text out of public stream payloads.

## X14 Turn inbound email into a threaded reply

- [x] The [mail adapter](../extensions/vamp_mail_ingress/README.md) and [mailbox trial](../framework/test/mail_ingress_tests.blood) verified a signed multipart message, private attachments, replay, revocation and quarantine.

**Requires** B07 X10

**Files** New `vamp_mail_ingress`, existing `vamp_resend`, [mailbox fixtures](../framework/web/MAILBOX.md), new `framework/test/mail_ingress_tests.blood`.

1. Adapt a verified provider envelope and a bounded MIME parser to the existing pre-parsed mailbox contract. Preserve message references, prefer plain text and stage attachments privately.
2. Resolve a reply to one authorized conversation. Quarantine ambiguous recipients, unsupported attachments and unknown senders. Keep automatic responses from generating reply loops.

**Verify** Run `blood test --engine native test/mail_ingress_tests.blood`. Import multipart fixtures, a duplicate, a bounce and an oversized attachment. Expect one accepted reply, no delivery loop and no orphan visible to another account.

**Stop** Keep public ingress disabled without a supported parser and verified provider. A From header cannot authorize access.

## X15 Resume a private media upload and publish approved variants

- [x] The [private media package](../extensions/vamp_media/README.md) and [browser trial](../framework/test/media_adapter_tests.blood) verified interrupted transfers, approval, variants at two widths, revocation and cleanup.

**Requires** B12 B08

**Files** Extend `vamp_s3` and `vamp_image`, [variant worker](../framework/web/VARIANTS.md), new `framework/test/media_adapter_tests.blood`.

1. Transfer a large fixture in bounded parts. Resume against the same immutable upload identity and verify completion before linking. Expire unfinished parts and quarantine content pending review.
2. Generate named sizes only for approved originals. Emit intrinsic dimensions and responsive candidates. Recheck access on private variant requests and retire old variants on replacement.

**Verify** Run `blood test --engine native test/media_adapter_tests.blood`. Interrupt the last part, retry completion, replace the original and revoke access. Verify the chosen image at two browser widths, cleanup and lock duration during transfer.

**Stop** Record stub, disposable object store and browser evidence separately. No assumed Cloud storage.

## X16 Schedule recurring events in local time

- [x] [Calendar companion](../extensions/vamp_recurrence/README.md) and [reminder trial](../framework/test/recurrence_tests.blood) verified using Toronto zone data, the Web scheduler and SQLite.

**Requires** W06 B03

**Files** Extend `vamp_calendar`, [locale support](../framework/web/LOCALES.md), new `framework/test/recurrence_tests.blood`.

1. Represent a weekly series, venue time zone, exclusions and a moved occurrence. Use maintained zone data, explicit policies for skipped and repeated times and a bounded expansion window.
2. Produce stable occurrence keys, calendar revisions and due UTC reminder slots. Reconcile an edited series against already queued reminders. Keep the existing fixed UTC scheduler usable alone.

**Verify** Run `blood test --engine native test/recurrence_tests.blood`. Cross both clock changes, cancel one appointment and replay a scheduling tick. Match the expected instants and calendar entries with no duplicate reminders.

**Stop** Publish the supported recurrence subset. Reject unsupported rules instead of approximating dates.

## X17 Import a spreadsheet extract and export a scoped report

- [x] [Reports package](../extensions/vamp_reports/README.md) and [Web trial](../framework/test/report_tests.blood) verified with job checkpoints and expiring private downloads.

**Requires** D10 B04 B06

**Files** New `vamp_reports`, existing `vamp_archive`, `vamp_filters` and `vamp_pagination`, new `framework/test/report_tests.blood`.

1. Map CSV headings to declared fields. Validate a preview with row and column errors. Use a stable batch key to resume approved imports through the app's normal validation and policy.
2. Export the same filtered rows shown in HTML to a private, expiring CSV. Protect spreadsheet cells from formula interpretation. Allow small reports to use the existing archive adapter.

**Verify** Run `blood test --engine native test/report_tests.blood`. Resume after a partial import, compare report totals with the UI, inspect quoted and multiline cells and deny a download after membership changes.

**Stop** Bound memory, rows and retention. Never infer writable database fields from a heading.

## X18 Show who is present in a shared workspace

- [x] The [presence package](../extensions/vamp_presence/README.md) and [three-tab trial](../framework/test/browser/presence_tests.blood) verified member deduplication, typing expiry, reconnect, revocation and sign-out.

**Requires** A05 R02

**Files** New `vamp_presence`, [connected readers](../framework/probes/connected/README.md), new `framework/test/browser/presence_tests.blood`.

1. Track a bounded set of active members per room using expiring leases. Fold two tabs into one member, renew on activity and publish only the permitted display fields.
2. Model typing as short-lived state. Rebuild presence after reconnect and clear it after sign-out. Keep persisted messages, edits and moderation in app models.

**Verify** Run `blood test --engine native test/browser/presence_tests.blood`. Open three tabs across two accounts, suspend one, expire a lease and revoke access. Compare each browser's roster with a fresh authorized read.

**Stop** A presence event cannot grant membership or stand in for durable message history.

## X19 Share a cache and request budget across processes

- [x] Two [Web servers](../framework/test/shared_store_tests.blood) used the [Redis adapter](../extensions/vamp_redis/README.md) to enforce a shared request budget, bypass a lost cache and withdraw stale pages.

**Requires** B10 B11 A03

**Files** New `vamp_redis`, extend `vamp_throttle`, `framework/web/{cache,conditional}.blood`, new `framework/test/shared_store_tests.blood`.

1. Add independent bindings for public fragments and atomic rate counters. Partition by app, tenant and generation. Specify expiry, capacity and outage behavior for each use.
2. Run two servers against a disposable local store. Drop the connection during withdrawal and during a rate decision. Bypass an unavailable cache and follow the declared denial policy for protected operations.

**Verify** Cache the [pinned Redis image](../extensions/vamp_redis/README.md) and run `VAMP_TEST_REDIS=1 blood test --engine native test/shared_store_tests.blood` with a local Docker daemon. Check combined counts, exact window boundaries, fresh reads after recovery and continued operation of the SQLite-only baseline.

**Stop** No required daemon in a new app. Never move the transactional job queue into the cache.

## X20 Export service telemetry and inspect queued work

- [x] The local [OTLP exporter](../extensions/vamp_otel/README.md) and [private dashboard](../extensions/vamp_job_dashboard/README.md) passed [independent Web trials](../framework/test/operations_tests.blood) with collector loss, access revocation and a repeated retry.

**Requires** P09 B13

**Files** New `vamp_otel` and `vamp_job_dashboard`, existing `vamp_admin`, `framework/web/instrumentation.blood`, new `framework/test/operations_tests.blood`.

1. Map bounded spans, failures and queue measurements into an optional OpenTelemetry exporter. Exercise a local recording collector with a fixed label budget.
2. Mount an independently optional operator view over the queue controls. Link a failed request to its job attempts, preview a retry and record the authorized operator decision. Run each adapter alone.

**Verify** Run `blood test --engine native test/operations_tests.blood`. Lose the collector under load, inspect dropped counts and repeat a retry. Require continued app service, one accepted retry, denial for ordinary users and redacted output.

**Stop** No public dashboard or implicit outbound reporting.

## X21 Roll out a feature and measure voluntary usage

- [x] [Flags](../extensions/vamp_flags/README.md), [analytics](../extensions/vamp_analytics/README.md) and [Web trial](../framework/test/rollout_tests.blood) verified with separate tenant, cache and consent checks.

**Requires** A05 B11

**Files** New `vamp_flags` and `vamp_analytics`, `framework/web/conditional.blood`, new `framework/test/rollout_tests.blood`.

1. Resolve a versioned feature flag from explicit app, tenant and rollout inputs. Keep decisions consistent for one request and shared across HTML and JSON. Provide a safe default and immediate disable switch.
2. Independently record typed, allowlisted usage events only after opt-in. Aggregate locally, honor withdrawal and purge expired records. Keep personalized variants out of shared caches.

**Verify** Run `blood test --engine native test/rollout_tests.blood`. Change the rollout mid-request, switch accounts and revoke consent. Check stable decisions, no cross-account reuse and zero recorded events before consent or after withdrawal.

**Stop** Flags cannot override access policy. Neither package requires the other.

## X22 Answer questions from permitted documents

- [x] [Retrieval package](../extensions/vamp_retrieval/README.md) and [two-tenant trial](../framework/test/retrieval_tests.blood) verified with recorded replies and read-only MCP dispatch.

**Requires** X06 A05

**Files** New `vamp_retrieval`, extend `vamp_llm`, existing `vamp_mcp`, [offline chat fixture](../extensions/README.md#try-chat-offline), new `framework/test/retrieval_tests.blood`.

1. Retrieve a bounded set of passages through the current reader scope. Attach source IDs and revisions, enforce a context budget and refuse to answer without evidence.
2. Stream a recorded reply with cancellation and source links. Recheck access before releasing answer text or citations. Stop delivery on revocation. Permit only explicitly registered tool reads under the same actor.

**Verify** Run `blood test --engine native test/retrieval_tests.blood`. Compare captured requests for two tenants, withdraw a source mid-answer and cancel a stream. Expect no foreign text, invented source link, background request or unintended write.

**Stop** Use a local stub. Documents cannot authorize actions or select a model endpoint. Previously delivered text cannot be recalled.

## X23 Find nearby listings with an accessible list fallback

- [x] [Maps package](../extensions/vamp_maps/README.md) and [Web trial](../framework/test/map_directory_tests.blood) verified with a recorded geocoder, paging and missing tiles.

**Requires** D10 W06

**Files** New `vamp_maps`, existing `vamp_filters` and `vamp_pagination`, new `framework/test/map_directory_tests.blood`.

1. Provide a typed location and distance filter. Validate coordinates and units. Use synthetic venues and a recorded geocoder. Scope results before counting or sorting and use a stable tie breaker.
2. Render accessible result links and an optional map from one result set. Keep approximate public coordinates distinct from private addresses. Preserve filters through paging and direct links.

**Verify** Run `blood test --engine native test/map_directory_tests.blood`. Compare pin and list IDs, equal-distance ordering, a bounding box crossing the date line, unavailable map tiles and denied locations.

**Stop** Never require device location or a live provider for ordinary browsing.

## X24 Expose an optional GraphQL reader

- [x] [Optional GraphQL reader](../extensions/vamp_graphql/README.md) and [Web trial](../framework/test/graphql_reader_tests.blood) verified query budgets and matching HTTP results.

**Requires** W08 D10

**Files** New `vamp_graphql`, `framework/web/{api,associations}.blood`, new `framework/test/graphql_reader_tests.blood`.

1. Bind an explicit set of read operations to typed public projections. Reuse model scopes and association batches. Keep schema fields and error paths traceable to declarations.
2. Limit document size, nesting, query cost, page size and total database work before executing expensive reads. Compare nested results and pagination with the corresponding HTTP API.

**Verify** Run `blood test --engine native test/graphql_reader_tests.blood`. Query two authors with many records under a fixed query budget. Reject over-budget input and confirm hidden rows affect neither counts nor results.

**Stop** Keep GraphQL optional for apps and static collections. Defer mutations and subscriptions until each has a separate authorization and compatibility proof.
