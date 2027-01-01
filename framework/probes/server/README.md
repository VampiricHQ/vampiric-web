# S01 · Native HTTP probe

Use Blood 0.0.30 from `framework/`.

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

## S04 · Admission and disconnects

The worker tests now use the same [worker lifecycle](../../server/http_worker.blood) as the journal. The positive probe emits its assigned port in a readiness event before its observations. The negative control deliberately omits the worker lane.

```sh
blood test --engine native probes/server/main_tests.blood probes/server/parallel_tests.blood
```

One worker and two admission slots make the queue deterministic. A held request and a queued request fill both slots. Another worker GET must receive 503 with a one-second retry delay while ping still responds. Counters classify these bodyless GETs by subtracting overflow rejections from worker heads, and count handler entry and exit separately. A fresh worker request succeeds after release.

Two more runs disconnect both admitted clients. One checks that new peers receive only their own replies, using two connection slots. The other asks for shutdown while the first worker is held, then checks that the queued handler never runs and no jobs remain after the active worker returns. A disconnected client cannot reliably interrupt a running handler.

## S04 · CPU parallelism

From `framework/`, run the worker comparison with cached test verdicts disabled to collect new measurements.

```sh
BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --show-output probes/server/parallel_tests.blood -k "one and two worker children"
```

The [native driver](benchmark_tests.blood) builds one release binary in a temporary directory. It starts separate loopback servers with one and two workers and four admission slots each. After four warmup requests, each of three batches uses two concurrent clients sending twelve GETs apiece. Every request checks for status 200 and the exact body `972786`. The client sends SIGTERM after the last batch and checks a clean exit. Failures trigger scoped cleanup.

Each `/cpu` request performs 8,388,608 iterations of bounded integer arithmetic. The handler checks the live request ID and a five-second deadline between chunks of 65,536 iterations. It distinguishes cancellation from timeout. Blood's initial cancellation flag is a snapshot. The reactor removes the live ID when it observes closure, which can be later than the physical disconnect.

The [Linux scheduler counters](https://docs.kernel.org/scheduler/sched-stats.html) give nanoseconds spent on CPU per thread. The driver sums them for the server PID under `/proc/PID/task/*/schedstat` immediately before and after the batch. If counters are missing, fail to advance or the thread set changes, CPU parallelism is unverified for that batch. The client and compiler are separate processes. Timing has no CI threshold.

Raw rows list request times in nanoseconds, first client then second. Each summary uses nearest-rank p50 and p95, wall time, server CPU time, requests per second scaled by 1,000 and CPU seconds per elapsed second scaled by 1,000. This synthetic worker workload exercises the HTTP runtime. SQLite throughput and browser latency require separate measurements.

### Local result on 2026-12-26

The [raw observations](worker-samples.txt) cover 144 measured requests with zero failures. The table reports the median of three batch values per configuration.

| Workers | Requests/s | Server CPU cores used | p50 ms | p95 ms |
|---|---:|---:|---:|---:|
| 1 | 43.034 | 0.998 | 46.234 | 52.134 |
| 2 | 83.934 | 1.941 | 23.446 | 26.244 |

Two workers consumed more than one CPU core across all three runs and nearly doubled throughput on this workload. Hardware was an AMD Ryzen AI 9 HX 370 with 12 physical cores and 24 logical CPUs available, Linux 7.3.6-17-omarchy, no CPU quota on the test process cgroup, Blood 0.0.30 with `--release`, and a reported pool limit of 286 workers. An initial validation shared the host with other builds. For the recorded repeat, those builds were paused and no other Blood process was present at either boundary.

## P06 · Probe a local release

The test harness can mount this executable as a read-only file inside a
disposable network namespace. Its private mode accepts a path, the expected
HTTP status and a body marker. For example, run
`/probe --rehearse /posts 200 Camellia` inside the test container.
The target is fixed to loopback port 3000. An empty marker checks status
alone. A single asterisk requires a nonempty body. The probe retries startup
for six seconds with a five-second deadline per request. It prints only
the verified path and status. No probe is added to the release image.
