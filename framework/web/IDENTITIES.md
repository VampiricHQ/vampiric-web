# Identity and access experiments

A generated HTML app can install session forms and a private policy with these commands.

```sh
vamp generate authentication --dry-run --json
vamp generate authentication
vamp db prepare
vamp test test/sessions_tests.blood
```

The app gains an `identities` table with a local ID and an inactive-by-default flag. It stores no passwords, provider assertions or recovery tickets. The live `DisabledAuthentication` adapter returns 503. The deterministic identities, clock, token provider and recovery ticket appear only in the generated test file. No network provider is contacted, and the example sends no mail.

## Enroll an account and manage devices

The development authentication generator adds `pending_identity` and
`sync_identity` to the local identity gate. Call them from trusted provider
callbacks. Enrollment never changes an existing row. Refresh its active
flag from `Identities.active` after the provider confirms activation or
deactivation. Never take an actor ID or activation flag from a form.

The [shared account trial](../test/account_lifecycle_tests.blood) uses
an additional, opt-in SQLite store. It leaves generated sign-in and the
ordinary memory session provider disabled for live traffic.

1. Register `vamp_server.account_schema()` and the `vamp_throttle.migration`
   counter migration in the application. Give each worker its own connection
   to the same file. Supply a common clock in Unix milliseconds, a reviewed
   session token provider and a shared attempt budget. The fixture charges
   one fixed bucket before looking up each account, including unknown names.
2. Implement `vamp_web.AccountProvider` with a trusted directory. Supply the
   actor, confirmed delivery address and factor requirement. Verify each
   proof for its particular purpose. Only the provider can assert
   `WithFactor`. Use `enroll_account` to reserve a pending account and
   `activate_account` after confirmation. Deactivation blocks re-enrollment.
3. After the application's same-origin form and CSRF checks, use
   `sign_in_device` to issue a fresh session. Use `session_cookie` for
   transport and pass the private handle to `account_devices` on each
   protected visit. Display only the returned device metadata. The POST
   handler `revoke_devices` checks the trusted host, Origin and current form
   token. It accepts a device ID scoped to the caller, all devices or
   account deactivation.
4. `request_account_recovery` records a message in a local
   `RecordingMail` outbox and returns the same response for every account.
   The database stores a digest of the newest code. `redeem_account`
   checks the provider's proof and enrolled factor, consumes the code
   before its 15-minute expiry and revokes every device in one transaction.
   The user must sign in again.

Run `blood test --engine native test/account_lifecycle_tests.blood` in
`framework/` with Chromium and ChromeDriver on PATH. The test providers
are fictional. A production deployment still needs review of the provider,
clock, token storage, delivery, rate policy and host. The trial does not
send mail, change passwords or claim timing equivalence across accounts.
See the [OWASP recovery guidance](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html).

## Check sign-in in a controller

Pass the handle from `session_request`. Each helper rechecks the session and active identity. A lookup neither consumes flash nor extends idle time. The controller can pass the resulting ID or boolean to a view and keep the handle private.

```blood
let show_account = vamp_web.signed_in(visit.handle)
let viewer = vamp_web.current_user(visit.handle)
let viewing_own_profile = vamp_web.signed_in_as(visit.handle, profile_id)
```

`current_user` returns an optional provider ID (`Option<u64>`). Guests, revoked users and unavailable stores yield `.None` or `false`. The app loads its own user record and checks any local access restrictions. Use `require_sign_in(visit.handle)?` when a controller needs an ID and must distinguish a denied request from a store failure.

For a private operation, `require_access` also checks `AccessPolicy` and returns the acting user's ID on success. For example, a JSON controller can check a server-resolved owner before a download.

```blood
let actor = match (try vamp_web.require_access(visit.handle, owner, .Download)) {
    .Ok(id) => id,
    .Err(.Denied) => return vamp_server.api_error(.Missing),
    .Err(_) => return vamp_server.api_error(.Internal),
}
```

Use `owner_scope` to constrain a private query before loading records. Use `permitted` to decide whether to show an action, then recheck permission when executing it. A sign-in check alone grants no access to private data.

## Keep one tenant through a request, job or subscription

