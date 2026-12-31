# Building a static blog

## Verified page reuse

The [Orchard exporter](../probes/publication/config/rebuild.blood)
reads a whole edition in one bounded read, computes the public rows at
the supplied instant and stages only assets still referenced by those
rows. The [native proof](../test/static_rebuild_tests.blood) compares
every filename and byte with a new exporter process given no prior
report. It checks these counts independently of compilation.

| Change from preceding snapshot | Pages rendered | Pages reused |
| --- | ---: | ---: |
| First archive and two visible stories | 3 | 0 |
| No change | 0 | 3 |
| Edit the pear story body | 1 | 2 |
| Rename its slug | 2 | 1 |
| Replace the shared illustration | 2 | 1 |
| Edit the layout | 3 | 0 |
| Noon makes the plum story visible | 2 | 2 |
| A second later, with no visibility change | 0 | 4 |
| Withdraw both illustrated stories | 1 | 1 |

The test also changes the theme, locale and renderer, damages content
and corrupts the private report. The [unit tests](static_rebuild_tests.blood)
count calls to the rendering closure and force clean renders for missing
inputs, inconsistent metadata and a different toolchain.

Run these commands in `framework/` with Blood 0.0.24.

```sh
blood test web/static_rebuild_tests.blood
blood test --engine native test/static_rebuild_tests.blood
```

This proof measures work avoided on a small fixture. The
[Blood Web comparison](../../bench/blood_web/README.md) times full exports
and gives neither side credit for skipping pages.

## Whole builds

On 30 December 2026, we built the same 250 published stories, archive and
homepage in both frameworks. Each pair used the same CSS and two shared
PNGs. The verifier compared the main content for every page, checked
images and styles byte for byte and confirmed that the draft stayed private.

| Median elapsed time across six trials | Vampiric Web | Gatsby 5.16.3 |
| --- | ---: | ---: |
| First project build | 5.04 s | 10.09 s |
| Rebuild without changes | 0.62 s | 5.64 s |
| Rebuild after one article edit | 0.64 s | 5.52 s |

We alternated process order and used the same four cores on an AMD Ryzen
AI 9 HX 370 with Linux, memory-backed storage and warm tool caches. Each
trial started without a site build or Gatsby cache. Installation, project
creation, seeding with Studio MCP and editing happened outside the timer.
Vampiric Web read a local Hemocortex database and generated HTML without
a browser module. Gatsby used local JSON and also built React hydration
bundles. The timings apply to those choices.

