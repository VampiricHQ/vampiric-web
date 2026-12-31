# HTML, APIs, routing and access

Use the generated app as the integration fixture. Run compiler checks from `framework/` and CLI examples from a disposable app. Each command and generator goes through the C01 registry and G02 planner.

## W01 Compose typed layouts, partials and forms

- [x] Verified [controls](../framework/web/form_control_tests.blood), keyboard input and native [two-resource forms](../framework/test/scaffold_smoke_tests.blood). Renaming title in the generated model identified both stale view expressions.

**Requires** G06

**Files** `framework/web/{view,forms,view_tests}.blood`, `framework/vamp/templates/components/`, `framework/journal/app/views/{layout,posts,pages}.blood`, `framework/journal/test/posts_tests.blood`.

1. Record the current Post and Page response assertions before refactoring. Extract one layout function accepting typed title and rendered content, plus a list item partial and a reusable field error component. Keep model access out of templates. Pass values and formatted labels explicitly.
2. Use the [Blood HTML package](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/html/README.md) to distinguish text, URLs and rendered markup. Only typed renderer results can fill a markup slot. Refuse malformed templates. Never concatenate form input into HTML.
3. Give controls stable IDs, labels, submitted values, field error references and an accessible error summary. Bind only allowlisted fields. Handle missing unchecked boxes explicitly. Test duplicate fields, ambiguous arrays, stale ID, markup, attribute quotes and unsafe URL rejection.
4. Update scaffold templates to consume the same helpers. Compile a fixture after renaming one field. Require the diagnostic to point at the stale view.

**Verify** Run `blood test web/view_tests.blood journal/test/posts_tests.blood`, then generate two scaffolds, enable the local editor and run `vamp test`. Check invalid form values round-trip once without double escaping. Verify keyboard access and label association in the rendered form.

**Stop** Keep simple views in `app/views/posts.blood`. Add a shared partial only when at least two call sites use it.

## W02 Fingerprint assets and enhance HTML navigation