Treat the selected workspace as a candidate. Call
`vamp_web.tenant_scope(handle, tenant, .Read)` for each request and provide
a `TenantPolicy` that checks current membership for the exact operation.
The default denies access. Bind the tenant and owner predicates in the
query before reading the row. Return the same missing response on denial.
Clear any request-local state before the next request on that worker.

- For a write, repeat the check inside the transaction. Save the tenant,
  actor and complete record key on an application work request. Pass its
  ID to `record_job` and call `enqueue_in` in the same transaction.
  A worker supplies `vamp_server.JobTenants` to reload those references
  and calls `lease.tenant_request` before applying a scoped effect.
- For a private connection, call `vamp_web.tenant_channel` for every new
  session and reconnect. Use `receive` to authorize commands. Call
  `delivery` with the event's tenant and channel name before loading
  private data. Drop denied updates and close the revoked connection.
- Only shared public output belongs in the fragment cache. Include
  `tenant: .Some(tenant)` in each public key, along with the representation
  versions. Invalidate the matching key after a committed change.

The [boundary fixture](../test/tenant_boundary_tests.blood) uses the
reviewed `vamp_permissions` extension for the application policy. Run
`blood test --engine native test/tenant_boundary_tests.blood` from
`framework/`. The same actor belongs to two workspaces with identical
story IDs and slugs. Revoking one membership leaves the other active.

## Review the boundaries

- Check `config/routes/sessions.blood` for the five form endpoints. Do not add endpoints for absent adapters.
- The generator disables the separate demo editor in server startup and route discovery. Ordinary visitor routes keep their own reader rules. Review these rules before exposing any content. The reversible guard is tracked in the authentication receipt. Before migrating, preview removal with `vamp destroy authentication Identity --dry-run --json`.
- `app/actions/sessions.blood` validates browser input before the identity provider runs. Configure the expected authority independently of the request. Keep HTTPS cookie settings for HTTPS.
- `app/permissions/private.blood` starts closed. Authorize only the operations each model supports. Call `private_owner(handle, .Read)` first and add the returned owner ID to the bound SQL predicate alongside the requested row ID. Return the same missing response for a denied or absent record.
- Use a separate decision for writing, downloading an attachment, subscribing, executing a command and delivering queued content. Recheck the session, active identity and current permissions immediately before the protected operation. Never cache a previous grant. Keep public readers independent.
- Follow the two-owner and revocation examples in `test/sessions_tests.blood`. Add equivalent tests for every new private path and adapter.

## Link an approved organization issuer

The optional [sign-in link adapter](../../extensions/vamp_signin/README.md) combines a current local MFA grant with an explicitly confirmed OpenID Connect identity. It scopes the issuer and subject to a single organization and checks the active membership before resolving a link. The [fixture](../test/fixtures/identity/consumer_tests.blood.in) connects link retirement to the local account revision and device store. A linked identity alone cannot approve recovery.

The [browser probe](../test/identity_adapter_tests.blood) exercises virtual authenticator attachment and loss through ChromeDriver. App-side registration, assertions and relying-party verification remain open. Do not offer a passkey button on that basis.

## Provider requirements

For an optional native verifier, run `vamp add auth --dry-run` and review the Botan 3 dependency before applying. The editable `app/services/vamp_auth.blood` adapter checks the session and attempt budget, verifies existing bcrypt credentials and the enrolled factor, then rotates the handle. It returns a grant to store server-side. Pass the matching grant to `extension_actor` and check the current local identity on each operation. The package accepts TOTP or one unused hashed backup code after password verification. A reset must invalidate the revision and must never become a way to skip MFA.

The [staff example](../../examples/staff/README.md) exercises the grant with a protected admin route and a SQLite counter. Applications own enrollment, protected storage, atomic claims, shared rate controls, session expiry and recovery. Installing a package does not enable the generated routes.

`Identities` delegates verification and recovery. The provider must check revocation and redeem a ticket atomically at most once. Supply its expiry in the same time base as `SessionClock`. Both sign-in and redemption rotate the session. Logout revokes the current handle. The local attempts window uses one process-wide budget and cannot coordinate independent servers. Keep responses generic and never log submitted values.

No supported production identity stack is bundled. Keep providers disabled without reviewed identity and session services, a shared rate limiter and a host review. See [sessions](SESSIONS.md), [Blood's security status](https://github.com/anomalyco/blood/blob/v0.0.30/.github/SECURITY.md) and [OWASP authentication guidance](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html).
