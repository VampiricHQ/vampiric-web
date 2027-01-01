# Opt-in usage counts

[Install `vamp_analytics` v0.0.1](https://vampiric.dev/ecosystem/analytics/) with `vamp add analytics` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

A bounded, Blood 0.0.30 counter for fictional app trials. The
package takes no runtime grants and has no setup actions. To use a local
copy, put `analytics.blood` and `package.blood` in `vendor/vamp_analytics/`.
Add that path to the workspace members and declare
`Dep { name: "vamp_analytics", caps: [] }` in the app. Refresh the app lock
with `blood pkg lock`.

## Count a voluntary event

Keep one synchronized store per app and tenant. Choose an allowlist from
`.Opened`, `.Completed` and `.Exported`. Pass retention and monotone clock
readings in seconds. Supply only an authorized app, tenant and local actor
ID. The app owns the consent UI, the authenticated opt-in and withdrawal
actions, and access to the resulting aggregate counts.

```blood
let store = vamp_analytics.Store.new("desk", 12, [.Opened, .Completed], 3600)?
let viewer = vamp_analytics.Subject { app: "desk", tenant: 12, actor: 99 }
store.opt_in(viewer)?
let ticket = store.permit(viewer)
let accepted = store.record(viewer, ticket, .Opened, 120)
```

Call `opt_in` only after an explicit choice. Capture the permit at the
event and supply the current subject when recording it. A stale permit,
changed account, disallowed event or full store returns false. Do not let
that outcome block app behavior. Withdraw with `store.withdraw(viewer)`.
Withdrawal immediately removes that actor's observations and invalidates
held permits, including after another opt-in.

Use `store.count(.Opened, 121)` to read a total. Call `store.purge(now)`
on a maintenance tick to remove expired events even when idle. Counts
and accepted writes also trigger expiry. A store holds at most 1,024
current grants and 4,096 observations. It drops excess events and rejects
new grants at capacity.

The in-memory store forgets all grants and counts at restart. Discard all
tickets with the store. No raw payloads, feature flag dependency, remote
collection, persistent queue or cross-process consistency are provided.

## Verify

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen`
and `blood test --frozen --engine native` in this directory. The
[Web integration trial](../../framework/test/rollout_tests.blood) supplies
identities from the active Web tenant policy. Run it from `framework/`
with the Blood 0.0.30 binary first on PATH using
`blood test --frozen --engine native test/rollout_tests.blood`.
