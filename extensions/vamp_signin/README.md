# Organization sign-in links

[Install `vamp_signin` v0.0.1](https://vampiric.dev/ecosystem/signin/) with `vamp add signin` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This extension joins [vamp_auth 0.0.2](https://github.com/VampiricHQ/vamp_auth/tree/v0.0.2) and [vamp_oidc 0.0.2](https://github.com/VampiricHQ/vamp_oidc/tree/v0.0.2). It owns the links between a verified external identity and an existing account. It ships no network endpoint, session store or live provider. Use Blood 0.0.30 and Botan 3.

## Connect a provider

1. Add the [package](package.blood) to a private workspace and review the two native dependency edges. Run `blood pkg lock --offline` after caching the pins. Install `vamp_signin.schema()` in a new app migration. Implement `Accounts.active` and `Accounts.revoke` against the application's accounts, devices and current memberships, using the supplied transaction.
2. Configure the exact trusted issuer for each organization through a protected administration path. The issuer and client settings come from the application. Never take discovery URLs from visitors. Call `configure` inside the write transaction. Replacing an issuer removes every previous link for the organization and calls the app's revocation hook.
3. Complete a private, browser-bound OIDC flow using the pinned verifier. Consume the saved login once and take the identity only from `finish_login` or the verified discovery flow. The [OpenID Connect subject and issuer](https://openid.net/specs/openid-connect-core-1_0.html#ClaimStability) form the external key. Do not construct an identity from request data or use an address as a match.
4. Ask the signed-in person to confirm the exact organization and external identity. Require fresh local verification with an enrolled second factor. Store the grant server-side. Pass that grant, the verified identity and the decision to `link`. Keep the confirmation short-lived, single-use and protected against cross-site requests.
5. At sign-in, `resolve` returns an eligible account ID. Complete the account's factor and device checks before starting a session. Check membership and access on each use. Require another local MFA grant to `unlink`. The [consumer](../../framework/test/fixtures/identity/consumer_tests.blood.in) demonstrates a conservative policy that revokes all devices of an affected account. Keep credential revision and account recovery synchronized in a real directory.

## Check the boundaries

Run `blood check --frozen`, `blood lint --frozen` and `blood test --frozen --engine native` here. From `framework/`, run `blood test --frozen --engine native test/identity_adapter_tests.blood`. The two-organization example uses recorded provider identities, a fictional local password and an RFC test factor. It exercises enrollment, cancelled confirmation, unlinking, issuer replacement, deactivation and recovery. Never deploy its test providers.

The [Chromium probe](../../framework/test/identity_adapter_tests.blood) uses the [WebAuthn WebDriver extension](https://www.w3.org/TR/webauthn-3/#sctn-automation) in a temporary profile. It attaches a virtual CTAP2 authenticator, disables user verification, removes it and attaches an empty replacement. The pinned Blood browser host has no application bridge for credential creation or assertions. The trial includes no relying-party verification or real passkey enrollment. Leave passkey sign-in unavailable until both sides can complete and verify the ceremony.