- [x] Verified [manifest handling](https://github.com/VampiricHQ/cli/blob/main/assets_tests.blood), [browser navigation](../framework/test/browser/keyboard_tests.blood) and 11 generated app tests. Live manifests resolved for both resource readers and editors. The [H03 WebKitGTK host](../tools/webkit/README.md#observed-browser-operations) exercised history, focus, scrolling, cancellation and HTML parsing. [H06 reader visits](../tools/webkit/README.md#test-reader-visits) use those operations for marked Journal links in that host.

**Requires** W01 S07

**Files** `framework/vamp/{commands,assets,assets_tests}.blood`, `framework/web/assets.blood`, `framework/journal/app/assets/`, `framework/journal/app/views/layout.blood`, `framework/journal/test/navigation_tests.blood`.

1. Register `assets build` and `assets clean`. Read declared static images, fonts and presentation assets from `app/assets/`, refusing traversal and symlinks. Use content-based filenames and a sorted logical-name manifest. Build into a fresh staging directory. Publish the manifest last. Clean only files owned by expired manifests.
2. Resolve helper URLs through the manifest. Serve fingerprinted assets with correct content type and immutable caching. During development prefer current source. Test two builds and a single-file change. Keep normal links, redirects and form submissions working with HTML alone.
3. Implement navigation decisions in Blood. Use explicit target IDs for optional same-origin frame links and form responses. On 422 identify the replacement form and first invalid field. For redirects follow normal browser semantics. Fall back to full navigation for unsupported or mismatched responses. Keep history, back/forward and modified clicks intact.
4. Gate partial updates on S07's Blood-only browser probe plus support for form events, focus and history. If available, build the Blood client, publish its compiled asset through the manifest and preserve one subscription per tab. Verify region replacement, focus, stale response ordering, reconnect and duplicate listener cleanup. Record client bytes separately.

**Verify** Run `blood test vamp/assets_tests.blood` and `blood test --engine native journal/test/navigation_tests.blood`. Run `vamp assets build` twice in the fixture. Change one image and verify unchanged assets retain their URLs. After clean every current manifest entry resolves. Repeat create, invalid edit and reader navigation using ordinary browser forms and links.

**Stop** If the browser target needs additional host code, ship the asset pipeline and complete HTML navigation. Document partial updates as unavailable. Keep rendering and authorization on the server.

## W03 Declare JSON output on controller routes and derive a typed client

- [x] The [native app exercise](../framework/test/api_smoke_tests.blood) reproduced the Journal schema with an extra internal column and excluded private fields. The stale typed client failed to compile after changing a public return type. Generated API and HTML routes can coexist.

**Requires** G08 C05

**Files** `framework/web/{api,api_tests}.blood`, `framework/journal/app/controllers/posts.blood`, `framework/journal/test/posts_api_tests.blood` and the [CLI generators](https://github.com/VampiricHQ/cli/tree/main/generate).

1. Create a public Post representation containing only fields a reader may see. Define one versioned service for list and detail under `/api/v1/posts`. Implement it with the J01 query. Keep separate input and output types. Test that adding an internal model field leaves the response unchanged.
2. Use [http.Api, std.Json and Loopback](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md#http11-server) to derive typed routes and a Blood client. Mount JSON and HTML actions in one controller. Identify API routes by their declared JSON output independently of the URL.
3. Define predictable errors for invalid input, unsupported content type, invalid fields, missing record and internal failure. Cap JSON size and pagination, reject unknown writable keys and parameter conflicts. Assert a hidden row returns exactly the same 404 as missing. Default cross-origin requests to denied.
4. Use `vamp generate controller Post --output json` on an existing model, resource or scaffold. The optional `vamp new NAME --api` preset omits views, editor and asset boot. Check that the preset has no direct HTML dependency. Export the schema from the same endpoint metadata with `vamp api schema`. Compare route, parameter, status and response fields with a checked-in fixture. Fail explicitly for an unsupported shape.
5. Run a compiled client against the real listener and the loopback provider. Modify a return type in a temporary copy and require a stale client reference to fail at check time.

**Verify** `blood test web/api_tests.blood journal/test/posts_api_tests.blood`. In an API-only project generate a model and a controller with JSON output, then run `vamp routes --json`, `vamp api schema`, `vamp check` and `vamp test`. Compare the three visibility states across HTML and JSON in a full-stack project.

**Stop** Read-only API first. Add authenticated writes only through A02 and W05. Never serialize an entire persistence record by default.

## W04 Add named resources and ordered middleware

- [x] Verified [route expansion](../framework/web/routing_tests.blood), [middleware order and cleanup](../framework/web/middleware_tests.blood), real listener and worker dispatch, and a fresh app with four passing boot tests. Inspect both ordered lists with the [CLI](https://github.com/VampiricHQ/cli/blob/main/README.md).

**Requires** G09

**Files** `framework/web/{routing,middleware,routing_tests}.blood`, `framework/vamp/{commands,inspect}.blood`, `framework/vamp/generate/register.blood`, `framework/journal/config/{routes,app}.blood`.

1. Expand one [resource route declaration](https://guides.rubyonrails.org/routing.html) into a method, path, named action and typed path builder per selected operation. Start with index and show. Add singular, nested, namespaced, member and collection cases one at a time with round-trip URL tests. Keep route IDs deterministic.
2. Detect duplicate names, overlapping patterns, mismatched parameter types, and missing handlers at check or boot. Reserve fixed paths such as `/posts/events` before dynamic IDs. Include both source locations in conflicts.
3. Compose typed middleware in registration order. Test before, after and short-circuit behavior for request ID, logging, limits, error translation and response headers. Ensure cleanup runs on declared failures. Distinguish request-local values from shared configuration.
4. Register `vamp middleware` and `vamp initializers` as ordered metadata views. Show order and source without running hooks. Verify `routes` and `context` see the exact expanded router. Run identical cases through in-memory tests and worker dispatch when available.

**Verify** `blood test web/routing_tests.blood` and `vamp routes --resource Post --json`. Round-trip nested IDs with escaping. Confirm unknown path 404, unsupported verb 405 and identical request IDs on error responses and log records.

**Stop** No controller class discovery or runtime method-name lookup. Keep write routes disabled until explicitly selected.

## W05 Finish authorized CRUD in generated apps

- [x] The [generated Note exercise](../framework/test/crud_smoke_tests.blood) ran both [sets of request tests](https://github.com/VampiricHQ/cli/blob/main/generate/owned_cases.blood). They cover missing tokens, forged owners, stale writes and repeated deletion. Both readers returned 404 after deletion. Live writes remain denied until the application supplies a policy.

**Requires** W04 W01 A02 W03

**Files** `framework/vamp/generate/{scaffold,scaffold_tests}.blood`, `framework/vamp/templates/components/`, `framework/web/forms.blood`, `framework/test/crud_smoke_tests.blood`.

1. In a scratch app generate a Note with title and body. Add the seven resource actions index, show, new, create, edit, update and destroy. Keep read scope and write policy separate. Exercise the scaffold through an explicit owner fixture and denied visitor before enabling the routes.
2. Use POST for create, PATCH or PUT for update and DELETE for destroy. Support form method override only on a verified POST with a permitted target verb. Apply the final verb consistently to routing and policy. No mutation via GET.
3. Reuse W01 errors, A02 authorization and the D01 transaction helpers. Bind only declared writable fields and constrain IDs to the authorized scope. For a stale edit return a conflict without discarding typed input. Redirect after successful mutation. Make delete confirmation work with an ordinary HTML form.
4. Extend W03's JSON controller actions. Reuse the same write operations and map validation, policy, version conflict and deletion to explicit API results. Run forged-owner, missing token, stale update and repeated delete tests against both formats.

**Verify** Run `blood test --engine native test/crud_smoke_tests.blood` from `framework/`, then `vamp test` on the generated fixture. Confirm exactly one row is created, success redirects, denied updates preserve state, and an authorized delete removes the row and both reader representations.

**Stop** Deny mutations by default. Never guess ownership from a column name or let ordinary saves publish hidden content.

## W06 Localize a form and format time

- [x] [Journal locale checks](../framework/journal/README.md#localized-posts) passed in parallel, on HTTP workers and with a deliberately mismatched French placeholder. The CLI checked 19 keys.

**Requires** W01

**Files** `framework/web/{locale,locale_tests}.blood`, `framework/journal/config/locales/`, `framework/journal/app/views/posts.blood`, `framework/vamp/commands.blood`.

1. Define a request-local locale provider with explicit selection, allowlisted language negotiation and default locale. Add catalogs for two locales with a label, validation message, plural count and date format. Use stable keys and typed substitutions.
2. Keep stored timestamps in UTC. Convert only at presentation and explicitly interpret user-entered civil times. Use a maintained timezone and locale data provider. Report unsupported zones, ambiguous and nonexistent local times. Offer UTC only if there is no suitable provider.
3. Register `vamp locales check` to compare keys and placeholders, catch missing translations and report the originating view. Include locale in cache and response variation. Do not translate route keys or CLI error codes.

**Verify** Run `blood test web/locale_tests.blood` and `vamp locales check`. Race two requests in different locales with the same clock. Check isolation, plural cases, missing keys, escaped interpolation and both daylight-saving transitions when supported.

**Stop** No global mutable locale and no hand-written timezone rules.

## A01 Build replaceable sessions and form protection

- [x] [Session fixture](../framework/web/SESSIONS.md) passed nine native checks with two independent cookie jars, request logging and zero writes after rejected submissions. The default token provider is disabled.

**Requires** W04

**Files** `framework/web/{sessions,csrf,sessions_tests}.blood`, `framework/journal/config/app.blood`, `framework/journal/test/session_tests.blood`.

1. Define interfaces for session lookup, rotation, revocation, token generation and clock. Implement an isolated test store and deterministic test provider. Use a supported, reviewed implementation for real tokens. If unavailable, block non-test activation. Follow [session lifecycle guidance](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html).
2. Store session state server-side, use an opaque cookie handle and configure expiry, idle timeout, HttpOnly, SameSite and Secure for HTTPS. Scope flash data to the next request only. Rotate on privilege changes and invalidate on logout. Do not log cookies, tokens or form contents.
3. Replace the J03 demo token in the session-enabled fixture with [session-bound form tokens](https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html). Verify origin and unsafe requests before action execution, including overrides and optional W02 forms. Keep editor access opt-in.
4. In tests inject two independent browsers, a fixed clock and recording logger. Check cross-session token rejection, missing token, expiry, rotation, replay after logout, safe GET and one-time flash. Assert rejected writes make zero database changes.

**Verify** `blood test web/sessions_tests.blood journal/test/session_tests.blood`. Repeat the rejected form flow using the live loopback fixture with test providers. Assert test credentials are never loaded by a normal build.

**Stop** Treat session support as local and experimental under [Blood's current security constraints](https://github.com/anomalyco/blood/blob/v0.0.24/.github/SECURITY.md). No custom cryptography.

## A02 Generate authentication and authorize every access path

- [x] [Generated authentication](../framework/web/IDENTITIES.md) passed the [fresh app exercise](../framework/test/authentication_smoke_tests.blood). Preview, repeat, database preparation, owner isolation, recovery replay, revoked access and the editor guard passed. Both Identity and session route context locate editable source. Only tests supply identities.

**Requires** A01 D01 G06

**Files** `framework/vamp/generate/authentication.blood`, `framework/vamp/commands.blood`, `framework/web/{identity,policy,policy_tests}.blood`, generated `app/policies/`, `app/controllers/sessions.blood`, `test/sessions_tests.blood`.

1. Register `vamp generate authentication` with a plan for identities, sessions, migrations, routes, controllers, forms and tests. Start with a fake identity provider enabled only for test. Use the same G03 receipts as other features.
2. Implement login through a provider interface, session rotation on success, logout and revocation. For real authentication require an established identity service or maintained password and recovery library. Use generic failure responses, bounded attempts and expiring single-use recovery flows. No own password storage scheme.
3. Resolve an optional actor per request. Require an explicit policy per protected operation with default denial. Scope records before lookup. Exercise a guest, owner, other owner and revoked actor. Keep the public reader scope separate from edit access.
4. Apply the same check before rendering private data, sending an attachment, allowing a subscription or executing an action. Add integration tests for installed adapters. Test permission change between request and delivery. Do not register absent feature endpoints.

**Verify** Preview with `vamp generate authentication --dry-run --json`. Apply in a fresh app, run `vamp db prepare && vamp test` and `blood test web/policy_tests.blood` in the workspace. Confirm logout revokes access, resets cannot replay and the two users never observe each other's drafts.

**Stop** Do not open a live identity provider or send real reset mail from tests. Keep unavailable providers explicitly disabled.

## A03 Configure environments and credentials without leaking values

- [x] [Configuration](../framework/web/config_tests.blood), [request budgets](../framework/server/profiles_tests.blood) and [credential filtering](https://github.com/VampiricHQ/cli/blob/main/credentials_tests.blood) passed. The [relocated release](../framework/test/release_smoke_tests.blood) rejected missing credentials and a development override without disclosing the fixture value, then served with a runtime secret.

**Requires** C05 A01

**Files** `framework/web/{config,config_tests}.blood`, `framework/vamp/{commands,credentials,credentials_tests}.blood`, generated `config/app.blood`, `config/environments/`, `.gitignore`.

1. Define typed defaults and explicit development, test and release profiles. Accept only allowlisted overrides with known types. Document precedence from defaults to profile to environment to CLI flags. Reject unknown profiles, absent required values and development settings in release mode.
2. Resolve secret references through a provider interface with in-memory and process-environment adapters. Use an established external store for managed credentials. Keep plain values out of manifests, generated source, process arguments, logs and CLI output.
3. Register `vamp credentials check` for missing names and `vamp credentials edit` only through a configured provider's native editor. Report unsupported operations cleanly. Add host allowlists, trusted proxy rules, request budgets, rate controls and browser response headers to the profile with deterministic tests.

**Verify** `blood test web/config_tests.blood vamp/credentials_tests.blood`. Inject a sentinel through a fake provider. Assert it is absent from discovery, failures, logs, builds and generated files. Confirm the editor cannot be enabled through release profile overrides.

**Stop** No bespoke encryption, plaintext credential exports or public deployment.
