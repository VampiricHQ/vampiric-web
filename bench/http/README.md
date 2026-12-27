# Night Journal HTTP smoke run

For form feedback, reader convergence and CPU during a generated app
journey, use the [three-mode browser exercise](interactive-journal.md).

From this directory, run `blood check && blood lint && blood test`, then
`blood run`. The package uses Blood 0.0.24. It builds a release binary of
`../../framework/journal`, creates a private SQLite database per worker
configuration, binds only to loopback on ephemeral ports, and reaps the
servers and deletes temporary files on exit. The run accepts no network
targets. The source revision comes from Git or,
for an exported source tree, `VAMP_BENCH_REVISION`.

## Correctness gate

Before measurement, an independent HTTP client checks a rejected edit and
preserved escaped input, creates two private drafts, compares draft and
missing detail responses, publishes the first post, withdraws and publishes
it again. The list and detail must agree at each transition. The server
restarts against the same database. Cold and warm visits must both match
the verified detail byte for byte.

Each measured read must return its full accepted response. Writes must
redirect to the correct edit page with Blood’s standard 303 body. The editor must show
the last batch marker when the clients finish. Invalid responses, lost writes,
a startup failure or a shutdown failure drop the entire timing report.
`main_tests.blood` deliberately substitutes a successful response with
incorrect post text and verifies that it yields no latency or rate claim.

## Workloads

Both configurations use the same release binary, four admission slots and
two closed-loop clients with independent HTTP requests. Each case warms
four requests, then measures three batches of 24. Batch elapsed time covers
both clients, including transport and response checks. Individual latencies
include client work through body receipt and decoding. The post-batch
verification read is outside both measurements.

| Case | Timed operation |
| --- | --- |
| `fixed_html` | Render the same local form at `GET /editor/posts/new`, without a record lookup. The server-issued hidden value never enters the report. |
| `sqlite_detail` | Read and render the published `GET /posts/1` from SQLite. |
| `contended_write` | Both clients submit valid updates to the same private draft at `POST /editor/posts/2`. |
| `mixed` | Eight of each operation per batch, with two additional idle `GET /posts/events` connections opened before warmup. |

After the mixed batch, withdrawing the public post must deliver a refresh to each idle client. These post-run checks are outside the measured batch.

### Optional SQLite contention check

Run `blood run -- --held-writer` in this directory to add three trials per
worker count before the standard cases. A separate SQLite connection takes
an immediate transaction on the disposable database. One client tries to
update the private draft. After waiting 100 ms for that request to remain
pending, the other client requests the already published post. The first
request must get a 503, the standard body and a one-second retry hint. The
read must match the complete accepted detail. The editor must still show
the original private draft after all three rollbacks.

Each `overlap` row records both end-to-end durations. `read_first` indicates
which client finished first. The lead starts on the client, so the probe
cannot establish the exact instant the server began its transaction. The
Journal socket regression separately observes the database checkout itself.
These trials deliberately provoke contention and are excluded from the
throughput cases. A slow write can occupy the only HTTP worker even with
independent database readers.

## Reading results

The format follows the S04 worker samples. `raw` retains latency observations
in nanoseconds by client. `result` includes the lower median, nearest-rank
p95, elapsed time and thousandths of a request per second. Server CPU
time uses Linux per-thread scheduler counters only when both snapshots
have the same thread IDs and the total increases. `cores_milli` divides
the measured CPU time by elapsed time in thousandths of a core.
`rss_kib` is the child process resident set immediately after the batch.
The process counters omit the client and compiler. Missing counters,
machine limits and unsupported platforms are identified explicitly.

The first page visit follows a process restart with a previously populated
database. OS file caches may already be warm. The second visit reuses the
running server. Body sizes exclude headers. `text_received_ns` measures
receipt of the first complete escaped post text in an HTTP response chunk.
Browser paint, layout and client asset transfers require a separate browser
run. No timing threshold or comparative ranking follows from this smoke run.

## Shared-host observation on 2026-12-27

The [raw samples](worker-samples.txt) were captured at 05:46:16 UTC on a
shared Linux host with an AMD Ryzen AI 9 HX 370 and logical CPUs 0–23
available. The current cgroup reported no CPU quota or memory cap. Load
averages were 18.43, 21.23 and 29.22 as other builds ran. Night Journal
revision `2f8de26e5b1b` used Blood 0.0.24 with `--release` and a local
SQLite database. Both configurations passed acceptance. All 576 measured
requests passed. Each cell below is the median of three batch statistics,
rounded to the displayed unit.

