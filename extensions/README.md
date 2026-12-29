# Installing Vampiric extensions

A runtime extension is a Blood package. Install it from the generated application's root with Blood 0.0.24. Each repository has its own tests, license, version and installation guide. Select the features you need. For example, to add [Stripe](https://github.com/maplepreneur/vamp_stripe/tree/v0.0.1) to a fresh app, run

```sh
vamp add stripe --dry-run --json
vamp add stripe
vamp check
vamp test
```

Run `vamp docs extensions` to see the reviewed names. `vamp add stripe` and `vamp add vamp_stripe` select the same dependency. Preview is offline. Applying resolves the pinned tag and checks an isolated app copy before publishing the manifest, lockfile and editable starter together. A second run preserves a customized starter. Check the resolved dependency with `blood pkg why vamp_stripe`. Commit the starter, `package.blood` and `package.lock` together.

For a manual install without a starter, `vamp docs stripe` shows the exact command and grants. For example, use `blood pkg add github:maplepreneur/vamp_stripe@v0.0.1 --caps Clock,Fs,Net,Process,Random,Scheduler`. Review native code separately before accepting `--allow-ffi`. Use `blood pkg remove vamp_stripe` after removing its call sites. Keep applied migrations intact.

**Evaluate provider integrations offline.** The pinned compiler's `blood guide packages` describes its TLS and cryptography as unaudited pre-alpha. The Stripe client rejects live API keys. The Resend adapter can submit a real email with a real key and a live transport. Keep both on `http.Client.Stub` with fictional data during migration tests.

| Repository | Current scope | App integration |
| --- | --- | --- |
| [vamp_auth](https://github.com/maplepreneur/vamp_auth/tree/v0.0.2) | Verify existing bcrypt passwords, TOTP and single-use backup codes with Botan 3 | Implement Directory, atomic claims and session storage. The live controller stays disabled until configured. |
| [vamp_permissions](https://github.com/maplepreneur/vamp_permissions/tree/v0.0.1) | Tenant and owner rules, explicit denials, collection predicates | Resolve current membership in a policy. Apply the same scope to reads, mutations and delivery. |
| [vamp_admin](https://github.com/maplepreneur/vamp_admin/tree/v0.0.1) | Resource registration and HTML lists, detail, create, edit and delete forms | Register only the routes you need. Check scope and writable fields in the controller. |
| [vamp_daisyui](https://github.com/maplepreneur/vamp_daisyui/tree/v0.0.1) | Typed form controls, validation, alerts, badges and tables | Recompile the updated Tailwind recipe into `public/assets/vamp.css` before `vamp assets build`. |
| [vamp_sqlite](https://github.com/maplepreneur/vamp_sqlite/tree/v0.0.1) | Optional native SQLite and experimental multi-writer VFS | Keep generated apps on their built-in SQLite default. Evaluate concurrency on an isolated local file with identical connection settings. |
| [vamp_stripe](https://github.com/maplepreneur/vamp_stripe/tree/v0.0.1) | Test-mode Checkout for payments and subscriptions, Connect account headers, portal sessions, refunds and signed snapshot events | Bind credentials in configuration. Keep order checks, event deduplication and job enqueue in app code. |
| [vamp_resend](https://github.com/maplepreneur/vamp_resend/tree/v0.0.1) | Idempotent single-recipient email and Svix webhook verification | Recheck consent in the worker. Retain the delivery key on retry. |
| [vamp_pagination](https://github.com/maplepreneur/vamp_pagination/tree/v0.0.1) | Named page parameters, bounded offsets, forward keysets and escaped HTML links | Parse in the controller and bind the cursor after tenant scoping in the model. |
| [vamp_filters](https://github.com/maplepreneur/vamp_filters/tree/v0.0.1) | Allowlisted text, boolean and integer search filters with typed results | Bind each value as data in a scoped query. Preserve the decoded filter pairs in pagination links. |
| [vamp_calendar](https://github.com/maplepreneur/vamp_calendar/tree/v0.0.1) | UTC iCalendar feeds, revisions and cancellations | Authorize the events before export. Keep each event UID stable. |
| [vamp_archive](https://github.com/maplepreneur/vamp_archive/tree/v0.0.1) | Small in-memory ZIP files of UTF-8 documents | Redact exports before packaging. Gate every download. |
| [vamp_throttle](https://github.com/maplepreneur/vamp_throttle/tree/v0.0.1) | Shared SQLite request counters by policy, tenant and opaque subject | Install the counter migration, enforce before sensitive actions and schedule pruning. |
| [vamp_markdown](https://github.com/maplepreneur/vamp_markdown/tree/v0.0.1) | Markdown guides, tables, headings, lists and restricted links | Render to typed HTML in a view. Raw markup becomes escaped text and images retain only their labels. |
| [vamp_llm](https://github.com/maplepreneur/vamp_llm/tree/v0.0.1) | Typed, non-streaming text chat with an Ollama daemon on loopback | Test with the shared HTTP stub. A local endpoint can still route to a cloud model. Disable cloud features on the daemon and keep member data out of prompts. |

## Choose the right integration point

* Put provider code in the library and bind the provider in `config/app.blood` or `main.blood`. Keep secrets out of source and request logs. See [credentials](../framework/web/CONFIG.md).
* The [SQLite experiment](../bench/sqlite/README.md) compares stock WAL with the optional [sqlite-multiwriter VFS](https://github.com/sqliteai/sqlite-multiwriter). The default adapter stays unchanged. Native disk operations are synchronous. Use independent connections, keep transactions short, retry conflicts within a deadline and keep external effects outside retries.
* Use `app/services/` for a workflow that coordinates models or providers. Single-record access rules belong in the model or an explicit policy. For an asynchronous effect, pass a stable record ID to an [app job](../framework/web/JOBS.md).
* Use [local plugins](../framework/vamp/generate/README.md#register-a-local-plugin) for an app-owned CLI command and generator. `vamp generate plugin Reports` scaffolds a local example. Runtime packages install through Blood's package manager and register no commands automatically.
* Use [the membership example](../examples/memberships/README.md) to exercise eight packages together. The chat adapter is independent of the membership app. See [the Rails comparison](../bench/migration/README.md) for measurements.
* Run the [staff events exercise](../examples/staff/README.md) for MFA, record visibility, authorization and versioned admin forms. Use the [extension authoring skill](https://github.com/maplepreneur/vampiric.dev/blob/main/skills/vampiric-extension/SKILL.md) and the [ecosystem contribution guide](https://github.com/maplepreneur/vampiric.dev/tree/main/site/ecosystem) to propose another package.
* Check [popular Rails gems](ECOSYSTEM.md) for existing equivalents. The [developer toolkit](TOOLKIT.md) keeps local testing, diagnostics and CI in the framework.
