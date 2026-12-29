# Identity and access experiments

A generated HTML app can install session forms and a private policy with these commands.

```sh
vamp generate authentication --dry-run --json
vamp generate authentication
vamp db prepare
vamp test test/sessions_tests.blood
```

The app gains an `identities` table with a local ID and an inactive-by-default flag. It stores no passwords, provider assertions or recovery tickets. The live `DisabledAuthentication` adapter returns 503. The deterministic identities, clock, token provider and recovery ticket appear only in the generated test file. No network provider is contacted, and the example sends no mail.

## Review the boundaries

- Check `config/routes/sessions.blood` for the five form endpoints. Do not add endpoints for absent adapters.
- The generator disables the separate demo editor in server startup and route discovery. Ordinary visitor routes keep their own reader rules. Review these rules before exposing any content. The reversible guard is tracked in the authentication receipt. Before migrating, preview removal with `vamp destroy authentication Identity --dry-run --json`.
- `app/controllers/sessions.blood` validates browser input before the identity provider runs. Configure the expected authority independently of the request. Keep HTTPS cookie settings for HTTPS.
- `app/policies/private.blood` starts closed. Authorize only the operations each model supports. Call `private_owner(handle, .Read)` first and add the returned owner ID to the bound SQL predicate alongside the requested row ID. Return the same missing response for a denied or absent record.
- Use a separate decision for writing, downloading an attachment, subscribing, executing a command and delivering queued content. Recheck the session, active identity and current permissions immediately before the protected operation. Never cache a previous grant. Keep public readers independent.
- Follow the two-owner and revocation examples in `test/sessions_tests.blood`. Add equivalent tests for every new private path and adapter.

## Provider requirements

For an optional native verifier, run `vamp add auth --dry-run` and review the Botan 3 dependency before applying. The editable `app/services/vamp_auth.blood` adapter checks the session and attempt budget, verifies existing bcrypt credentials and the enrolled factor, then rotates the handle. It returns a grant to store server-side. Pass the matching grant to `extension_actor` and check the current local identity on each operation. The package accepts TOTP or one unused hashed backup code after password verification. A reset must invalidate the revision and must never become a way to skip MFA.

The [staff example](../../examples/staff/README.md) exercises the grant with a protected admin route and a SQLite counter. Applications own enrollment, protected storage, atomic claims, shared rate controls, session expiry and recovery. Installing a package does not enable the generated routes.

`Identities` delegates verification and recovery. The provider must check revocation and redeem a ticket atomically at most once. Supply its expiry in the same time base as `SessionClock`. Both sign-in and redemption rotate the session. Logout revokes the current handle. The local attempts window uses one process-wide budget and cannot coordinate independent servers. Keep responses generic and never log submitted values.

No supported production identity stack is bundled. Keep providers disabled without reviewed identity and session services, a shared rate limiter and a host review. See [sessions](SESSIONS.md), [Blood's security status](https://github.com/anomalyco/blood/blob/v0.0.24/.github/SECURITY.md) and [OWASP authentication guidance](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html).
