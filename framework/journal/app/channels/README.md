# Experimental posts channel

This prototype is restricted to a separate loopback listener. The normal Journal boot path
leaves `/cable` unregistered. Blood 0.0.24 describes its WebSocket handshake cryptography
as unaudited. Keep the prototype off public networks. See Blood's
[HTTP notes](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md).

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
