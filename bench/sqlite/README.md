# SQLite writes through Vampiric

The [native Blood runner](main.blood) exercises [vamp_sqlite v0.0.1](https://github.com/maplepreneur/vamp_sqlite/tree/v0.0.1) with two configurations. Stock uses system SQLite with WAL. Multiwriter uses the same SQLite library and [sqlite-multiwriter 0.7.0](https://github.com/sqliteai/sqlite-multiwriter/tree/2386edd1ed5133d727dc033c0b7fb9f2092b834b) in its threaded mode with `mw_rebase=1`. They share the same transaction code and retry policy. Each trial uses a new local database containing synthetic counters.

## Reproduce

Use Blood 0.0.24 on a machine with thread-safe SQLite and extension loading enabled. Follow the [adapter build instructions](https://github.com/maplepreneur/vamp_sqlite/tree/v0.0.1#install) to build the pinned upstream module and set `VAMP_SQLITE_EXTENSION` to its trusted absolute path. Loading it runs native code. Use a local disk for the scratch directory. A RAM-backed directory will measure different behavior.

From this directory, run these commands. Choose unused output filenames to keep earlier measurements.

```sh
blood pkg fetch
blood check --frozen
blood lint
blood test --engine native
blood build --release sqlite_bench.main -o ./sqlite-bench
BLOOD_JOBS=12 ./sqlite-bench "$VAMP_SQLITE_EXTENSION" "$PWD" 1 100 2 > local-single.csv
BLOOD_JOBS=12 ./sqlite-bench "$VAMP_SQLITE_EXTENSION" "$PWD" 8 100 4 > local-contention.csv
```

The last three arguments are writers (1–32), requested transactions per writer (1–2,000) and rounds (1–20). Defaults are 8, 100 and 4. The runtime must have at least as many parallel slots as writers. The runner creates temporary subdirectories under the supplied absolute directory and removes them after each trial. It never accepts an existing database as input.

## What each timing includes

* Every round runs both backends in both [workloads](workload.blood). For **shared**, every writer increments the same row. For **separate**, each writer increments its own row in the same table. Each row includes 3,000 bytes of padding to spread the rows across pages. The shared workload runs first. The backend going first alternates across workloads and rounds.
* Each Blood pool task opens an independent connection, checks WAL, `synchronous=FULL` and a zero busy timeout, then reads its counter before a common start barrier. Setup can retry a busy connection or initial read up to 200 attempts. A missing writer times out the barrier after five seconds. The runner rejects a sample if any writer finishes before the last writer starts.
* Each transaction uses `sql.tx_write` with `BEGIN IMMEDIATE`, a single bound `UPDATE counters SET n = n + 1 WHERE id = ?`, and commit. A busy result, including a snapshot conflict, rolls back and retries the whole transaction. The delay grows from 100 μs to 1 ms in 100 μs increments with up to 99 μs of deterministic variation. The limit is 2,048 retries per logical operation. The writer checks a 120-second budget between operations. Native I/O itself can still block.
* Throughput divides commits by elapsed monotonic time from the first start to the last finish, rounded down to whole transactions per second. [Nearest-rank latencies](samples.blood) include retries and sleeps for successful logical operations. Counts exclude any work replayed internally by the VFS. These are closed-loop clients. Each worker waits for its current operation before starting the next.
* After every connection closes, a new connection checks the row count, every counter against the number of committed operations, and `PRAGMA integrity_check`. Opening, setup, final connection close and verification are outside the timed interval. These checks verify a clean reopen. They do not test crash recovery.
* A retry exhaustion counts as a failed operation and causes nonzero exit after printing the CSV. A hard error, empty sample, count mismatch, integrity failure or missing overlap rejects the run. Do not compare partial runs as successful completions.

## Local observations on December 29, 2026

With eight active writers, multiwriter increased median throughput and lowered p95 latency. Median individual writes still took about three times as long. With one writer, stock WAL had a small throughput advantage. These numbers describe this synthetic workload on one busy machine.

| Writers and rows | Engine | Commits/s | p50 ms | p95 ms | Total busy retries |
| --- | --- | ---: | ---: | ---: | ---: |
| 1, one row | WAL | 194.5 | 2.59 | 17.25 | 0 |
| 1, one row | Multiwriter | 180 | 2.29 | 13.63 | 0 |
| 8, same row | WAL | 202.5 | 2.48 | 155.00 | 52,224 |
| 8, same row | Multiwriter | 635.5 | 7.68 | 35.22 | 205 |
| 8, separate rows | WAL | 203.5 | 2.70 | 164.64 | 51,981 |
| 8, separate rows | Multiwriter | 558 | 8.18 | 42.53 | 0 |

The [single-writer run](single.csv) has two rounds. Both workloads touch the same single counter at this concurrency, so their four samples per engine are combined. The [eight-writer run](contention.csv) has four rounds per workload, with 100 transactions per writer. Each table entry for throughput or latency is the median of four corresponding CSV values, averaging the middle two. Retries are summed across all four samples. Comparing the median throughput values gives **3.14×** for eight writers on one row and **2.74×** for eight writers on separate rows. Across both runs all 13,600 requested transactions committed, all reopened counters matched, and every integrity check passed.

**The retry budget matters.** An earlier [exploratory run](pilot-256.csv) of the development adapter used 30 operations per writer and 256 retries per operation. Stock WAL exhausted the budget on 10 of 240 shared-row requests and 5 of 240 separate-row requests. Multiwriter exhausted it on none. We raised the limit for both engines in the main experiment to compare the same completed workload. This increases the wait an individual operation can incur. The longest stock write in the main run took 2.73 seconds. Choose application deadlines independently of the benchmark limit. An even earlier development build stopped during connection setup when the native binding could not handle an empty statement pointer. It produced no complete measurements. Both main runs use the published adapter pinned in [package.lock](package.lock).

The test host ran Linux 7.3.8-4-omarchy on an AMD Ryzen AI 9 HX 370 with 12 cores and 24 hardware threads. Scratch databases used Btrfs on local NVMe storage. The release executable linked system SQLite 3.54.1. The multiwriter module was built from upstream `2386edd1ed5133d727dc033c0b7fb9f2092b834b`. Other builds and tests shared this host. The one-minute system load average was 64.06 before the first trial and 67.59 after the last. There was substantial run-to-run variation, including 389–940 commits/s for separate-row multiwriter.

Repeat on a quiet host with representative transactions before choosing a backend. These samples exclude HTTP handling, Rails, application policy checks, secondary indexes, multi-process writers and mixed reader traffic. A deployment with separate server and job processes needs its own experiment with the adapter's process mode.
