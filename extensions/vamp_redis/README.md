# Shared public fragments and request budgets

[Install `vamp_redis` v0.0.1](https://vampiric.dev/ecosystem/redis/) with `vamp add redis` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This optional Blood 0.0.30 package speaks a small subset of RESP2 to
a loopback Redis server. It needs no setup action. No generated app
connects to Redis by default. Applications can continue using
`vamp_web.MemoryFragments` and the SQLite `vamp_throttle` provider.

For a local trial, copy `redis.blood` and `package.blood` to a workspace
member such as `vendor/vamp_redis`. Add
`Dep { name: "vamp_redis", caps: [.Clock, .Fs, .Net, .Stdio] }` to the
app, include the [transitive SQL grant](workspace.blood) for the pinned
throttle adapter and run `blood pkg lock`. The SQLite grant applies to
the test driver. Runtime calls use the clock and network.

## Choose each binding explicitly

```blood
let binding = vamp_redis.Binding { app: "press", tenant: 7, generation: 1, port: 6379 }
let cache = vamp_redis.Fragments { binding: binding.clone() }
let budget = vamp_redis.Budget { binding }
```

Use a trusted configuration for every field. Fragments and counters
have separate prefixes. Set separate ports to isolate their capacity
and failures. The app, tenant and generation partition both stores.
Advance generations deliberately. Changing a rate generation creates
a new budget.

* Only cache public bytes. Check current visibility, locale and all
  dependencies before reading. Use `vamp_web.FragmentKey.digest()` with
  the current revision. Recheck visibility before computing HTTP
  validators. On withdrawal, deny the request even if `remove` fails.
  Give republished content a new revision.
* A hit returns the stored string. On a miss render locally and call
  `put`. On bypass render locally without depending on a write. Values
  are limited to 16 KiB. Set a positive millisecond lifetime up to an
  hour, shortened to the next scheduled visibility change. Use a
  bounded Redis memory allocation. A refused write leaves the rendered
  response usable.
* Supply a `vamp_throttle.Policy`, app-keyed subject digest and trusted
  UTC Unix seconds to `consume`. Use consistent clocks and policy
  definitions across processes. The counter and expiry share one
  Redis transaction. Denied attempts increment the counter as well.
  Each fixed window has its own key. Counters expire one period after
  the last attempt, with periods bounded to one day. A new window
  starts exactly on its UTC boundary.
* Return 429 with the decision's retry delay on a limit denial. For
  protected writes treat `.Unavailable` as a 503 and stop. Never retry
  an uncertain increment in the same request. Use `noeviction` and
  provision memory and persistence for the counter workload. Losing
  counter data can admit extra requests. Keep the transactional job
  queue in its database.

This binding opens one connection per operation on 127.0.0.1, with
a 250 ms connect timeout, a bounded nonblocking send and a 500 ms
reply deadline. Use a trusted local service. Remote endpoints, TLS,
authentication, pooling and failover are outside this adapter.

## Verify locally

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen`
and `blood test --frozen --engine native` here. The package tests need
no Redis daemon.

To run the [Web trial](../../framework/test/shared_store_tests.blood),
put Blood 0.0.30 first on PATH. Use a local Docker daemon with the
pinned image preloaded. From `framework/`, run the following.

```sh
docker pull redis@sha256:7f7d30b7fdd09467bac58198a1f166dd69789d348d4fe859cccb20e0cf287fbe
VAMP_TEST_REDIS=1 blood test --frozen --engine native test/shared_store_tests.blood
```

The [consumer](../../framework/test/fixtures/shared_store/consumer_tests.blood.in)
starts two loopback Web processes and a private disposable Redis 7.4
container with 32 MiB, no eviction and an append-only log. It stops
and restarts that container while the servers stay up. It checks
combined counts, stale fragments after failed removal, current
validators, expiry and the independent SQLite baseline, then removes
the container and its anonymous volume.
