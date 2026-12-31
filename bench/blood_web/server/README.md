# Comparing SQLite article readers

The same Blood client requests `GET /posts/1/` over HTTP/1.1 on
loopback. Vampiric runs the [Field Notes probe](../../../framework/probes/publication/)
unchanged. The [Blood Web adapter](upstream/main.blood) renders the
equivalent page with `web.http.page` in static HTML mode, querying
SQLite on each request. Both use the same projection, visibility
predicates, ordering, public routes and publication time.

## 31 December 2026

[Confirmation trials](confirmation.csv) · [Static export experiment](../README.md)

The [Web 630ccf3](https://github.com/VampiricHQ/web/commit/630ccf324b35be7085d0e6c90dfcfe94bbfb032c) run used the same driver and Blood Web server as the previous checkout. We rebuilt Field Notes from the committed framework sources. All 7,200 responses passed. Blood Web had higher throughput in eight pairs. The p95 ranking reversed on the shared machine, so these runs do not establish a consistent latency advantage.

| Median across 12 confirmation trials | Vampiric | Blood Web |
| --- | ---: | ---: |
| Requests per second | 8,442 | 8,833 |
| First article text p50 | 112.12 µs | 107.56 µs |
| First article text p95 | 140.28 µs | 142.77 µs |
| Full response p50 | 112.15 µs | 107.60 µs |
| Full response p95 | 140.33 µs | 142.82 µs |
| HTML body | 386 B | 450 B |
| Process RSS after requests | 8,732 KiB | 8,786 KiB |
| Failed measured responses | 0 of 3,600 | 0 of 3,600 |

### [Earlier development checkout](checkout.csv)

| Median across 12 trials | Vampiric | Blood Web |
| --- | ---: | ---: |
| Requests per second | 6,323 | 7,321 |
| First article text p50 | 135.59 µs | 115.67 µs |
| First article text p95 | 268.70 µs | 211.19 µs |
| Full response p50 | 135.63 µs | 115.70 µs |
| Full response p95 | 268.79 µs | 211.29 µs |
| HTML body | 386 B | 450 B |
| Process RSS after requests | 8,722 KiB | 8,780 KiB |
| Failed measured responses | 0 of 3,600 | 0 of 3,600 |

Blood Web had the higher median request rate in this run. Individual
trials ranged from 3,483 to 8,699 requests/s for Vampiric and 4,168 to
9,495 for Blood Web. Both won some pairs. The [earlier run](before-sync.csv)
used identical native server binaries and returned different medians of
7,425 and 8,847 requests/s. These short runs on a shared
host include the cost of the client and opening a connection each time.
They do not estimate saturation throughput or separate the cost of the
view from the database, HTTP stack, compiler or connection setup.

## What the driver verifies

1. Seed one SQLite database with a published article, a scheduled article
   and a draft. Start each process on a fresh byte-for-byte copy. Both use
   an ephemeral loopback port, a single inline handler, 256 connections
   maximum, a 1 MiB request body limit, 15 s read and write limits and
   a 5 s drain. No worker lane, reverse proxy or response cache is used.
2. Before timing, start each application at 43,199 and again at 43,200.
   Require an explicit ready event. The second article first appears at
   43,200. Verify each public page's title, escaped body, links, canonical
   URL and image, plus identical CSS and SVG content. Verify a draft and
   an unknown ID return the same 404 body. Differences in document wrappers
   and HTTP headers, including Blood Web's security headers, are preserved.
3. Discard the preflight and run twelve pairs at 43,200. Alternate which
   server starts first. Run one at a time and repeat the page checks. Warm
   up with 20 detail requests, then time 300 sequential fresh connections
   per process. Check 200, HTML, identity encoding and the full approved
   response bytes every time. No warmup or process startup contributes to
   measured times.
4. In each visit start the clock just before opening the stream. Record the
   first chunk containing the complete escaped article sentence and the
   end of the body. These are socket observations. Both servers buffer
   their documents, which explains the near-identical times. Browser
   paint, progressive rendering, compression, TLS, keep-alive and concurrent
   load are outside this experiment. Throughput uses elapsed batch time,
   including request construction, validation and closing the stream.
   Per-trial p50 averages the two middle values and p95 uses nearest rank.
   Report the median of each column, with integer division rounded down.
5. Sample the child's Linux `VmRSS` after the batch. Withdraw the first
   story through a separate SQLite connection and recheck both the
   archive and detail routes on the same running server. Require a clean
   exit on SIGTERM. Any failed check suppresses the entire timing report.

## Reproduce

Start at the repository root. Use Blood 0.0.24 for the Field Notes probe
and driver. Only the isolated adapter uses 0.0.28 for
[Blood Web 6c5bf35](https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa).
The locks include the respective HTTP and SQLite packages. The
[host and working-tree notes](../README.md#environment) apply here as
well. Concurrent development builds were active during this run.

```sh
export PATH="$HOME/.blood/toolchains/v0.0.24:$PATH"
upstream_blood="$HOME/.blood/toolchains/v0.0.28/blood"
root="$PWD"
case_dir=$(mktemp -d)
cd framework
BLOOD_JOBS=2 blood build --release --frozen field_notes.main -o "$case_dir/vamp-server"
cd "$root/bench/blood_web/server/upstream"
"$upstream_blood" check --frozen
"$upstream_blood" lint --frozen
"$upstream_blood" test --frozen
BLOOD_JOBS=2 "$upstream_blood" build --release --frozen blood_reader.main -o "$case_dir/web-server"
cd ..
blood check --frozen
blood lint --frozen
blood test --frozen
BLOOD_JOBS=2 blood build --release --frozen paired_reader.main -o "$case_dir/paired-reader"
taskset -c 0-3 "$case_dir/paired-reader" "$case_dir" 12 > "$case_dir/observed.csv"
"$case_dir/paired-reader" --summary "$case_dir/observed.csv"
"$case_dir/paired-reader" --summary confirmation.csv
"$case_dir/paired-reader" --summary checkout.csv
```

| Native artifact used here | SHA-256 |
| --- | --- |
| Confirmation Field Notes | `8d5315b8d127389fdf682f568c24620047032e3aa1aa9cf1afb401ed5e3b70a2` |
| Field Notes | `08b71c075b41ac0368160efec9e7adddc21b8fa77c487aa1aba97dba1ba773fc` |
| Blood Web | `84890e39f395ebd5026be48ad681267cce8ea69bf3fd5e27744cfa819b516d50` |
| Driver | `0fda225ab97edc16c7c6ebae66d2cb2b56f3e0f4886d202246ad13a06735ec29` |