See the [method and chart](https://vampiric.dev/docs/static/#timings)
and [download the 18 pairs](https://vampiric.dev/benchmarks/results/static-builds.csv).
The Blood driver and Gatsby project live under `benchmarks/static` in
the vampiric.dev checkout.

## Measuring the first build in another checkout

With Vamp CLI 0.0.4, a new directory can reuse native
code from an earlier release build. Record whether a matching exporter
already existed when timing `vamp build --release`. Removing `dist/` or
copying the project to another directory leaves the private cache intact.

For a custom exporter, time these cases separately.

1. **First compilation.** Start from a prepared project with no output
   and an empty Vamp exporter cache. Keep the Blood package and object
   caches in the same state across trials. For a forced compilation, set
   `VAMP_STATIC_CACHE=0` on a fresh checkout. Blood can still reuse its
   own cached work. For a cold compiler, also use a fresh `XDG_CACHE_HOME`
   per run with only the pinned package sources under `blood/v1/pkgs`.
   Record compilation and rendering together. The CLI uses `--release
   --opt 0` for disposable exporters and `--release --opt 1` for reusable
   ones. Server release settings are unchanged.
2. **First publication in a second checkout.** Build once with reuse
   enabled. Start the timer in a fresh copy with identical Blood files,
   relative paths, manifests, lockfile and tools. Use the same private
   cache. Include the full command from process start to exit.
3. **Content edit.** Change the input in one checkout. Compare the
   entire output with a forced build of that revision. Check the other
   checkout still has its original pages. Repeat with a Blood view edit
   to exercise recompilation.

The [252-page fixtures](https://github.com/VampiricHQ/vampiric.dev/tree/a1fe6aad20b024c92e138835aae300a10faf2f93/benchmarks/static)
cover both an embedded database and a JSON feed. A passing run matches
all 255 files, including the stylesheet and both images, and excludes
the draft. Report a bundled starter separately from a custom exporter
that needs a compiler. Keep all three cases separate from the historical
whole-build measurements above.

## Route planning

On 30 December 2026, planning 2,000 article routes took **0.380 ms** at
the median with [indexed validation](static_site.blood). The previous
pairwise implementation took **109.386 ms** with the same route list.

| Articles | Pairwise median | Indexed median | Pairwise range | Indexed range |
| ---: | ---: | ---: | ---: | ---: |
| 1,000 | 28.352 ms | 0.190 ms | 27.463–29.534 ms | 0.184–0.210 ms |
| 2,000 | 109.386 ms | 0.380 ms | 107.238–117.576 ms | 0.373–0.388 ms |

Each interval covers one `static_pages` call, including route validation,
URL and file generation, duplicate checks and allocation of the returned
plan. Route construction, database queries, rendering, disk writes, CLI
startup and compilation are outside the interval. These measurements
describe one machine and cannot predict total site build time.

## What changed

Fixed GET routes conflict when they share an ID, a name or an exact pattern.
Three insertion-ordered maps give the original declaration for each key.
The earliest declaration wins, with ID then name then pattern breaking
ties. A separate pass checks output filenames so that a later route error
still takes priority over an earlier output alias. A fourth map catches
aliases such as `/notes` and `/notes/index.html`.

For fixed public GET routes with bounded strings, expected work and
auxiliary memory grow linearly with the number of articles. A list with
mixed methods or possible parameters still uses the general route
validator to preserve its diagnostics. See the [tests](static_site_tests.blood).

## Reproduce the measurement

Use Blood 0.0.24 with a release build. The host was an AMD Ryzen AI 9 HX
370 running x86-64 Linux 7.3.8. Both executables used the same workspace
based on `aeac42496efa2bf0e000918a55ffff6d72b2276d` and the same probe.
The static planner was added locally after that revision. Its source
SHA-256 was `842d1b420fd179a16be15ad9b71ace897663e80107a8dd0c001ab404a890c884`
before and `b0d06be5b994375d50632cb3828da602a3d989a90eb3c5baa4f45a6eedb28329`
after the change.

From `framework/`, put this temporary Blood probe in
`probes/http_bench/static_pages_bench.blood`.

```blood
namespace http_bench.static_pages

priv fn measure(n: u64) -> u8 needs { std.sys.Stdio } fails { std.sys.IoError } {
    let routes = Vec.with_capacity<vamp_web.NamedRoute>(n)
    for i in 0..n {
        routes.push(vamp_web.named_route((i + 1).to_u32(), .{
            name: "article_$i", pattern: "/blog/post-$i", method: "GET",
            handler: "article", origin: "posts.blood"
        }))
    }
    for run in 0..8u64 {
        let start = std.perf.now_ns()
        let pages = vamp_web.static_pages(routes) ?? return 1
        let ns = std.perf.now_ns() - start
        let last = n - 1
        if pages.len() != n || pages[last].file != "blog/post-$last/index.html" { return 1 }
        if run > 0 { std.sys.Stdio.write_out("$n $ns\n")? }
    }
    0
}

pub fn main() -> u8 needs { std.sys.Stdio } fails { std.sys.IoError } {
    if measure(1_000)? != 0 { return 1 }
    measure(2_000)?
}
```

Build the current planner with this command.

```sh
mkdir -p tmp/bin
blood build --release --frozen http_bench.static_pages.main -o tmp/bin/static_after
```

To reproduce the baseline in a disposable copy, replace the two functions
at the end of `web/static_site.blood`, starting at `validate_static_routes`,
with the previous implementation below. Repeat the build with the output
name `tmp/bin/static_before`.

```blood
pub fn static_pages(routes: [NamedRoute]) -> Vec<StaticPage> fails { RouteIssue } {
    validate_routes(routes)?
    let pages = Vec.with_capacity<StaticPage>(routes.len())
    for i in 0..routes.len() {
        let page = static_page(routes[i], i)?
        for j in 0..pages.len() {
            if pages[j].file == page.file {
                fail RouteIssue { first: routes[j].info.origin.clone(), second: routes[i].info.origin.clone(),
                                  reason: "duplicate static output ${page.file}", index: i }
            }
        }
        pages.push(move page)
    }
    pages
}
```

Run the binaries together on an available logical CPU. Discard the first
process of each kind to warm the CPU. The probe also excludes the first
call per size in each process. Reverse the order for the second pair.

```sh
cd tmp/bin
taskset -c 2 ./static_before >/dev/null
taskset -c 2 ./static_after >/dev/null
taskset -c 2 ./static_before
taskset -c 2 ./static_after
taskset -c 2 ./static_after
taskset -c 2 ./static_before
```

Each line gives the article count and elapsed nanoseconds. Pool the two
seven-sample runs per executable and size. Sort the 14 timings and average
the seventh and eighth for the median. Divide by 1,000,000 for milliseconds.

## Recorded observations

Each row gives the implementation, article count and seven elapsed times
in nanoseconds, in execution order. All measured calls returned the
expected page count and final filename. Unpinned and cold exploratory
runs showed more variability, particularly during the first process.

```text
pairwise 1000 28599637 28736375 28146025 28636106 29533504 28514527 28188204
pairwise 2000 117575697 108322160 108571800 110421489 112009296 107237610 109396501
indexed  1000 204816 191420 190809 190358 191370 192462 186841
indexed  2000 383161 380526 385525 379664 388180 382890 379945
indexed  1000 189426 187533 210426 185649 183785 186100 184608
indexed  2000 375347 380135 374014 374775 379925 373192 376428
pairwise 1000 27827525 27463480 28535827 27905221 27972738 28194115 28509819
pairwise 2000 110499485 109433330 109376213 111098543 108907081 107778788 108851957
```
