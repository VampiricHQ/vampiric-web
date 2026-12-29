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

**Evaluate provider integrations offline.** The pinned compiler's `blood guide packages` describes its TLS and cryptography as unaudited pre-alpha. The Stripe client rejects live API keys. With a live transport, Resend can send real email and a hosted chat provider can receive the entire conversation. Test with `http.Client.Stub` and fictional data.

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
| [vamp_llm](https://github.com/maplepreneur/vamp_llm/tree/v0.0.2) | Text chat with OpenAI Chat Completions, Anthropic Messages, compatible gateways or local Ollama | [Try the generated service offline](#try-chat-offline). Keep endpoints, models and credentials under server control. |

## Try chat offline

Start in a generated app. The installer adds `app/services/vamp_llm.blood` with separate helpers for hosted chat and Ollama. It leaves routes and credentials unchanged.

```sh
vamp add llm --dry-run --json
vamp add llm
```

If your app already pins `v0.0.1`, the installer stops for review. Update the dependency to `v0.0.2` and refresh the lockfile with `blood pkg lock`. Existing Ollama calls still work. To add hosted chat, merge the [new service example](../framework/vamp/add_starters.blood) into your existing starter.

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
* **A different API.** Implement [`vamp_llm.Adapter`](https://github.com/maplepreneur/vamp_llm/blob/v0.0.2/adapter_tests.blood) to translate credentials, requests and responses. Pass the adapter to `vamp_llm.chat_using`. The package handles transport and response limits.

## Choose the right integration point

* Put provider code in the library and bind the provider in `config/app.blood` or `main.blood`. Keep secrets out of source and request logs. See [credentials](../framework/web/CONFIG.md).
* The [SQLite experiment](../bench/sqlite/README.md) compares stock WAL with the optional [sqlite-multiwriter VFS](https://github.com/sqliteai/sqlite-multiwriter). The default adapter stays unchanged. Native disk operations are synchronous. Use independent connections, keep transactions short, retry conflicts within a deadline and keep external effects outside retries.
* Use `app/services/` for a workflow that coordinates models or providers. Single-record access rules belong in the model or an explicit policy. For an asynchronous effect, pass a stable record ID to an [app job](../framework/web/JOBS.md).
* Use [local plugins](../framework/vamp/generate/README.md#register-a-local-plugin) for an app-owned CLI command and generator. `vamp generate plugin Reports` scaffolds a local example. Runtime packages install through Blood's package manager and register no commands automatically.
* Use [the membership example](../examples/memberships/README.md) to exercise eight packages together. The chat adapter is independent of the membership app. See [the Rails comparison](../bench/migration/README.md) for measurements.
* Run the [staff events exercise](../examples/staff/README.md) for MFA, record visibility, authorization and versioned admin forms. Use the [extension authoring skill](https://github.com/maplepreneur/vampiric.dev/blob/main/skills/vampiric-extension/SKILL.md) and the [ecosystem contribution guide](https://github.com/maplepreneur/vampiric.dev/tree/main/site/ecosystem) to propose another package.
* Check [popular Rails gems](ECOSYSTEM.md) for existing equivalents. The [developer toolkit](TOOLKIT.md) keeps local testing, diagnostics and CI in the framework.
