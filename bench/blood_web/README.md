# Comparing whole static exports with Blood Web

The [SQLite reader](server/README.md) is a separate HTTP experiment. This
one compares two native feed exporters on the same 252-page site. The
independent [Blood driver](main.blood) refuses to report a run if a page,
asset, visibility check, process exit or expected change count fails.

## Results on 31 December 2026

### Web 0.0.19 development check

We generated a fresh `field_notes` with [CLI dfa1c14](https://github.com/VampiricHQ/cli/commit/dfa1c14eb61418b1fe87e80c17555a3ebbece9e9)
and the [Web runtime at b8e19a4](https://github.com/VampiricHQ/web/commit/b8e19a40fe34ab66414c5eb314ec03e581c5cca0).
We used the same `--static --hemocortex --no-wasm --no-seo` options, fixtures,
paired driver and [Blood Web 6c5bf35](https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa)
adapter as the earlier run. Each pair checks all output before recording
a time. The table shows milliseconds and the number of paired trials in
which Vampiric finished first.

| [48 alternating pairs](development-0.0.19.csv) | Vampiric median | Blood Web median | Files changed | Faster pairs |
| --- | ---: | ---: | ---: | ---: |
| First export | 8.07 | 9.77 | 255 | 33/48 |
| Unchanged | 11.53 | 12.02 | 0 | 34/48 |
| One body edit | 10.62 | 13.45 | 1 | 38/48 |
| Withdraw newest | 11.86 | 12.09 | 3 | 32/48 |

The machine was compiling other projects. One Vampiric edit took 216.63 ms
and one Blood Web withdrawal took 103.60 ms. In the separate
[initial 12 pairs](development-0.0.19-initial.csv), the first-export
medians were 10.50 and 10.52 ms. Compare each pair within a run.
These results cover the precompiled feed exporters. Browser loading,
database work and the cost of compiling the app are outside the timer.

### [Shared layout and direct stage writes](optimized.csv)

We generated a new static Hemocortex starter from [Web b7dc248](https://github.com/VampiricHQ/web/commit/b7dc248fe42cfadc5c7f5873be63ee2a8cf82c19) and [CLI 1fc98fa](https://github.com/VampiricHQ/cli/commit/1fc98fa5c354d2ce2b6c6ef67aa46f479725ffef).
The driver, fixture and Blood Web executable match the confirmation run.
Times show the median and range in milliseconds across 48 alternating
pairs. The last column counts pairs with a lower Vampiric time.

| Whole export | Vampiric | Blood Web | Files changed | Faster pairs |
| --- | ---: | ---: | ---: | ---: |
| First export | 5.24 (3.31–7.89) | 6.52 (4.37–11.97) | 255 | 42/48 |
| Unchanged | 7.61 (5.21–8.65) | 8.79 (6.31–10.45) | 0 | 43/48 |
| One body edit | 7.64 (4.73–10.41) | 8.67 (6.22–10.48) | 1 | 43/48 |
| Withdraw newest | 7.61 (5.46–10.60) | 8.61 (6.00–10.61) | 3 | 38/48 |

Both programs still render every page. The generated view builds the
typed layout fragments once per export and escapes each article separately.
In a newly created article directory it opens the file exclusively at mode
0600 before umask, then checks both write and close. Existing pages retain
atomic replacement and their previous mode. A new staged page no longer
requires a file and directory sync. The stage is disposable and the result
does not measure power-loss durability. Blood Web also stages pages without
a per-page disk sync.

Before timing, we compared the 255 initial files with the earlier Vampiric
exporter. Every byte matched. We also checked a repeat export in place with
a changed file mode. Separately, a missing image stopped `vamp build` and
left the previous publication intact.

### Earlier runs

Each cell gives median elapsed milliseconds and the observed range over
12 alternating pairs. The blocks are separate runs. Compare columns
within each block. The Blood Web adapter and its inputs stayed fixed.

| [Web 630ccf3 and CLI 5ebe9fa](confirmation.csv) | Vampiric | Blood Web | Files changed |
| --- | ---: | ---: | ---: |
| First export | 8.74 (8.50–10.39) | 7.49 (6.77–8.69) | 255 |
| Unchanged | 11.90 (9.99–12.67) | 9.72 (7.87–10.91) | 0 |
| One body edit | 11.50 (10.10–12.49) | 9.59 (9.03–10.85) | 1 |
| Withdraw newest | 11.76 (10.92–12.84) | 9.53 (8.88–10.79) | 3 |

| [Working checkout](checkout.csv) | Vampiric | Blood Web | Files changed |
| --- | ---: | ---: | ---: |
| First export | 10.82 (9.28–18.35) | 8.11 (7.14–10.99) | 255 |
| Unchanged | 13.26 (11.25–22.84) | 11.10 (10.38–20.63) | 0 |
| One body edit | 13.20 (10.98–14.91) | 11.08 (9.32–22.46) | 1 |
| Withdraw newest | 13.65 (11.89–18.61) | 11.64 (10.42–21.61) | 3 |

| [Released CLI 0.0.17](release.csv) | Vampiric | Blood Web | Files changed |
| --- | ---: | ---: | ---: |
| First export | 8.71 (7.64–9.91) | 7.06 (4.41–10.30) | 255 |
| Unchanged | 11.11 (10.27–13.08) | 9.45 (8.21–11.56) | 0 |
| One body edit | 11.56 (9.35–18.88) | 9.45 (8.31–11.84) | 1 |
| Withdraw newest | 12.15 (10.13–18.41) | 10.14 (8.35–15.35) | 3 |

Blood Web had the lower median in all four cases in these earlier runs. The ranges
overlap. In particular, an unchanged result means zero differences in
content. Both exporters still render every page on each pass.

- Before withdrawal both write 252 pages, one CSS file and two PNGs.
  Output sizes are 446,800 bytes for Vampiric and 432,436 for Blood Web.
  After withdrawal the archive and homepage change, one file disappears,
  and the totals fall to 445,869 and 431,562 bytes across 254 files.
- The first export has no previous tree to remove. Every timer includes
  creating a stage, launching one precompiled command, decoding the feed,
  rendering, writing, promoting the directory and removing any old tree.
  Compilation, dependency resolution, fixture preparation, input changes
  and output verification are outside the timer. No incremental caches,
  watchers, browser code, database calls or network fetches run in it.
- The [fixture](fixture.blood) follows the
  [public static benchmark](https://github.com/VampiricHQ/vampiric.dev/tree/a1fe6aad20b024c92e138835aae300a10faf2f93/benchmarks/static).
  It includes 250 public stories and a private draft. The homepage lists
  five recent posts. The archive lists all visible posts newest first.
  Each trial gets a new temporary directory. A complete preflight runs
  first and is discarded. Order flips on each step and again each trial.
- The driver checks each expected path, the complete `<main>`, title,
  navigation, link and image counts, absence of scripts and draft content,
  exact CSS and PNG hashes, total file count and changes by SHA-256.
  Document wrappers, whitespace and footers can differ.
- Vampiric uses the generated `field_notes.site.feed.main`. Its normal
  cover validation includes PNG and digest checks, and it combines the
  theme and view CSS. The [Blood Web adapter](upstream/main.blood)
  uses `web.build.Site.add_page`, `add_raw_file` and `build`. It checks
  cover names and receives the same finished CSS, with no sitemap, runtime
  or pruning in a fresh stage. The verifier checks all shipped assets on
  both sides. Timings include those differences in application work.
- This measures whole exports from precompiled programs. It cannot tell
  us the cost of installing, compiling, running `vamp build` with a
  database, or updating a long-lived development server.

## Reproduce

Start at the root of this repository. Use Blood 0.0.30 for Vampiric and
the harness. Only the isolated [adapter package](upstream/package.blood)
uses Blood 0.0.28, as required by
[Blood Web 6c5bf35](https://github.com/anomalyco/blood-web/tree/6c5bf35a295272aa863b7b6f11ff21ebdbd56eaa).
The package locks pin the transitive dependencies. The commands assume
both toolchains, Git, Linux `taskset`, the public fixture checkout and a
matching CLI are available. Initial app scaffolding needs access to its
pinned provider packages.

```sh
export PATH="$HOME/.blood/toolchains/v0.0.30:$PATH"
upstream_blood="$HOME/.blood/toolchains/v0.0.28/blood"
root="$PWD"
case_dir=$(mktemp -d)
fixture=a1fe6aad20b024c92e138835aae300a10faf2f93
git -C ../vampiric.dev show "$fixture:brand/previews/identity.png" > "$case_dir/identity.png"
git -C ../vampiric.dev show "$fixture:brand/previews/project.png" > "$case_dir/project.png"
cd bench/blood_web
blood check --frozen
blood lint --frozen
blood test --frozen
BLOOD_JOBS=2 blood build --release --frozen paired_export.main -o "$case_dir/paired-export"
cd upstream
"$upstream_blood" check --frozen
"$upstream_blood" lint --frozen
"$upstream_blood" test --frozen
BLOOD_JOBS=2 "$upstream_blood" build --release --frozen blood_export.main -o "$case_dir/build-web"
cd "$case_dir"
```

Choose one scaffold command per fresh directory. Use the
[released CLI](https://github.com/VampiricHQ/cli/tree/fb03b072b95d4732bbdfafbe82cec823f18efece)
for the release baseline. To exercise this checkout, set `VAMP_CLI`
to the absolute path of the matching CLI built with its local Web
workspace and use the second command instead.

```sh
vamp new field_notes --static --hemocortex --no-wasm --no-seo
# Or, for the working checkout
"$VAMP_CLI" new field_notes --static --hemocortex --no-wasm --no-seo --local "$root/framework/web"
```

Run from the prepared directory. Pick four allowed CPUs if IDs 0–3 are
unavailable. The CSV has one row per pair per step with nanosecond
timings. The summary command also reads the checked-in CSVs.

```sh
cd field_notes
BLOOD_JOBS=2 blood build --release --frozen field_notes.site.feed.main -o "$case_dir/publish"
cd "$case_dir"
taskset -c 0-3 ./paired-export "$case_dir" 48 > observed.csv
./paired-export --summary "$root/bench/blood_web/development-0.0.19.csv"
./paired-export --summary "$root/bench/blood_web/development-0.0.19-initial.csv"
./paired-export --summary "$root/bench/blood_web/optimized.csv"
./paired-export --summary observed.csv
./paired-export --summary "$root/bench/blood_web/confirmation.csv"
./paired-export --summary "$root/bench/blood_web/checkout.csv"
./paired-export --summary "$root/bench/blood_web/release.csv"
```

## Environment

Shared AMD Ryzen AI 9 HX 370 with Linux 7.3.8 x86-64, memory-backed
`/tmp`, CPU affinity 0–3, normal frequency scaling and other development
work in progress. All measured programs were native release builds.
The two Blood versions also bring different standard libraries. Treat
these as application measurements on one machine.

The confirmation run used [Web 630ccf3](https://github.com/VampiricHQ/web/commit/630ccf324b35be7085d0e6c90dfcfe94bbfb032c)
and [CLI 5ebe9fa](https://github.com/VampiricHQ/cli/commit/5ebe9fa0a43c1c8a4408496569c2f552fd2704a4).
Both generated publication source files matched the working checkout.

The earlier working tree reported 0.0.18 with changes over Web
`d0750ac014166b5cd6a5129a4dcc908009b4de0f` and CLI
`fb03b072b95d4732bbdfafbe82cec823f18efece`. The CLI build predates the
mixed release hooks and template refresh. Neither participates in the
timed feed command. The [earlier 0.0.8 run](before-sync.csv) is retained
separately. Its bases were Web `97c4bcbab65f47b64fc49d7e38f083c2c1d92396`
and CLI `8c3026f1ba55c93056e9f38869038072dc8136f4`. Those base commits
alone do not identify the measured working files. The release run used CLI 0.0.17
and its bundled Web 0.0.17. These SHA-256 fingerprints identify the
artifacts used here. Compiler paths and versions can affect executable
hashes.

| Artifact | SHA-256 |
| --- | --- |
| Optimized CLI 0.0.18 | `93b8417c0e1b57739f77be992cc032cea9de54d7119877256919a16fc88acaad` |
| Optimized exporter | `bfb7a5db377cabd77928fd0ac45cce9e6579e1a9ab799983d659fcdd11a64a59` |
| Optimized `app/pages/publication.blood` | `dfc47b7d5125b9c131ceeb1b96b49de5d8d177882f46236cc38d8c237649dbc7` |
| Optimized `app/data/publication_feed.blood` | `013564340ab35064d9ec38c70e18cf940c5a3bcad0a428dc9bcd5b6b909450d8` |
| Local CLI 0.0.18 | `6d2745e50806763eabb7d2e91e7d27695c43b2cf32185e6c4613a8f9033b369b` |
| Local exporter 0.0.18 | `64721b5a62898fda04de8d9acca2ff94254c9b4c2ff826bdf5cb4e4b590e5f5a` |
| Earlier local CLI 0.0.8 | `40bb3ff775d2ab372211597a79cd8ef132c3e011161f8eb356d9a72acbfa9a3a` |
| Generated local `app/pages/publication.blood` | `040e601577509fe3cf2ca8f54be817233f60389c9ce43f8d845c816e71d30d23` |
| Generated local `app/data/publication_feed.blood` | `42ecd07eb84316bcb019e465e88e1bd1adfffb0bc120ea67420e78d2f6fd502e` |
| Earlier local exporter 0.0.8 | `c861ea52e98f0c9d918e407436b5c0e0d290a5fd8f93948b70908a00b24728d4` |
| Released CLI | `a2479e44fc1c7ee8ec769479c5d2217b08809a8d963ebdf6a4b09d29b5b91920` |
| Released exporter | `e581e4702deaf7c24aadb8a8cdb5766d3e7e08a8d262fb821472d9498f184683` |
| Confirmation CLI | `e689ed11f632390386a36e1064fc9d9f34c57c6170973e0bc9871a0382bb7d2e` |
| Confirmation exporter | `999861f24e54e0d96795ca20716684758d45087c1f161b4803d39faee975aa1d` |
| Confirmation driver | `57d2ea664ac48592daa5683354968232e5fad468690e9f744fe357ebb41b6370` |
| Blood Web exporter | `1b4da06f8ebe2d0ff76fbcfeb06d7387cfe04de339a7b7fcb6430a4cb51175e4` |
