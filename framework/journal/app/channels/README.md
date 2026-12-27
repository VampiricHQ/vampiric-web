# Experimental posts channel

This prototype is restricted to a separate loopback listener. The normal Journal boot path
leaves `/cable` unregistered. Blood 0.0.24 describes its WebSocket handshake cryptography
as unaudited. Keep the prototype off public networks. See Blood's
[HTTP notes](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md).

Run the fixture from `framework/`.

```sh
blood test --engine native web/websocket_tests.blood journal/test/channel_tests.blood journal/test/sse_tests.blood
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
unsupported. No browser client, channel generator or public deployment is enabled.
