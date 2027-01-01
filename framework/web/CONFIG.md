# Application profiles and credentials

## One profile per server

The generated HTML and API servers use the same `config/environments/runtime.blood`.
Choose `VAMP_PROFILE=development`, `test` or `release`. Local runs default to development.
A packaged build selects release and refuses both other profiles. Only an explicit
`--editor` on the HTML development server can enable its demo editor. Applications
with the authentication generator installed also reject that flag. `VAMP_EDITOR`
is never a way to switch on editing.

Defaults apply first, then the profile, then the typed environment overrides.
Explicit CLI settings are last. Use `vamp server --max-request-bytes 4096 --requests-per-minute 200`
to override both budgets. The editor is a CLI-only setting. The typed
`configure_profile` API accepts the same override keys for custom Blood launchers.
Invalid values and duplicate keys reject the profile before the listener binds.

| Setting | Type and effect |
| --- | --- |
| `VAMP_HOSTS` | Comma-separated exact host names without ports or wildcards. Default `127.0.0.1,localhost`. A request can add a valid numeric port. |
| `VAMP_TRUSTED_PROXIES` | Comma-separated literal IPv4 peers. Empty by default. A proxy adapter must call `profile.trusts_proxy(peer)` on the connection peer before reading a forwarded value. Generated apps never use forwarded headers. |
| `VAMP_MAX_REQUEST_BYTES` | Explicit body limit between 1 and 65,536 bytes for every route, including image uploads. A route can impose a lower limit. |
| `VAMP_REQUESTS_PER_MINUTE` | A fixed window shared by the listener. Development defaults to 60,000 requests, test to 100,000 and release to 6,000. Choose 1 through 1,000,000. Separate processes have separate limits. |

The default body limit is 64 KiB. A generated HTML POST route declaring
`image_field` accepts up to 4 MiB of files plus 64 KiB for form fields, headers
and boundaries when the request uses `multipart/form-data`. An explicit
`VAMP_MAX_REQUEST_BYTES` or `--max-request-bytes` limit also caps these uploads.
Chunked request bodies are rejected before dispatch because their final size is unknown.
A denied host receives 400, an oversized request 413 and an exhausted rate budget 429.
The exchange sets `X-Frame-Options: DENY`, `Referrer-Policy: same-origin` and
`X-Content-Type-Options: nosniff` on responses. Keep a separate upstream budget for
multiple processes. Configuring host names does not change the loopback bind address.

## Declare browser policy per route

For a buffered `http.App`, build a response plan once inside the application's
provider, before binding the listener. Use the same registered route IDs as the
application. The example gives route 11 a plain page and lets a single origin
read route 31.

```blood
let plan = vamp_server.browser_plan(profile, "https://api.example", [
    .{ route: 11, assets: [.{ file: "assets/site.css" }] },
    .{ route: 31, cors: .Some(.{
        origins: ["https://reader.example"], methods: ["GET"], headers: ["X-Client"],
        credentials: false,
    }) },
])?
```

Install `vamp_server.BrowserResponses(plan)` around that app, before
`http.Exchange.FromApp` and `vamp_server.Guarded(profile)`. Inspect
`plan.policies()` for each route pattern, content security policy and grant.
Unlisted handlers keep their ordinary response behavior.

Use the page's declared `AssetUse` list, including `IslandPage.references()`.
Pass the SHA-256 digests of the staged host files in the optional fourth argument
`vamp_web.BrowserHosts`. Missing or mismatched DOM and tap hosts fail the plan
with the route ID. Only a declared host and module pair enables WebAssembly.
The [WebAssembly CSP directive](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Content-Security-Policy/script-src#unsafe_webassembly_execution)
keeps general script evaluation disabled.
CSS, images and fonts each require their own same-origin asset reference.
The policy denies framing, preserves same-origin form submission and limits
referrers to the same origin. Error responses lose script permissions and
receive `private, no-store`.

Use the application's trusted canonical origin. Release profiles require HTTPS.
Only development and test profiles allow HTTP on `localhost` and `127.0.0.1`.
The router resolves the requested method and path for preflight, including
fixed routes ahead of parameters. Declare HEAD explicitly if you grant it.
An allowed preflight grants no application permissions. Keep the controller's
authorization, session, Origin and CSRF checks in place.

[Cross-origin responses](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS)
vary by Origin alongside existing negotiation headers.
Preflight also varies by requested method and headers. Credentialed responses
and preflights use `private, no-store`. See the
[two-origin Chromium test](../test/browser/response_policy_tests.blood).
Run `blood test --engine native test/browser/response_policy_tests.blood` from
`framework/` with Chromium and ChromeDriver on PATH and `VAMP_BLOOD_WEB`
pointing to the pinned Blood Web checkout at `6c5bf35`.

## Local virtual hosts

For a development or test server that routes requests by host, set
`profile.local_subdomains = true` in Blood after calling `configure_profile`.
Keep `localhost` in `profile.hosts`. The server then accepts a single ASCII
DNS label before `.localhost`, such as `gallery-2.localhost:8080`. The usual
port checks still apply. Nested names such as `a.b.localhost` and wildcard
patterns do not match this rule.

This option defaults to `false` and has no environment or CLI override.
Release profiles always use exact host matching. The application still
decides which names have a route and which resources each request may read.

## Declare names only

Track `config/credentials.json` in the app. The initial array is empty. A declaration
for two provider values looks like this.

```json
["VAMP_SECRET_IDENTITY", "VAMP_SECRET_MAIL"]
```

Use at most 128 unique names. Each name starts with `VAMP_SECRET_`, then an uppercase
letter followed by uppercase letters, digits or underscores. The full name may contain
at most 96 characters. Put their values in the process environment through the host's
credential manager. Do not put them in the repository or on the command line.

- Run `vamp credentials check --json`. A missing or blank value produces one diagnostic per missing name. A successful response contains a count. Malformed declarations give a generic error.
- Run `vamp server`. Only the runtime child receives the declared values. The CLI strips them from compiler, discovery, test and packaging subprocesses. The application rechecks requirements before binding. A release embeds the validated names and needs its values at startup.
- With `vamp_web.Secrets.Process` installed, resolve a declared name through `vamp_web.secret(name)` only when needed. In tests install `vamp_web.Secrets.Memory` with fictional values.
- For an existing Password Store installation, an operator may set `VAMP_CREDENTIALS_EDITOR=pass` outside the project and run `vamp credentials edit`. This invokes `pass edit vamp/APP_NAME` directly. The provider owns the editor, storage and recovery. The application still receives runtime values through the environment. The CLI never parses a password-store entry, exports values, or executes an editor command from a project file. Interactive editing is unavailable in JSON mode and with unsupported providers.

The web package validates settings and declarations in [config tests](config_tests.blood).
The [CLI tests](https://github.com/VampiricHQ/cli/blob/main/credentials_tests.blood) exercise redaction, release staging
and scoped runtime delivery with a sentinel value.
