# Experimental posts channel

This prototype is restricted to a separate loopback listener. The normal Journal boot path
leaves `/cable` unregistered. Blood 0.0.30 describes its WebSocket handshake cryptography
as unaudited. Keep the prototype off public networks. See Blood's
[HTTP notes](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/http/README.md).

Run the fixture from `framework/`.

```sh
blood test --engine native web/websocket_tests.blood web/channel_mux_tests.blood web/channel_client_tests.blood journal/test/channel_tests.blood journal/test/multiplex_tests.blood journal/test/sse_tests.blood
```

The fixture binds an ephemeral loopback port and calls `serve_posts_channels` with two
independent session tasks, an active identity provider and a narrow test policy. It
exercises real socket upgrades and ownership transfer. Closing the server signals
both tasks to drain, joins them and closes queued sockets. The default policy denies
access. Test identities and deterministic cookie material only exist in the test build.

## Wire contract

Send a browser WebSocket upgrade to `GET /cable` with the listener's exact host and
origin, version 13 and an authenticated session cookie. A failed handshake responds
with 400, denied access with 403 and a full listener with 503. The route runs inline
on Blood's reactor so the upgrade can detach. A worker cannot perform this transfer.

| Masked client text | Unmasked server text |
| --- | --- |
| `{"action":"subscribe"}` | `{"event":"subscribed"}` |
| `{"action":"refresh"}` | `{"event":"refresh","path":"/posts"}` |

The server fixes the topic and the refresh path. Clients read records through the
ordinary scoped HTTP reader. Neither command accepts IDs, topic names or a second
key. Access is checked at admission, subscription, command and delivery. Revoked
sessions close with 1008. The test covers a separate SSE reader on the same listener.

Only complete, masked text messages of up to 512 bytes and standard control frames
are accepted. A session task keeps at most one pending outbound frame, with a 250 ms
write deadline. The server sends a ping every five seconds and waits at most two
seconds for the matching pong. Fragmentation, binary messages and compression are
unsupported. The listener remains an experimental native fixture. Browser
WebSocket bindings and production deployment stay disabled.

## Two subscriptions on one socket

The [multiplex test](../../test/multiplex_tests.blood) explicitly calls
`serve_channel_listener(move server, signals, true)`. This selects the keyed
protocol on the same loopback path. A keyed listener rejects an unkeyed
command. The original `serve_posts_channels` still selects the protocol above.

| Masked client text | Unmasked server text |
| --- | --- |
| `{"id":1,"channel":"Posts","action":"subscribe"}` | `{"id":1,"channel":"Posts","event":"subscribed"}` |
| `{"id":2,"channel":"Pages","action":"subscribe"}` | `{"id":2,"channel":"Pages","event":"subscribed"}` |
| `{"id":1,"channel":"Posts","action":"refresh"}` | `{"id":1,"channel":"Posts","event":"refresh","path":"/posts"}` |
| `{"id":2,"channel":"Pages","action":"unsubscribe"}` | `{"id":2,"channel":"Pages","event":"unsubscribed"}` |

Create one [ChannelMux](../../../web/channel_mux.blood) per authenticated
socket. The server registers the available names and local paths. Each
subscription requires an active session, the application's access policy
and an explicit `ChannelPolicy` grant for this owner and channel. The
default layer denies access. Commands require `Command`, delivery requires
`Deliver` and loss of subscription or delivery access closes the socket
with 1008. The fixture admits two connections. The reusable mux accepts
up to eight distinct subscriptions per socket. Repeating a matching
subscription acknowledges it without adding a second entry.

The [native client](../../../web/channel_client.blood) uses increasing IDs
within one session. Check `matches(id, name)` before operating on a typed
subscription. Use a local session discriminator with `connect` and never
put it in a frame. A different discriminator clears all prior subscriptions.
On disconnect, wait until `retry_at()` before attempting the same session.
Delays are 500 ms, 1 s, 2 s, 4 s and 8 s. A sixth failed attempt stops
automatic retries. A successful fetch resets the retry counter.

Each connection gets a new generation. Send only the subscription messages
returned by `connect`. Once subscribed, request a refresh, verify the
expected path and GET it using normal HTTP authorization. Call
`fetched(id, generation)` only after that read succeeds. Check `ready(id)`
before showing the result. Late replies from a previous connection are
ignored. The protocol has no write command or replay buffer. The ordinary
HTML and public SSE readers continue to work without this client.

## Private delivery across two processes

[The separate fanout probe](../../../probes/connected/fanout.blood)
binds two ephemeral loopback ports and uses a fresh SQLite file. Its writer
creates the file exclusively. Its subscriber loads membership and samples
the edition cursor from its own connections. The edition changes in the
same transaction as the visible story window. A rollback changes neither.
Neither Journal's normal server nor the public event stream runs this code.

Choose an application implementation of
[`PrivateInvalidations`](../../../web/websocket.blood). Return the latest
committed tenant, topic and revision, or `None` when disconnected. Revision
zero is valid. Create a new [`PrivateFeed`](../../../web/channel_mux.blood)
from a verified tenant channel and one server-owned route per subscription.
Poll at a bounded interval. A mismatched tenant or topic, a revoked grant,
or an invalid command must terminate delivery. Never route a hint through
a shared page cache.

The probe's keyed subscription is
`{"id":1,"channel":"Field","action":"subscribe"}`. The first hint and each
changed revision use the following workflow.

1. Receive `{"id":1,"channel":"Field","event":"invalidate","revision":5}`.
   Only the server knows the tenant and identity. The revision can jump.
2. Fetch `GET /read/stories/field` with the current cookie. The subscriber
   authorizes this read in its own snapshot transaction. Replace the
   entire projection. On denial clear it and stop.
3. After a successful read, send the keyed `refresh` command. This releases
   the feed's one outstanding hint. The next poll samples the latest
   revision. There is no per-reader backlog or replay of private records.

An `offline` hint has a null revision. Use the same HTTP read during
the outage. Restoring the adapter forces a fresh read even when the
revision is unchanged. A new connection gets fresh bindings and starts
with a new snapshot. The subscriber polls at 75 ms, admits two sockets
and uses the same bounded frames, deadlines and heartbeat as Journal.

Run from `framework/` with the checkout of
[Blood Web at the pinned revision](https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa),
Chromium and its matching driver.

```sh
VAMP_BLOOD_WEB=/path/to/blood-web BLOOD_NO_VERDICT_CACHE=1 blood test --engine native test/private_fanout_tests.blood
```

The native test exchanges masked WebSocket commands and checks close
codes. The separate [Blood Web reader](../../../probes/fanout_reader/reader.blood)
uses the full upstream host's `Subs.socket`, `Cmds.socket_send` and
`Cmds.fetch`. The test builds it in a disposable directory against its
own frozen lock and verifies the three upstream host scripts by digest.
The lightweight DOM host used by the ordinary connected reader retains
its HTTP-only transport. Without `VAMP_BLOOD_WEB`, the Chromium case is
reported as skipped. This probe does not enable browser channels in apps.
