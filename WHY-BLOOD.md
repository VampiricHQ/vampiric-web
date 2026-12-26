# Why Blood?

The part of Rails we want to keep is the short distance from an idea to a working form, a table and a test. The part we want to explore in [Blood](https://blood-lang.org/) is how much of a web request’s behaviour can be made visible to the compiler.

Consider a post scheduled for noon. To test it at 11:59 we need control of time. To test it twice we need fresh data. In Blood a function can declare the services it needs with [typed effects](https://github.com/anomalyco/blood/blob/v0.0.23/docs/guide/effects.md). A test supplies those services around the call. The decision stays in one function.

[Run our small example](examples/effects/main.blood) with Blood 0.0.23. The function declares a file system. The test gives it an empty one, writes a draft and publishes the post, all without modifying a real file.

```sh
cd examples/effects
blood test
```

The interesting part is what happens when a dependency changes. If a helper starts needing a clock, its callers have to supply one or pass that requirement along. We want those diagnostics to reach the application developer without requiring them to read framework internals.

## What each language brings

| Language | Why you might choose it | What we want to try in Blood |
| --- | --- | --- |
| [Go](https://go.dev/doc/tutorial/add-a-test) | Small interfaces, explicit parameters, straightforward tests and a mature HTTP stack. | Declare a service requirement once and supply a test implementation for the whole request, even through several helper calls. |
| [Rust](https://doc.rust-lang.org/book/ch10-02-traits.html) | Ownership, traits and mature tooling give precise control over a native service. | Keep the native target and express request dependencies with effects. Check whether fewer generic parameters have to travel through a handler. |
| [Elixir](https://hexdocs.pm/elixir/Supervisor.html) | Phoenix and the BEAM are compelling for live connections, supervision and recovering from process failures. | Focus on local request tests, explicit effects and a native executable. Blood does not give us OTP supervision. |
| [JavaScript](https://nodejs.org/api/test.html) | One language across browser and server, a large package ecosystem and flexible test doubles. | Check server-side service requirements at compile time and derive a router and typed client from one declaration. |
| [Python](https://docs.python.org/3/library/unittest.mock.html) | Django provides an admin, forms and an ORM. Patching a collaborator in a test can be quick. | Swap the declared service at the call boundary without needing to know which module imported the dependency. |
| [Ruby](https://guides.rubyonrails.org/testing.html) | Rails has polished conventions, generators and travel helpers for testing time. | Keep that workflow and ask the compiler to flag a missing effect or an outdated field reference in a typed view. |
| [Java](https://docs.spring.io/spring-framework/reference/core/beans/dependencies/factory-collaborators.html) | Spring Boot offers constructor injection, extensive integrations and operational tools. | Try function-level service requirements and small test providers before introducing an application-wide container. |
| [PHP](https://laravel.com/docs/container) | Laravel combines a service container with productive application conventions and extensive hosting options. | Keep readable generated files and let the compiler check that each service effect has a provider. |

## Why a framework?

Three features reinforce each other. [HTTP derivation](https://github.com/anomalyco/blood/blob/v0.0.23/pkg/http/README.md) connects a service to its routes and client. Effects describe what the handler can call. [Incremental checks and reusable test results](https://github.com/anomalyco/blood/tree/v0.0.23) can shorten repeated edit cycles. A framework could put those pieces behind a predictable layout and translate the diagnostics into files a developer owns.

That is also our AI hypothesis. If the compiler identifies the missing service or stale field early, an agent may need fewer retries. More explicit types can also take more tokens to write. We need to measure both on the same tasks.

Blood is early pre-alpha. Its team [documents limitations](https://github.com/anomalyco/blood/blob/v0.0.23/.github/SECURITY.md). We would choose an established stack for a production launch today. Vampiric is a way to find out whether the combination above pays for the extra conventions.

[Benchmark plan](BENCHMARKS.md) · [Proposed workflow](DESIGN.md)
