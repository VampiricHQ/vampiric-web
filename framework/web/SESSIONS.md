# Session fixtures

Sessions are experimental and disabled by default. The normal journal command keeps the opt-in local J03 editor. It has no session login, deterministic credentials or public listener. Only the journal tests install the separate `SessionEditor` with a fixed clock and a test token provider.

The session layer borrows three services.

- `Sessions` owns opaque handles, optional actor IDs and the next successful visit's flash. `Sessions.Memory` is bounded and local to one process. Rotation replaces the handle and form token together. Revocation removes the row. Restarting discards all rows.
- `SessionClock` supplies monotonic milliseconds for idle and absolute expiry.
- `SessionTokens` owns issuance and comparison. With the default disabled provider the memory store refuses to create a session. There is no production provider in this package.

Supply the expected site from trusted app configuration. Resolve one cookie with `session_request` before any action. Unsafe methods require an exact Origin and the current session's form token. The journal fixture rejects overrides entirely. Keep the form token out of the cookie, logs and URLs. Use `session_cookie` on creation or rotation and `clear_session_cookie` after revocation. The default cookie has Path=/, HttpOnly, SameSite=Strict, Secure and finite Max-Age. The isolated loopback fixture opts out of Secure for local HTTP only.

Run from the framework workspace.

```sh
blood test web/sessions_tests.blood
blood test --engine native journal/test/session_tests.blood
```

Do not enable real identities without a reviewed token and comparison provider, a supported host and a separate deployment review. Read [Blood's security status](https://github.com/anomalyco/blood/blob/v0.0.24/.github/SECURITY.md), [OWASP session management](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html) and [OWASP form protection](https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html).
