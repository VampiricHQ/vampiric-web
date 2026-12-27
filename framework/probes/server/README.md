# S01 · Native HTTP probe

Use Blood 0.0.24 from `framework/`.

```sh
blood test --engine native probes/server/main_tests.blood
blood run server_probe.main
```

Expect two passing tests and `entered=true ping=true second_worker=true released=true`. A missing observation makes the executable exit unsuccessfully. The probe binds loopback port 0. Each request uses its own connection to the assigned port. The cleartext and private-address client settings stay local to this probe.

## What the tests prove

1. The ping test started red with `unbound_name: probe`. The reactor now replies to `/ping` with status 200 and exactly `pong`, then shuts down after the client finishes.
2. With `http.WorkerLane.None` the concurrency test failed at `assert observed.entered`. The first test keeps this configuration as a negative control. Both worker routes deliberately return 500 if dispatched inline.
3. With two workers and four admission slots, `/hold` signals entry and waits. The client records the replies to `/ping` and `/work` before releasing the first worker. A gate timeout returns 504, so a late reply cannot turn a stalled run into a pass. The pool closes before the task joins.

The probe requires `http.WorkerPool.max_workers() >= 2`. An unsupported host reports `WorkerLimitExceeded`. This demonstrates concurrent progress while one worker waits. S04 measures CPU parallelism and overload separately.
