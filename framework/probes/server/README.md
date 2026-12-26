# S01 · Native HTTP probe

Use Blood 0.0.24 from `framework/`.

```sh
blood test --engine native probes/server/main_tests.blood
blood run server_probe.main
```

The first test started red with `unbound_name: probe`. The passing implementation binds loopback port 0, sends a real request to `/ping`, checks status 200 and the exact body `pong`, then shuts down the reactor. A failed bind, request or server run fails the test. The client permits cleartext and private addresses only in this probe, which constructs URLs from the assigned loopback port.
