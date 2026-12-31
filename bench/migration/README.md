# From generated Rails to generated Vampiric APIs

This exercise times the full request path for two small SQLite reads. Both
applications use their own generated routing, model, SQL adapter and JSON
serialization. The [Blood runner](main.blood) emits 20 fictional meeting posts.
Nothing connects to a real app or payment provider.

| Operation | Rails 8.1 | Vampiric | Required response body |
| --- | --- | --- | --- |
| Detail | `GET /posts/10` | `GET /api/v1/posts/10` | One 55-byte JSON object |
| List | `GET /posts` | `GET /api/v1/posts` | The same 20 rows in a 1,103-byte JSON array |
| Missing | `GET /posts/21` | `GET /api/v1/posts/21` | 404, checked outside timing |

Rails runs the unmodified API scaffold. Its detail uses `Post.find` and its
index loads `Post.all`. The Vampiric API maps a typed public record and uses
an ordered, bounded reader query. Both return ID, title and body. The
[fixture patch](public_posts.patch) opens the generated reader only for IDs
1 through 20 and tests that row 21 remains hidden. Apply it only to this
throwaway benchmark. A real application needs its own tenant and publication
rules. The Rails generator's unrestricted index would return additional rows
if the table grew.

## Local observations on December 29, 2026

The two generated apps served all 320,000 timed reads with HTTP 200, the
expected aggregate response sizes and no client errors. The table uses the
median of four rounds for each metric, averaging the two middle values.
Each ratio divides the two unrounded throughput medians. See the
[32 observations](observations.csv) for individual rates, p50, p95 and p99.

| Read | Clients | Rails req/s | Vampiric req/s | Throughput ratio | Rails p95 | Vampiric p95 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| One post | 1 | 3,041 | 16,646 | 5.47× | 0.707 ms | 0.094 ms |
| One post | 8 | 5,981 | 60,278 | 10.08× | 2.977 ms | 0.187 ms |
| 20 posts | 1 | 2,253 | 15,160 | 6.73× | 0.912 ms | 0.101 ms |
| 20 posts | 8 | 4,631 | 52,285 | 11.29× | 3.779 ms | 0.238 ms |

These are **short bursts**. At eight clients the list varied from 2,895
to 5,822 requests/s for Rails and 43,833 to 72,261 for Vampiric. Some Blood
batches lasted only 0.12 seconds. The shared host, short durations and tiny
working set limit extrapolation to production workloads.

## What the numbers cover

Each round starts fresh processes for the two frameworks, one at a time.
Rails goes first in rounds 1 and 4. Detail goes first in rounds 1 and 3.
The [Blood harness](main.blood) checks status, media type, exact JSON and a
missing row before and after each server's measurements. Each endpoint gets
one and eight concurrent HTTP/1.1 keep-alive clients, in that order. Every
cell gets 1,000 warmup requests and 10,000 timed requests with `oha`.
Both phases require only 200 responses, zero client errors and the
expected aggregate body size. Individual timed bodies
are counted by size. The harness emits one CSV only after all checks pass.

* The host ran Linux 7.3.8-4-omarchy on an AMD Ryzen AI 9 HX 370 with
  12 physical cores and 24 hardware threads. Both servers had CPUs 0–3.
  Four client threads had CPUs 4–7. Other work shared the machine.
  Each raw sample records the host's one-minute load average before timing.
* Rails 8.1.4.1 used Ruby 4.0.10, Puma 8.2.1, two worker processes with
  three threads each, the production environment, fatal logging and the
  sqlite3 2.10.2 gem.
* Vampiric Web at `f794c27` used the Blood 0.0.24 `--release` compiler flag
  and the generated app's default development runtime profile, two HTTP
  workers, two SQLite tasks and 64 in-flight slots. Both databases were
  files on tmpfs. The tiny working set fits in memory.
* This excludes startup, writes, TLS, authorization, browser rendering,
  jobs and calls to external services. For a capacity estimate, repeat the
  comparison at the same offered load with representative data and traffic.
  Report p95 latency, memory use and error rate alongside throughput.

**Capacity limit.** A preliminary time-based load trial returned HTTP 429 after
the generated app accepted 60,000 requests in one minute. The harness discarded
those timings. Fixed batches keep each process below that threshold at 44,000
requests plus contract checks. The [release runtime profile](../../framework/web/CONFIG.md)
defaults to 6,000 requests per minute per listener. A release-optimized
binary and the release runtime profile are separate settings. Test the
deployment's chosen limit and overload behavior before sizing a server.

## Reproduce

Put a [source build of Vamp CLI](https://github.com/VampiricHQ/cli#build-from-source) on `PATH` for the controller output option. Record the CLI and framework revisions together, since each CLI build carries its own generator templates.

Use a disposable Linux directory. The commands assume the checkout root
as the starting directory, `blood`, `rails`, Bundler 4.0.20, local gems,
`patch`, the SQLite CLI, `curl`, `taskset`, `oha` 1.17.0 and available loopback
ports 46190 and 46191. Adjust the two CPU sets in the runner together on a
different host. Keep the run directory outside any application checkout.

```sh
set -e
repo=$PWD
bench="$repo/bench/migration"
trial=$(mktemp -d /tmp/vamp-migration-XXXXXXXX)
vamp version
cd "$bench"
blood check
blood lint
blood test
blood build -o "$trial/compare"

cd "$trial"
rails _8.1.4.1_ new rails_api --api --minimal --no-rc --skip-git --skip-docker \
  --skip-dev-gems --skip-bootsnap --skip-thruster --skip-rubocop --skip-brakeman \
  --skip-bundler-audit --skip-ci --skip-kamal --skip-bundle --quiet
cd rails_api
bundle install --local
bin/rails generate scaffold Post title:string body:text --no-timestamps
RAILS_ENV=production RAILS_LOG_LEVEL=fatal DATABASE_URL=sqlite3:storage/bench.sqlite3 bin/rails db:migrate
../compare --fixture | sqlite3 storage/bench.sqlite3

cd "$trial"
vamp new vamp_api --api --local "$repo/framework/web"
cd vamp_api
vamp generate migration CreatePosts title:str body:str
vamp generate model Post
vamp generate controller Post --output json
patch -p1 < "$bench/public_posts.patch"
blood check
blood lint
blood test
blood build --release vamp_api.main -o api
./api db migrate --database bench.sqlite3
../compare --fixture | sqlite3 bench.sqlite3

cd "$trial"
./compare > observations.csv
cat observations.csv
```

Keep the CSV and the generated Gemfile.lock if you need to reproduce the
exact local gem selection. The two log files in the trial directory describe
the latest server starts. The generated apps and their databases are disposable.
