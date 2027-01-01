# Room presence

[Install `vamp_presence` v0.0.1](https://vampiric.dev/ecosystem/presence/) with `vamp add presence` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

An opt-in Blood 0.0.24 package for ephemeral rosters. One application-owned `Room` tracks one tenant and room. Its only public wire projection is a list of display labels and typing flags. It has no storage, network or clock capabilities.

## Use a room

Resolve an active account and session on the server. Implement `vamp_presence.Directory` with the same current membership and display rules used by the application. Its `allowed` method rechecks each lease during activity and delivery. Its `label` method can withhold a member from an individual viewer.

```blood
let room = vamp_presence.Room.new(.{ tenant: 10, room: 1 })?
let visit = vamp_presence.Visit { actor: scope.actor, session: session_ref }
room.touch(visit, tab, .Present, now_ms)?
let roster = room.read(visit, now_ms)?
```

Keep the room in a bounded registry or behind an application-owned lock. Use one monotonic server clock in milliseconds. Keep session references opaque and unique. A tab number distinguishes connections in a session and carries no authority.

- `.Present` renews a lease. `.Typing` renews it and starts the typing timer. `.Stopped` or `.Reconnected` clears that tab's typing flag. Any typing tab marks the member as typing.
- Reads expire inactive tabs without renewing them. Multiple active tabs and sessions for the same account produce one member. Use `sweep` on idle rooms to release expired or revoked slots.
- Invalidate a session in the application's identity store before `room.sign_out(visit)`. Sign-out removes that session's tabs immediately. Failed membership checks remove all affected leases, including those belonging to a disconnected browser.

Defaults allow 64 members and four tabs per member. Leases last 30 seconds and typing lasts three seconds. Configured limits cannot exceed 256 members, eight tabs per member or five minutes per lease. Labels over 96 bytes, blank labels and labels containing control bytes are withheld.

## Verify

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen` and `blood test --engine native --frozen` here. For the [Chromium trial](../../framework/test/browser/presence_tests.blood), use the [connected reader prerequisites](../../framework/probes/connected/README.md#ordinary-chromium-with-blood-wasm). From `framework/`, point `VAMP_BLOOD_WEB` at that pinned checkout and run

```text
blood test --engine native --frozen test/browser/presence_tests.blood
```

The [loopback fixture](../../framework/test/fixtures/presence/listener.blood.in) reuses the connected reader's test identities. A Blood Wasm client replaces the full authorized roster on each successful poll and clears stale names on failure. Test-only clock controls let the browser test expire typing and a suspended tab's lease independently.

Presence is process-local and disposable. Applications own durable membership, messages, edits and moderation. The fixture's fixed accounts, controllable clock and control routes are for local tests only.
