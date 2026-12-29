# Which Ruby gems need a Vampiric equivalent?

**Snapshot taken December 29, 2026.** Start with what a developer wants to do. Keep application rules in the app, shared web behavior in Vampiric and general libraries in Blood. Add a separate package when an optional integration has its own API, release cycle or capability grants.

## What Rails developers value

The [2026 Rails Community Survey](https://railsdeveloper.com/survey/2026) reached nearly 1,800 developers in 80 countries. These are its ten most frequently named favorites, in write-in order. Pry and Pundit tied. Each gem links to its RubyGems page, with cumulative downloads rounded to the nearest million. Mentions measure preference. Downloads include repeat installs and indirect dependencies. Neither measures the number of production apps.

| Gem | Downloads | Current owner and entry point | Remaining work |
| --- | ---: | --- | --- |
| [Devise](https://rubygems.org/gems/devise) | 313M | [Core authentication](../framework/web/IDENTITIES.md) generates sessions. [vamp_auth](README.md) verifies compatible bcrypt, TOTP and backup codes. | The live controller returns 503 until configured. Review lifecycle, credential storage and revocation before migration. |
| [Sidekiq](https://rubygems.org/gems/sidekiq) | 358M | [Core jobs](../framework/web/JOBS.md) also cover the Solid Queue and GoodJob use case. Jobs carry a record ID and support retries, leases and checkpoints. | Add operator access controls and queue metrics. Existing Sidekiq payloads need a migration plan. |
| [RuboCop](https://rubygems.org/gems/rubocop) | 802M | `vamp lint` runs Blood's linter. | Evaluate project rules and advisory checks separately. |
| [RubyLLM](https://rubygems.org/gems/ruby_llm) | 18M | [`vamp_llm`](README.md#try-chat-offline) supports OpenAI Chat Completions, Anthropic Messages, compatible gateways, custom adapters and local Ollama. | Apps manage history, model choice and credentials. Tool calls, file attachments and streaming are outside the text chat API. |
| [RSpec](https://rubygems.org/gems/rspec) | 1,059M | [`vamp test`](../framework/vamp/README.md#choose-a-focused-test) runs Blood tests for RSpec and Minitest workflows. | Port shared assertions to Blood. Keep failure diffs and test doubles in that workflow. |
| [Pagy](https://rubygems.org/gems/pagy) | 51M | [`vamp_pagination`](README.md) handles offset pages and forward keysets for Pagy, Kaminari and will_paginate users. | Add reverse cursors only when needed. Preserve public query parameters. |
| [Pry](https://rubygems.org/gems/pry) | 659M | [`vamp console`](../framework/vamp/README.md#run-a-task-in-a-generated-app) runs registered operations. `vamp context` locates source and tests. | Native breakpoint and stack inspection remain distinct from the task console. |
| [Pundit](https://rubygems.org/gems/pundit) | 121M | [vamp_permissions and vamp_admin](../examples/staff/README.md) add CanCanCan-style rules and Active Admin-style resources. The application owns role decisions. | Recheck each operation and test denial across tenants. |
| [Puma](https://rubygems.org/gems/puma) | 653M | [Vampiric's server](../framework/server/server.blood) handles listener limits and shutdown. | Measure queueing, overload and [runtime rate budgets](../framework/web/CONFIG.md) under deployment traffic. |
| [Ransack](https://rubygems.org/gems/ransack) | 126M | [`vamp_filters`](README.md) accepts selected [simple predicates](https://activerecord-hackery.github.io/ransack/getting-started/using-predicates/) as typed values. | Bind them in a tenant-scoped model query with a fixed order. Association traversal and grouped OR searches remain app work. |

## What the registry adds

The [RubyGems download leaders](https://rubygems.org/stats?locale=en) and [next ten entries](https://rubygems.org/stats?locale=en&page=2) include infrastructure used far beyond Rails. Minitest, rspec-core and diff-lcs fit the testing workflow above. Group the remaining dependencies by responsibility.

| Ruby capability | Reuse first | Gap or decision |
| --- | --- | --- |
| Bundler, Rake, Active Support | Blood packages and lockfiles, [named app tasks](../framework/vamp/generate/README.md#register-a-named-task), typed standard libraries | Port the helpers an app actually calls. |
| Rack, Faraday, concurrent-ruby | Blood HTTP and tasks, Vampiric middleware | Keep network policy in the provider adapter. Use the same HTTP stub for tests. |
| JSON, JMESPath | Typed JSON projections in [generated APIs](../framework/vamp/generate/README.md#read-only-json-service) | A dynamic JSON query language is optional. Typed projections cover fixed responses. |
| AWS SDK core, partitions, event streams and signing | [Core storage](../framework/web/STORAGE.md) owns private blobs and access decisions. | Add one S3-compatible storage adapter for Spaces. Keep protocol dependencies inside it. |
| I18n, TZInfo | [Core locales and civil time](../framework/web/LOCALES.md) cover English, French and system time zones. | Test other catalogs and recurring events across clock changes. |
| Addressable, public_suffix | Blood URL parsing and encoding | Registrable-domain decisions require maintained suffix data. |
| Nokogiri | Blood XML scanning, escaped views and [structured rich text](../framework/web/RICH_TEXT.md) | HTML import and sanitization need separate compatibility tests. Escaping cannot preserve an existing HTML document. |

## One test and debugging workflow

Start with `vamp docs testing`. Use `vamp test --watch --changed` while editing, `vamp test --failed` after a failure and `vamp test --route 'GET /posts/42'` to check a resource. Use `vamp context --route 'GET /posts/42'` to trace the handler and reader. Run `vamp ci` for a full check. Add `--system` when the [browser prerequisites](../framework/vamp/README.md#run-an-isolated-browser-check) are installed. See the [Vite+ and Vitest comparison](TOOLKIT.md) for decisions and limits.

Port FactoryBot data into [fixtures](../framework/vamp/README.md#validate-fixtures-in-a-generated-app), WebMock interactions into HTTP stubs and Capybara journeys into system tests. Keep coverage, when available, attached to the same test results.

## Proposed priorities

1. **Unblock private workflows.** Review identity providers, demonstrate two-tenant isolation and prove storage access and revocation against a disposable object store.
2. **Make lists and operations reliable.** Exercise typed filters on a real directory, measure query counts and add redacted error reporting through [existing instrumentation](../framework/web/instrumentation.blood).
3. **Expand on demonstrated demand.** Choose optional integrations from application requirements. Check the [published packages](README.md) before proposing a new extension.
