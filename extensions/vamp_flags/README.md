# Request-scoped flags

[Install `vamp_flags` v0.0.1](https://vampiric.dev/ecosystem/flags/) with `vamp add flags` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This Blood 0.0.30 package has no setup actions or runtime grants.
For an app, copy `flags.blood` and `package.blood` into `vendor/vamp_flags/`,
include that path in the workspace members and declare
`Dep { name: "vamp_flags", caps: [] }` in the app. Refresh the app lock
with `blood pkg lock`.

## Run one rollout

Create one long-lived binding per application, tenant and feature. Apply
trusted server configuration with increasing positive version numbers and
a percentage from 0 to 10,000 basis points. Handle `vamp_flags.Invalid`
before installing a rule. A fresh flag starts disabled.

```blood
let flag = vamp_flags.Flag.new("desk", 12, "summary")?
flag.update(1, 2500)?
let viewer = vamp_flags.Viewer { app: "desk", tenant: 12, actor: 99 }
let decision = flag.resolve(viewer)
let show_summary = flag.enabled(decision, viewer)
```

Resolve actor and tenant from current membership. Check the operation's
policy first and again before each protected action. Use the same decision
for HTML and JSON in this request, passing the current binding and current
viewer to `enabled`. Drop the decision at the request boundary. Keep
personalized responses out of fragment caches and set their Cache-Control
header to `vamp_flags.CACHE_CONTROL` before any public validator step.

Increasing the percentage preserves previously included accounts. Updating
to zero percent affects new requests. Calling `flag.disable(2)?`
immediately invalidates earlier decisions when next checked against that
binding. An update with a higher version can reopen the rollout for new
requests. Already delivered bytes cannot be recalled.

The binding is local. Keep its owner synchronized, publish revisions to
all processes explicitly and do not share snapshots across restarts.
Missing bindings or unavailable policy data should render the default
variant. There is no network, storage, analytics or permissions provider.

## Verify

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen`
and `blood test --frozen --engine native` here. The [Web trial](../../framework/test/rollout_tests.blood)
exercises real request handling and validator policy with an independent
analytics package. To run it from `framework/`, put the Blood 0.0.30
binary directory first on PATH and run
`blood test --frozen --engine native test/rollout_tests.blood`.
