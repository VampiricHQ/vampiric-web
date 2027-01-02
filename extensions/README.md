# Installing Vampiric extensions

A runtime extension is a Blood package. Install it from the generated application's root with Blood 0.0.30. Each repository has its own tests, license, version and installation guide. Select the features you need. For example, to add [Stripe](https://github.com/VampiricHQ/vamp_stripe/tree/v0.0.1) to a fresh app, run

```sh
vamp add stripe --dry-run --json
vamp add stripe
vamp check
vamp test
```

Run `vamp docs extensions` to see the reviewed names. `vamp add stripe` and `vamp add vamp_stripe` select the same dependency. Preview is offline. Applying resolves the pinned tag and checks an isolated app copy before publishing the manifest, lockfile and editable starter together. A second run preserves a customized starter. Check the resolved dependency with `blood pkg why vamp_stripe`. Commit the starter, `package.blood` and `package.lock` together.

For a manual install without a starter, `vamp docs stripe` shows the exact command and grants. For example, use `blood pkg add github:VampiricHQ/vamp_stripe@v0.0.1 --caps Clock,Fs,Net,Process,Random,Scheduler`. Review native code separately before accepting `--allow-ffi`. Use `blood pkg remove vamp_stripe` after removing its call sites. Keep applied migrations intact.

## Animate page navigation