| Workload | Workers | Requests/s | p50 µs | p95 µs | Server CPU cores | RSS KiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Fixed HTML | 1 | 5,501 | 283 | 692 | 0.741 | 12,188 |
| Fixed HTML | 2 | 7,400 | 218 | 386 | 0.619 | 12,272 |
| SQLite detail | 1 | 2,913 | 497 | 1,127 | 0.828 | 12,228 |
| SQLite detail | 2 | 2,033 | 668 | 1,671 | 0.747 | 12,324 |
| Contended write | 1 | 2,612 | 616 | 1,319 | 0.958 | 12,368 |
| Contended write | 2 | 1,684 | 954 | 2,694 | 0.783 | 12,484 |
| Mixed with idle SSE | 1 | 4,344 | 356 | 836 | 0.799 | 12,388 |
| Mixed with idle SSE | 2 | 2,085 | 870 | 1,382 | 0.806 | 12,508 |

The fixed form returned 1,568 bytes. The published detail returned 1,061
bytes. The contended and mixed update forms sent 112 and 102 bytes.
Each page visit below is a single observation of the 1,061-byte detail.

| Workers | Spawn to ready | Cold process, text received | Warm process, text received |
| --- | ---: | ---: | ---: |
| 1 | 7.194 ms | 1.086 ms | 0.572 ms |
| 2 | 9.568 ms | 1.201 ms | 0.527 ms |

Two workers had higher median throughput for the fixed form and lower
medians on the other three workloads in this run. One-worker mixed
throughput varied from 1,229 to 4,842 requests/s between batches.
This short, sequential shared-host run cannot establish scaling or a
recommended worker count. Repeat on an isolated machine with longer
batches and alternating worker order before making deployment decisions.

## SQLite read isolation on 2026-12-27

The same driver ran `blood run -- --held-writer` against release builds of
[2f8de26e5b1b](held-writer-before.txt) and [that revision with the WAL
reader change](held-writer-after.txt). The identifiers in these exports came
from `VAMP_BENCH_REVISION`. To reproduce the comparison, use this directory
unchanged with the corresponding version of `../../framework`. To reconstruct
the candidate, apply the [Journal changes in 0b60f5f](https://github.com/maplepreneur/vampiric-web/commit/0b60f5f)
under `framework/journal/` to the baseline. The trial used only those changed
files on top of the baseline. Both used
Blood 0.0.24 on the shared Linux host above. At 06:09:22 UTC the load
averages were 41.94, 38.18 and 33.87. At 06:13:23 UTC they were 40.40,
40.03 and 35.66. Both runs had CPUs 0–23 available and no reported cgroup
CPU or memory limit.

| Version | HTTP workers | Detail reads in trial order (ms) | Median (ms) | Read finished first |
| --- | ---: | --- | ---: | ---: |
| One database queue | 1 | 408.431, 400.875, 400.796 | 400.875 | 0 of 3 |
| WAL reader change | 1 | 400.815, 406.355, 401.333 | 401.333 | 0 of 3 |
| One database queue | 2 | 400.726, 401.868, 401.903 | 401.868 | 0 of 3 |
| WAL reader change | 2 | 3.203, 1.192, 1.403 | 1.403 | 3 of 3 |

Both versions returned the same 1,061-byte published detail. Every blocked
POST timed out as expected after roughly 500 ms. With two workers the read
could finish while the write was still pending. One worker still had to
finish the blocked request first. The editor-enabled detail route here
performs a projection directly. A fragment lookup can still wait for the
writer because it can update expiry.

Both builds also passed all 576 regular timed requests and the SSE checks.
The environment was busy, the runs were sequential and each condition has
only three trials. The evidence concerns read latency during a specific
write stall. It does not establish a general throughput gain or support a
recommended worker count. The two-worker process also used more resident
memory in this run, reaching 14,164 KiB versus 12,292 KiB across regular
batch snapshots.

For completeness, the two-worker median rates in the short regular batches
were 3,979 → 2,967 requests/s for the fixed form, 909 → 2,354 for a detail,
648 → 2,090 for contended writes and 1,166 → 1,315 for mixed traffic.
Even the single-worker control varied substantially across runs. Repeat
those loads on an idle machine before drawing conclusions about throughput.