[vamp_transitions v0.0.1](https://github.com/VampiricHQ/vamp_transitions/tree/v0.0.1)
uses native cross-document transitions. Pages keep ordinary links and browser
history. Browsers without support still navigate normally.

With [Vamp CLI 0.0.24](https://github.com/VampiricHQ/cli/releases/tag/v0.0.24),
run `vamp docs transitions` for the offline guide. In an HTML app, preview
`vamp add transitions --dry-run --json`, then run `vamp add transitions`.
This creates the helper in `app/pages/vamp_transitions.blood`.

If you are using Vamp CLI 0.0.23, install the package manually with
`blood pkg add github:VampiricHQ/vamp_transitions@v0.0.1`. Add this helper to
the page namespace in `app/pages/`.

```blood
pub fn page_transitions() -> html.Html {
    vamp_transitions.head(.{}) ?? html.Html.empty()
}
```

Insert `${page_transitions()}` once after the charset declaration in the
shared `<head>`. Run `vamp build --release` and `vamp preview`. Follow a link
to a second page, go Back and repeat with reduced motion enabled. To animate
one illustration across both pages, use the [matching artwork example](https://github.com/VampiricHQ/vamp_transitions/blob/v0.0.1/README.md#carry-matching-artwork).

## Build a documentation site

[Vampiric Docs](https://vampiric.dev/ecosystem/docs/) adds grouped navigation, an outline, Markdown, callouts, steps, code tabs, cards and previous and next links. Use [Markdown alone](https://github.com/VampiricHQ/vamp_markdown/tree/v0.0.1) for a fragment inside your existing layout. Docs supplies the whole reading experience, including an optional search form for a server route.

Use [Vamp CLI 0.0.23](https://github.com/VampiricHQ/cli/releases/tag/v0.0.23) and Blood 0.0.30 to install the [tagged package](https://github.com/VampiricHQ/vamp_docs/tree/v0.0.1) in an HTML app. The starter needs no host grants, FFI, setup prompt or browser JavaScript.

```sh
vamp new guide --static --no-seo --no-wasm
cd guide
vamp docs docs
vamp add docs --dry-run --json
vamp add docs
blood pkg why vamp_docs
```

The CLI creates `app/pages/vamp_docs.blood` and leaves your routes alone. Running `vamp add vamp_docs` selects the same package and preserves edits to an installed starter. In this fresh app, replace the sample in `app/pages/pages.blood` with the following code. In an existing project, adapt the calls to your namespace and routes.

```blood
namespace guide

pub fn site_pages() -> Vec<vamp_docs.Page> {
    extension_docs_pages()
}

pub fn render_site_page(page: vamp_docs.Page, stylesheet: str) -> html.Html
    fails { vamp_docs.Error } {
    extension_docs(page.path, stylesheet)?
}
```

For an older CLI, install the package with `blood pkg add github:VampiricHQ/vamp_docs@v0.0.1` and use the [complete Field Notes example](https://github.com/VampiricHQ/vamp_docs/blob/v0.0.1/examples/pages.blood.in) as `app/pages/pages.blood`. It includes the page list and renderer.

Save the [app tests](https://github.com/VampiricHQ/vamp_docs/blob/v0.0.1/examples/docs_tests.blood.in) as `test/docs_tests.blood`. Run `vamp check`, `vamp lint`, `vamp test`, `vamp build --release` and `vamp preview`. The preview should open to **Quickstart** with a link to **Trail signs**.

### Documentation best practices

- Order pages by the reader's next task. Group related pages together. Supply this one ordered list to the live routes, static exporter and renderer.
- Use durable section IDs. Link to a typed section with a card when a broken destination should stop publication. Check ordinary Markdown links separately.
- Use steps for a sequence and code tabs for alternatives. Include an expected result for each command. Keep essential instructions visible outside expandable answers.
- Apply access rules before creating a site. An excluded page must also be absent from navigation, search and exported files. Leave `search_path` empty on static hosts. The [guide](https://vampiric.dev/ecosystem/docs/#guide) shows how to handle search on a server.
- Check both a wide viewport and the mobile menu. With scripts disabled, navigate from Quickstart to Pack a bag, switch between JSON and CSV with the keyboard, and follow Blue markers to its heading. Rename the destination without updating its card and check for `.MissingTarget`.

To repeat the [browser trial](../framework/test/browser/docs_tests.blood) on Linux, keep the built app and its `dist` together. With Chromium, ChromeDriver and Vamp CLI on PATH, run this from `framework/` using the absolute path to that app's export.

```sh
VAMP_DOCS_DIST=/absolute/path/to/guide/dist blood test --frozen --engine native test/browser/docs_tests.blood
```

## Local setup

Check `vamp help add` for `--setup`. In a build with this option, try `vamp add image --dry-run` in an HTML app to see what will change. Run `vamp add image` to download, check and install the package and starter. At the setup prompt, press **Enter** or type `y` to create `app/images/` for public originals, `tmp/bin/` for the worker and `storage/` for private files. Type `n` to skip. ImageMagick and worker builds remain separate steps.

| Task | Command |
| --- | --- |
| Run setup now or retry after resolving a conflict | `vamp add image --setup` |
| Skip setup even when automatic setup is on | `vamp add image --no-setup` |
| Show the current user’s settings | `vamp settings` |
| Run reviewed setup automatically across projects | `vamp settings auto-run-setup true` |
| Go back to asking in a terminal | `vamp settings auto-run-setup false` |

Setup runs from the app root using the CLI’s reviewed copy of the extension’s [setup.blood](https://github.com/VampiricHQ/vamp_image/blob/main/setup.blood). A declined or failed setup leaves the extension installed. An unchanged installation skips the prompt. JSON, CI and redirected input or output never prompt and skip setup unless explicitly requested or enabled in settings. A dry run never executes setup.

Only Image currently needs these local steps. Other extensions finish without a setup prompt. Their integration steps are listed below. To add local work to an extension, follow the [contribution guide](../CONTRIBUTING.md#extension-setup).

## Upgrade or remove Image

This workflow needs a development CLI with `vamp help extension upgrade`. It covers the reviewed Image starter in an HTML app. Other extensions keep their existing installation procedure. Cache both reviewed tags and their dependencies before offline work.

```sh
vamp extension upgrade image --offline --dry-run --json
vamp extension upgrade image --offline --json
vamp add image --setup --offline
vamp extension remove image --offline --dry-run --json
```

The upgrade checks the manifest, lock, reviewed commit and capabilities. It recognizes the previous Image 0.0.6 pin and the current managed 0.0.7 installation. Review any untracked starter before adopting a legacy install. Commit `.vamp/extensions/image.json` with the application changes. It records the package and tool versions, grants, native prerequisites and digests of the reviewed setup and starters. An upgrade leaves application edits in place. Running local setup is a separate decision.

The removal preview builds a private copy with the changed package graph. Inspect the change list, then run `vamp extension remove image --offline --json` if you want to apply it. Edited starters move under `.vamp/retained/image/` with their original relative paths. Resolve a collision there before trying again. Removal requires a managed receipt. It leaves migrations, uploads, application storage and shared dependencies in place. Keep data migration decisions in the app. See the [release test](../framework/test/extension_lifecycle_tests.blood).

## Local source packages

The following 25 packages have [tagged releases](#extension-catalog) for Vamp CLI 0.0.22. This checkout keeps the sources and tests used by Web’s integration fixtures. Use one copy per app. A generated app with a tagged dependency can skip the steps for copying that package into its workspace.

The [organization sign-in adapter](vamp_signin/README.md) links a verified issuer and subject to an explicitly confirmed local account. The optional browser probe covers authenticator availability and removal only.

The [OpenAPI exporter](vamp_openapi/README.md) reads the compiled version 1 API contract and an explicit publication list. It builds an offline reference and checks for changes to client-visible fields.

The [Markdown importer](vamp_content/README.md), [CMS adapter](vamp_cms/README.md), [feeds](vamp_feeds/README.md) and [search](vamp_search/README.md) each have their own manifest, lock and tests.

Other local packages cover [feature flags](vamp_flags/README.md), [consent-based analytics](vamp_analytics/README.md), [document retrieval](vamp_retrieval/README.md) and [map directories](vamp_maps/README.md). The examples use in-process state, recorded responses or fictional data. See each package for its limits.

The [webhook package](vamp_webhooks/README.md) uses SQLite to persist receipts and delivery attempts. Its [application trial](../framework/test/webhook_tests.blood) binds the Web job queue and uses recorded provider requests.

The [audit package](vamp_audit/README.md) records staff actions with each committed change. The [staff trial](../framework/test/admin_audit_tests.blood) shows how to resume a bulk job after a failure and recheck access before each update.

The [billing package](vamp_billing/README.md) keeps a dated subscription history. The [membership example](../examples/memberships/README.md#check-an-independent-subscription-review) uses independent sandbox evidence to decide access.

The [notification package](vamp_notifications/README.md) separates inbox entries from queued email. The [Web trial](../framework/test/notification_tests.blood) checks current membership and consent before each recorded send.

The [cart package](vamp_cart/README.md) quotes server-side prices and reserves inventory before checkout. The [stationery trial](../framework/test/cart_tests.blood) lets two buyers compete for a final item.

The [calendar companion](vamp_recurrence/README.md) follows weekly venue times across clock changes. The [mail ingress adapter](vamp_mail_ingress/README.md) routes a signed fixture into a private conversation.

Use [presence](vamp_presence/README.md) for short-lived workspace rosters and [Redis](vamp_redis/README.md) for a shared public cache and request limits across servers.

The [OTLP exporter](vamp_otel/README.md) maps bounded service events and queue measurements to an explicitly selected collector. The [private job dashboard](vamp_job_dashboard/README.md) lets an authorized operator inspect a failed delivery and confirm a retry. The [Web trial](../framework/test/operations_tests.blood) runs each package in its own application.

The [media companion](vamp_media/README.md) resumes private uploads and serves approved responsive images. Its local trial combines a disk store, a bounded variant worker and two browser widths.

Use [themes](vamp_theme/README.md) for shared layouts with editable overrides, [reports](vamp_reports/README.md) for resumable CSV imports and expiring downloads, and the [GraphQL reader](vamp_graphql/README.md) for bounded, read-only queries. Each package documents its supported subset.

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen` and `blood test --frozen --engine native` inside the package. To exercise the Web consumers, run the corresponding [integration tests](../roadmap/17-extensions.md) from `framework/` with Blood 0.0.30. The tests copy sources from `../extensions` into temporary directories. In a combined CLI workspace set `VAMP_EXTENSION_SOURCES` to the absolute path of this directory.

## Extension catalog

[Vamp CLI 0.0.24](https://github.com/VampiricHQ/cli/releases/tag/v0.0.24) adds the [page transitions starter](#animate-page-navigation). Explore the [two-page example](https://vampiric.dev/ecosystem/transitions/) and all 50 starters in the [public directory](https://vampiric.dev/ecosystem/).

[Vamp CLI 0.0.23](https://github.com/VampiricHQ/cli/releases/tag/v0.0.23) adds the [Docs starter](#build-a-documentation-site). Run `vamp docs docs` for the offline guide.

[Vamp CLI 0.0.22](https://github.com/VampiricHQ/cli/releases/tag/v0.0.22) adds these 25 packages to the 23 existing CLI starters. Update the installed CLI with `vamp update --cli-only`. In an older app, review `vamp web update --dry-run` before running `vamp web update`. In a matching app, preview an install with `vamp add cart --dry-run --json`, then run `vamp add cart` and `vamp check`. The [extension roadmap](../roadmap/17-extensions.md) describes the application trials.

Use an HTML app for Theme and Job Dashboard. Sign-in needs Botan 3 and Recurrence uses system time zone data. Preview changes to `workspace.blood` for Content, Media, Redis, Retrieval, Sign-in and Webhooks. Commit the workspace grants with the manifest, lock and starter. Installing the package leaves route registration, migration numbers and live services to the app.

| Release | Web trial guide | Install |
| --- | --- | --- |
| [vamp_theme](https://github.com/VampiricHQ/vamp_theme/tree/v0.0.1) | [Site themes](vamp_theme/README.md) | `vamp add theme` |
| [vamp_content](https://github.com/VampiricHQ/vamp_content/tree/v0.0.1) | [Markdown collections](vamp_content/README.md) | `vamp add content` |
| [vamp_cms](https://github.com/VampiricHQ/vamp_cms/tree/v0.0.1) | [Headless CMS sync](vamp_cms/README.md) | `vamp add cms` |
| [vamp_feeds](https://github.com/VampiricHQ/vamp_feeds/tree/v0.0.1) | [Feeds and sitemaps](vamp_feeds/README.md) | `vamp add feeds` |
| [vamp_search](https://github.com/VampiricHQ/vamp_search/tree/v0.0.1) | [Site search](vamp_search/README.md) | `vamp add search` |
| [vamp_signin](https://github.com/VampiricHQ/vamp_signin/tree/v0.0.1) | [Linked sign-in](vamp_signin/README.md) | `vamp add signin` |
| [vamp_audit](https://github.com/VampiricHQ/vamp_audit/tree/v0.0.1) | [Admin audit history](vamp_audit/README.md) | `vamp add audit` |
| [vamp_presence](https://github.com/VampiricHQ/vamp_presence/tree/v0.0.1) | [Live presence](vamp_presence/README.md) | `vamp add presence` |
| [vamp_notifications](https://github.com/VampiricHQ/vamp_notifications/tree/v0.0.1) | [Notifications](vamp_notifications/README.md) | `vamp add notifications` |
| [vamp_mail_ingress](https://github.com/VampiricHQ/vamp_mail_ingress/tree/v0.0.1) | [Incoming mail](vamp_mail_ingress/README.md) | `vamp add mail_ingress` |
| [vamp_billing](https://github.com/VampiricHQ/vamp_billing/tree/v0.0.1) | [Subscription billing](vamp_billing/README.md) | `vamp add billing` |
| [vamp_cart](https://github.com/VampiricHQ/vamp_cart/tree/v0.0.1) | [Shopping cart](vamp_cart/README.md) | `vamp add cart` |
| [vamp_recurrence](https://github.com/VampiricHQ/vamp_recurrence/tree/v0.0.1) | [Recurring events](vamp_recurrence/README.md) | `vamp add recurrence` |
| [vamp_maps](https://github.com/VampiricHQ/vamp_maps/tree/v0.0.1) | [Map directories](vamp_maps/README.md) | `vamp add maps` |
| [vamp_reports](https://github.com/VampiricHQ/vamp_reports/tree/v0.0.1) | [Imports and reports](vamp_reports/README.md) | `vamp add reports` |
| [vamp_openapi](https://github.com/VampiricHQ/vamp_openapi/tree/v0.0.1) | [OpenAPI contracts](vamp_openapi/README.md) | `vamp add openapi` |
| [vamp_graphql](https://github.com/VampiricHQ/vamp_graphql/tree/v0.0.1) | [GraphQL reads](vamp_graphql/README.md) | `vamp add graphql` |
| [vamp_webhooks](https://github.com/VampiricHQ/vamp_webhooks/tree/v0.0.1) | [Webhooks](vamp_webhooks/README.md) | `vamp add webhooks` |
| [vamp_media](https://github.com/VampiricHQ/vamp_media/tree/v0.0.1) | [Private media](vamp_media/README.md) | `vamp add media` |
| [vamp_retrieval](https://github.com/VampiricHQ/vamp_retrieval/tree/v0.0.1) | [Answers with citations](vamp_retrieval/README.md) | `vamp add retrieval` |
| [vamp_flags](https://github.com/VampiricHQ/vamp_flags/tree/v0.0.1) | [Feature flags](vamp_flags/README.md) | `vamp add flags` |
| [vamp_analytics](https://github.com/VampiricHQ/vamp_analytics/tree/v0.0.1) | [Usage analytics](vamp_analytics/README.md) | `vamp add analytics` |
| [vamp_redis](https://github.com/VampiricHQ/vamp_redis/tree/v0.0.1) | [Shared Redis state](vamp_redis/README.md) | `vamp add redis` |
| [vamp_otel](https://github.com/VampiricHQ/vamp_otel/tree/v0.0.1) | [OpenTelemetry export](vamp_otel/README.md) | `vamp add otel` |
| [vamp_job_dashboard](https://github.com/VampiricHQ/vamp_job_dashboard/tree/v0.0.1) | [Job dashboard](vamp_job_dashboard/README.md) | `vamp add job_dashboard` |

### Existing packages

Use `vamp docs NAME` to check the exact package version your CLI installs. The same local setup applies across the versions below.

**Evaluate provider integrations offline.** The pinned compiler's `blood guide packages` describes its TLS and cryptography as unaudited pre-alpha. The Stripe client rejects live API keys. With a live transport, Resend can send real email and a hosted chat provider can receive the entire conversation. Test with `http.Client.Stub` and fictional data.

| Repository | Current scope | App integration |
| --- | --- | --- |
| [vamp_mcp](https://github.com/VampiricHQ/vamp_mcp/tree/v0.0.1) | Explicit JSON-RPC tool declarations, scalar inputs and a stateless HTTP or stdio dispatcher | Mount the generated service after checking caller access. It denies calls by default. |
| [vamp_mysql](https://github.com/VampiricHQ/vamp_mysql/tree/v0.0.1) | Prepared statements, transactions and savepoints with MariaDB Connector/C 3.x | Bind the configured `sql.Db` on a worker. Review migration SQL and connection lifetime. |
| [vamp_mongodb](https://github.com/VampiricHQ/vamp_mongodb/tree/v0.0.1) | Replace, fetch and delete keyed BSON records with libmongoc2 | Use a dedicated collection. Initialize the driver before workers start and shut it down after they stop. |
| [vamp_auth](https://github.com/VampiricHQ/vamp_auth/tree/v0.0.2) | Verify existing bcrypt passwords, TOTP and single-use backup codes with Botan 3 | Implement Directory, atomic claims and session storage. The live controller stays disabled until configured. |
| [vamp_oidc](https://github.com/VampiricHQ/vamp_oidc/tree/v0.0.2) | Experimental OpenID Connect with S256 PKCE and Botan 3 | With a CLI listing `oidc`, run `vamp add oidc`. Configure a test issuer and public client in `app/services/vamp_oidc.blood`. The [v0.0.1 starter](https://github.com/VampiricHQ/vamp_oidc/tree/v0.0.1) uses a pinned key. Discovery and automatic key rotation require v0.0.2. |
| [vamp_permissions](https://github.com/VampiricHQ/vamp_permissions/tree/v0.0.1) | Tenant and owner rules, explicit denials, collection predicates | Resolve current membership in a policy. Apply the same scope to reads, mutations and delivery. |
| [vamp_admin](https://github.com/VampiricHQ/vamp_admin/tree/v0.0.1) | Resource registration and HTML lists, detail, create, edit and delete forms | Register only the routes you need. Check scope and writable fields in the controller. |
| [vamp_daisyui](https://github.com/VampiricHQ/vamp_daisyui/tree/v0.0.1) | Typed form controls, validation, alerts, badges and tables | Recompile the updated Tailwind recipe into `public/assets/vamp.css` before `vamp assets build`. |
| [vamp_sqlite](https://github.com/VampiricHQ/vamp_sqlite/tree/v0.0.1) | Optional native SQLite and experimental multi-writer VFS | Keep generated apps on their built-in SQLite default. Evaluate concurrency on an isolated local file with identical connection settings. |
| [vamp_hemocortex](https://github.com/VampiricHQ/vamp_hemocortex/tree/v0.0.1) | Experimental embedded database or loopback client | Preview the workspace grants with `vamp add hemocortex --dry-run`. Choose a separate local file or a trusted loopback service. Existing SQLite data stays in place. |
| [vamp_stripe](https://github.com/VampiricHQ/vamp_stripe/tree/v0.0.1) | Test-mode Checkout for payments and subscriptions, Connect account headers, portal sessions, refunds and signed snapshot events | Bind credentials in configuration. Keep order checks, event deduplication and job enqueue in app code. |
| [vamp_resend](https://github.com/VampiricHQ/vamp_resend/tree/v0.0.1) | Idempotent single-recipient email and Svix webhook verification | Recheck consent in the worker. Retain the delivery key on retry. |
| [vamp_s3](https://github.com/VampiricHQ/vamp_s3/tree/v0.0.1) | Signed binary uploads, reads and deletes on an S3-compatible HTTPS endpoint | Review the `S3Storage` adapter in `app/services/vamp_s3.blood`. Keep the bucket private, verify conditional creates and test with `http.Client.Stub`. |
| [vamp_pagination](https://github.com/VampiricHQ/vamp_pagination/tree/v0.0.1) | Named page parameters, bounded offsets, forward keysets and escaped HTML links | Parse in the controller and bind the cursor after tenant scoping in the model. |
| [vamp_filters](https://github.com/VampiricHQ/vamp_filters/tree/v0.0.1) | Allowlisted text, boolean and integer search filters with typed results | Bind each value as data in a scoped query. Preserve the decoded filter pairs in pagination links. |
| [vamp_calendar](https://github.com/VampiricHQ/vamp_calendar/tree/v0.0.1) | UTC iCalendar feeds, revisions and cancellations | Authorize the events before export. Keep each event UID stable. |
| [vamp_archive](https://github.com/VampiricHQ/vamp_archive/tree/v0.0.1) | Small in-memory ZIP files of UTF-8 documents | Redact exports before packaging. Gate every download. |
| [vamp_throttle](https://github.com/VampiricHQ/vamp_throttle/tree/v0.0.1) | Shared SQLite request counters by policy, tenant and opaque subject | Install the counter migration, enforce before sensitive actions and schedule pruning. |
| [vamp_icons](https://github.com/VampiricHQ/vamp_icons/tree/v0.0.1) | Vampiric Icons as embedded SVG images with optional motion | With a CLI listing `icons`, run `vamp add icons`. Use `extension_icon("bat")` beside text or `extension_icon("night-search", alt: "Search", size: 18)` in a view. |
| [vamp_image](https://github.com/VampiricHQ/vamp_image/tree/v0.0.7) | Responsive images and private variants | Run `vamp add image` and accept [local setup](#local-setup). Put public originals in `app/images/` and pass the active manifest to `extension_image`. The [v0.0.4 starter](https://github.com/VampiricHQ/vamp_image/tree/v0.0.4) handles JPEG, PNG and WebP. For AVIF use v0.0.7 with the matching CLI and libavif tools. |
| [vamp_markdown](https://github.com/VampiricHQ/vamp_markdown/tree/v0.0.1) | Markdown guides, tables, headings, lists and restricted links | Render to typed HTML in a view. Raw markup becomes escaped text and images retain only their labels. |
| [vamp_docs](https://github.com/VampiricHQ/vamp_docs/tree/v0.0.1) | Documentation sites with navigation, section links and code tabs | Run `vamp add docs` in an HTML app and [connect the starter](#build-a-documentation-site) to the page list and renderer. |
| [vamp_seo](https://github.com/VampiricHQ/vamp_seo/tree/v0.0.1) | Canonical links, social previews, XML sitemaps and robots.txt | [Set page metadata and audit the result](../framework/web/SEO.md). HTML starters with `--no-seo` support include the adapter by default. Existing apps can run `vamp add seo`. |
| [vamp_llm](https://github.com/VampiricHQ/vamp_llm/tree/v0.0.2) | Text chat with OpenAI Chat Completions, Anthropic Messages, compatible gateways or local Ollama | [Try the generated service offline](#try-chat-offline). Keep endpoints, models and credentials under server control. |

## Try chat offline

Start in a generated app. The installer adds `app/services/vamp_llm.blood` with separate helpers for hosted chat and Ollama. It leaves routes and credentials unchanged.

```sh
vamp add llm --dry-run --json
vamp add llm
```

If your app already pins `v0.0.1`, the installer stops for review. Update the dependency to `v0.0.2` and refresh the lockfile with `blood pkg lock`. Existing Ollama calls still work. To add hosted chat, merge the [new service example](https://github.com/VampiricHQ/cli/blob/main/add_starters.blood) into your existing starter.

To try the hosted helper without a provider account, save this test as `test/chat_tests.blood`. Replace `garden` with your app's namespace. Run `vamp test test/chat_tests.blood` to verify the reply without making a network request.

```blood
namespace garden

test "draft a support reply offline" {
    provide { vamp_web.Secrets.Memory([("VAMP_SECRET_LLM", "fictional")]), http.Client.Stub(.{}) } {
        http.ClientStubCtrl.on_post("/v1/chat/completions", 200,
            r#"{"choices":[{"message":{"role":"assistant","content":"Which browser are you using?"},"finish_reason":"stop"}]}"#)
        let reply = extension_hosted_chat([.{ role: .User, content: "The page is blank." }])?
        assert reply.content == "Which browser are you using?"
        assert http.ClientStubCtrl.request_count() == 1
    }
}
```

Choose how the app will send messages.

* **Hosted chat.** The starter calls `vamp_llm.chat_with(provider, api_key, messages)` with a fictional HTTPS endpoint and model. Edit both in the service. Use `.OpenAI` for Chat Completions or `.Anthropic` for Messages. For a compatible gateway, use its full URL for the chosen protocol. Declare only the name `VAMP_SECRET_LLM` in `config/credentials.json` and supply the value through the host's [credential manager](../framework/web/CONFIG.md#declare-names-only). Provide `vamp_web.Secrets.Process` and an HTTP client where you call the service. Keep member data out of prompts.
* **Local Ollama.** The `extension_chat(model, messages)` helper uses an injected HTTP client without a key. For a trusted daemon at `127.0.0.1:11434`, `vamp_llm.loopback_chat` supplies a client for that address. Disable the daemon's cloud features to keep prompts local.
* **A different API.** Implement [`vamp_llm.Adapter`](https://github.com/VampiricHQ/vamp_llm/blob/v0.0.2/adapter_tests.blood) to translate credentials, requests and responses. Pass the adapter to `vamp_llm.chat_using`. The package handles transport and response limits.

## Choose a database and object store

SQLite remains the generated app default. Preview `vamp add postgres --dry-run`, then run `vamp add postgres`. This installs Blood’s `sql.pg` driver, grants it access to `pg` in `workspace.blood`, and adds a connection example in `app/services/vamp_postgres.blood`. Track those changes with `package.blood` and `package.lock`. Choose where to bind the pool and plan data migration separately.

[The journal](../framework/journal/config/app.blood) demonstrates a PostgreSQL pool through Blood’s `sql.pg.Open`. The loopback fixture disables TLS. Keep certificate and hostname verification enabled for a remote server. Run `VAMP_TEST_PG=1 blood test --engine native journal/test/adapter_tests.blood web/database_pg_tests.blood` from the framework workspace with the PostgreSQL server tools on PATH.

For MySQL or MongoDB, review the native dependency first. Both connectors can open network connections outside Blood’s capability checks. `vamp add mysql` and `vamp add mongodb` install a library and a service starter. Choose where to bind them. SQL dialect conversion, data migration and replacing the default generator’s SQLite setup are separate changes.

For [Amazon RDS](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_CommonTasks.Connect.html), match the database engine, endpoint and CA to the driver. Verify the connection, failure behavior and migrations on an isolated instance before deployment. Local engine tests do not establish compatibility with Aurora, IAM authentication or DocumentDB. For S3, review [the storage provider](https://github.com/VampiricHQ/vamp_s3) and use a disposable bucket. Web 0.0.19 holds a database write transaction while sending bytes. The local [staging changes](../framework/web/STORAGE.md#keep-an-upload-through-form-errors) move transfer outside that transaction. The pinned S3 adapter lacks enforceable direct grants and version-addressed reads, so direct uploads remain disabled.

## Choose the right integration point

* Put provider code in the library and bind the provider in `config/app.blood` or `main.blood`. Keep secrets out of source and request logs. See [credentials](../framework/web/CONFIG.md).
* The [SQLite experiment](../bench/sqlite/README.md) compares stock WAL with the optional [sqlite-multiwriter VFS](https://github.com/sqliteai/sqlite-multiwriter). The default adapter stays unchanged. Native disk operations are synchronous. Use independent connections, keep transactions short, retry conflicts within a deadline and keep external effects outside retries.
* Use `app/services/` for a workflow that coordinates models or providers. Single-record access rules belong in the model or an explicit policy. For an asynchronous effect, pass a stable record ID to an [app job](../framework/web/JOBS.md).
* Use [local plugins](https://github.com/VampiricHQ/cli/blob/main/generate/README.md#register-a-local-plugin) for an app-owned CLI command and generator. `vamp generate plugin Reports` scaffolds a local example. Runtime packages install through Blood's package manager and register no commands automatically.
* Use [the membership example](../examples/memberships/README.md) to exercise eight packages together. The chat adapter is independent of the membership app. See [the Rails comparison](../bench/migration/README.md) for measurements.
* Run the [staff events exercise](../examples/staff/README.md) for MFA, record visibility, authorization and versioned admin forms. Use the [extension authoring skill](https://github.com/VampiricHQ/vampiric.dev/blob/main/skills/vampiric-extension/SKILL.md) and the [ecosystem contribution guide](https://github.com/VampiricHQ/vampiric.dev/tree/main/site/ecosystem) to propose another package.
* Check [popular Rails gems](ECOSYSTEM.md) for existing equivalents. The [developer toolkit](TOOLKIT.md) keeps local testing, diagnostics and CI in the framework.
