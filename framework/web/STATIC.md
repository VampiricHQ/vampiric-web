# Generate a static site with Vampiric Web

The Web library turns named public routes into a list of pages. A Blood
exporter renders those pages and any assets. Vamp CLI runs the exporter in
a private staging directory, verifies the output and publishes `dist/`.
The deployed site only needs a static file host.

## Start a blog with Hemocortex Studio

With [Vamp CLI 0.0.18](https://github.com/VampiricHQ/cli/releases/tag/v0.0.18),
Blood 0.0.24 and access to the pinned Hemocortex Git packages, run

```sh
vamp new myblog --static --hemocortex --no-wasm
cd myblog
vamp build --release
vamp db studio
```

The generator creates `storage/databases/development.hcx`, runs three migrations and
seeds a published story and a draft. On a fresh clone, run `vamp db prepare`
and `vamp db seed` before building. The database stays local.

Run `vamp preview` to inspect the export on loopback. For an unmodified
static blog starter, Vamp can render directly with its bundled Blood templates.
Changing a view switches to the local compiler. To force a native build
for comparison, run `VAMP_STATIC_CACHE=0 vamp build --release`. See the
[benchmark guide](STATIC_BENCHMARK.md#measuring-the-first-build-in-another-checkout)
for running with a cold compiler as well.

The static blog starter also supports [a local JSON feed](https://github.com/VampiricHQ/cli/blob/v0.0.18/STATIC.md#build-from-a-local-json-feed).
Run `vamp build --release --feed stories.json` from the project root.
The native feed entry compiles the views without the database engine.

In Hemocortex Studio, edit the **posts** table. Select **published** to make
a post public. Under **Assets**, upload an image and choose it in
**cover_id**. Provide a description in **cover_alt**.

For an ordered gallery, add one **post_images** row per additional image.
Select the post in **post_id** and an uploaded asset in **asset_id**.
Fill in **alt** and **position**. The gallery follows the article body,
sorted by position and then link ID. A repeated image uses its first
description in display order, with the cover taking precedence.

In another terminal run
`vamp build --release --database hc://127.0.0.1:4949` using the actual
database port printed by Studio. Alternatively stop Studio first and run
`vamp build --release`. Only one process can own the embedded file.

The directory exporter in `config/static.blood` reads one consistent
snapshot. Edit the query in `app/data/publication.blood` and the HTML
and CSS in `app/pages/publication.blood`. Inspect `dist/index.html`,
`dist/posts/index.html`, `dist/posts/first-frost/index.html` and
`dist/assets/vamp.css`. The exporter combines `public/assets/vamp.css`
with the publication styles and writes the images referenced by published
posts to `dist/media/`.
Run `vamp test test/publication_tests.blood` to check what is public.
Serve the files at a static host's root. The generated server and its
request-time routes are independent of the directory exporter.

## Browser code in static pages

With the 0.0.19 Web and CLI source builds, `vamp new journal --yes`
selects [automatic enhancement](ISLANDS.md). Only the archive loads the
tap script. Use `--static --hemocortex --islands` to add a reading goal,
or `--static --islands` for the fixed-page examples.

For the standalone client selected by the 0.0.18 wizard, run
`vamp new journal --static --hemocortex --wasm --style daisyui`.
For a site with fixed pages and the same client, use
`vamp new guide --static --wasm`.

Both builds need a wasm32-capable Clang, `wasm-ld` (or `BLOOD_WASM_LD`)
and `wasm-validate`. Run `vamp doctor --browser`, `blood test clients/browser`
and `vamp build --release` in the generated app. Serve `dist/` over HTTP.

The build pairs `clients/browser/start.js` with a fingerprinted module
compiled from `clients/browser/main.blood`. The page loads
`/assets/vamp-browser.js`. When the module starts, the loader sets
`data-vamp-wasm="ready"` on `<html>` and emits `vamp:ready` on `window`.
The event's `detail` contains the same client as `window.VampBrowser`.
Once the page is ready, try `window.VampBrowser.titleStatus("First frost")`
in the browser console. The rule returns 0 for a title, 1 for blank text and 4 above
1,024 UTF-8 bytes. If startup fails, the loader sets
`data-vamp-wasm="unavailable"`. The generated HTML stays readable.

For either static starter, use `--preact` in place of `--wasm` for a
reading-size button in `public/frontend/application.js`. Choose
`--no-wasm` for HTML and CSS alone.
`--style tailwind` selects the precompiled Tailwind-only stylesheet.

## A runnable directory exporter

Use Blood 0.0.24, [Vamp CLI 0.0.18](https://github.com/VampiricHQ/cli/releases/tag/v0.0.18)
and a fresh directory. From the root of this Web checkout, create a site
with the local library.

```sh
web="$PWD/framework/web"
work=$(mktemp -d)
cd "$work"
vamp new field_notes --static --no-wasm --local "$web"
cd field_notes
```

The starter already builds from `app/pages/pages.blood`. For direct control
over files, replace `config/static.blood` in this new example with the
following exporter. Keep the namespace and the directory marker intact.

```blood
namespace field_notes.site

// vamp:static directory
priv fn page(id: u32, pattern: str) -> vamp_web.NamedRoute {
    vamp_web.named_route(id, .{
        method: "GET", pattern: pattern.clone(), name: "page_$id",
        handler: "render", origin: "config/static.blood"
    })
}

pub fn main() -> u8 needs { std.sys.Env } fails { std.sys.IoError } {
    let args = std.os.args()
    if args.len() != 1 { return 2 }
    let routes = [page(1, "/"), page(2, "/notes/first"), page(3, "/404.html")]
    let pages = vamp_web.static_pages(routes) ?? return 1
    provide { std.sys.SystemFs } {
        std.sys.write_text("${args[0]}/site.css", "body{max-width:40rem;margin:4rem auto;font:18px/1.6 system-ui}")?
        for item in pages {
            let title = match item.id {
                1 => "Field notes",
                2 => "The first frost",
                _ => "Page not found",
            }
            let document = html"""
                <!doctype html>
                <html lang="en">
                  <head><meta charset="utf-8"><title>$title</title>
                    <link rel="stylesheet" href="/site.css">
                  </head>
                  <body><nav><a href="/">Home</a> · <a href="/notes/first/">First note</a></nav>
                    <main><h1>$title</h1></main>
                  </body>
                </html>
            """
            let path = "${args[0]}/${item.file}"
            std.sys.Fs.make_dir_all(std.path.parent(path) ?? return 1)?
            std.sys.write_text(path, document.as_str())?
        }
    }
    0
}
```

Run the following commands from the generated app.

```sh
blood check --frozen
blood lint --frozen
vamp build --release
```

The result is `dist/index.html`, `dist/notes/first/index.html`, `dist/404.html`
and `dist/site.css`. Host `dist/` at the site root. The exporter can write
additional CSS, browser scripts, images or a sitemap into that same staging
directory. Put only public files there. Directory exporters own the assets
they reference. The CLI removes staging files after the build and refuses to
replace an edited or untracked `dist/`.

## Route contract

`vamp_web.static_pages(routes)` checks route metadata and conflicts, then builds
each URL with `NamedRoute.path([])`. Fixed GET lists use [indexed validation](STATIC_BENCHMARK.md).
It returns a `Vec<StaticPage>` in declaration order.
Use `id` for dispatch, `url` for links and `file` for the path relative to
the staging directory. IDs can be nonconsecutive. No filesystem, network
or database capability is required to plan pages.

| GET pattern | Public URL | Output file |
| --- | --- | --- |
| `/` | `/` | `index.html` |
| `/docs` or `/docs/` | `/docs/` | `docs/index.html` |
| `/notes/first` | `/notes/first/` | `notes/first/index.html` |
| `/404.html` | `/404.html` | `404.html` |

Select public HTML GET routes with a name, handler and positive unique ID.
For compatibility, `static_pages` accepts a fixed route with unspecified
access or an empty output type. An explicit viewer restriction or non-HTML
output such as JSON fails the plan. The shared export planner in
[delivery.blood](delivery.blood) requires explicit public access.
Expand data into concrete routes before planning. An editor flag, parameter,
unsafe character, hidden segment or duplicate file fails the whole plan.
Route segments start with a lowercase ASCII letter or digit and may also
contain `-` or `_`. The final segment can end in `.html`. Keep each segment
within 255 bytes and the slash-trimmed route within 512 bytes. The framework
reserves `/up`, `/ready` and the `/assets` tree. A `RouteIssue` carries the
zero-based index, reason and both origins when two declarations conflict.
For example, `/docs` and `/docs/index.html` cannot appear in one plan.

The CLI requires a nonempty root `index.html`. A directory exporter receives
one argument, an empty staging directory. On error, return a nonzero exit code
so the last successful build remains available. The CLI also supports a small
JSON exporter that receives a stylesheet URL. Its document paths omit trailing
slashes and extensions. See the [CLI static build contract](https://github.com/VampiricHQ/cli/blob/main/STATIC.md).

## Publish content from Hemocortex

Use `vamp db studio` and `vamp build --database` with the [installed CLI](https://github.com/VampiricHQ/cli#install-for-your-user). In a
Hemocortex-enabled app, edit the source records in Hemocortex Studio. Keep
Studio running and use the printed database address in a second terminal.
For an example port of 4949, run

```sh
vamp build --release --database hc://127.0.0.1:4949
```

For an offline build, stop the file owner and select an existing journal
with `vamp build --release --database storage/databases/development.hcx`. The exporter
reads `std.sys.Env.var("VAMP_DATABASE")`. Explicit files resolve against the
app root. A running owner requires its loopback address. The build command
does not select a source from ambient environment variables.

The example above uses fixed pages. To source articles, have the application
open the selected provider and read a consistent snapshot of published
records. For example, select `slug`, `title` and `body` from `articles` with
`WHERE published = TRUE ORDER BY slug`. Create a fixed GET route for each
published slug and pass the complete list through `static_pages`. Render
the selected fields with typed HTML. Fail the export on a missing required
source, a query error or conflicting slugs. Changes appear on the public
site only after a new build and deployment.

Keep provider dependencies in the app. Supply `.Fs` for the embedded
database or `.Net`, polling and `.Clock` for the loopback client, in addition
to the exporter's file and environment access. The CLI rejects journal files
and their commit metadata in the published tree. It cannot decide which
rows, text or images are private. Exclude drafts, private attachments, access
keys, session links and raw database copies from every public file.

### Export Studio images

In the blog starter, `posts.cover_id` and `post_images.asset_id` both
reference `studio_assets.id`. Deleting a post removes its gallery links
through `post_images.post_id`. The original assets remain available to
other posts. Build from the published post IDs, order links by
`post_id, position, id` and keep a map of verified asset IDs to public
paths. This lets the exporter read one BLOB at a time and reuse a file
across multiple articles.

Select only images referenced by published records. For each distinct row
from `studio_assets`, pass its `id`, `mime` and BLOB bytes to
`vamp_web.static_image(id, mime, bytes)`. The helper checks the size
(1–524,288 bytes), SHA-256 digest and PNG, JPEG, WebP or still AVIF container
signatures. It returns a relative path such as `media/<digest>.png`. Create
the staging directory's `media/` subdirectory and write those bytes once.
Use the same path with a leading slash in the rendered page.

`static_image_path(id, mime)` derives a link from a lowercase hexadecimal
digest and MIME type alone. Use it for references after checking the bytes
with `static_image`. Neither helper decodes the full image. Keep user-uploaded
names out of filesystem paths and fail the build on a missing or invalid
published reference.

## Deploy a directory exporter below the domain root

Vamp CLI 0.0.18 accepts a private version 1 publication plan. See
[the complete directory exporter](../test/fixtures/publication/static.blood.in)
and [the browser test](../test/static_publish_tests.blood). In a directory
exporter the first argument is the public staging directory. Use the same
origin and mount throughout the edition.

```blood
let urls = vamp_web.SiteMount.new("https://paper.example", "/journal/")?
let link = urls.url("/posts/first/")?
let canonical = urls.canonical("/posts/first/")?
let stylesheet = urls.url("/assets/paper.css")?
```

The page goes in `posts/first/index.html`. Its link is
`/journal/posts/first/`. Pass the absolute canonical to the page's SEO
adapter or render one canonical link directly. Resolve local CSS URLs
relative to the stylesheet or through the same mount. One generated
directory can then be uploaded directly under the chosen prefix.

Write `std.json.encode(plan)` to `publication.json` in the **parent**
of the output directory. A [PublicationPlan](publishing.blood) declares
each page's local path, owning view, exact HTML byte count, indexability,
referenced files and optional eager byte budget. Use relative filenames
for assets, including files loaded through CSS. Mark only resources whose
loading actually waits as deferred. An eager use wins when the same bytes
are also deferred. An unlisted page stays public to anyone with the URL.
Keep private records out of the plan and output entirely.

With discovery enabled the CLI writes `sitemap.xml`, `robots.txt` and
`_headers` after checking for collisions. The sitemap excludes unlisted
pages and `404.html`. On a host serving multiple sites, merge the robots
rules into **the origin's** `/robots.txt` and the prefixed headers into
the hosting project's header configuration. A robots file stored only
under `/journal/` does not govern the origin.

Run `vamp build --release`, then `vamp preview --mount /journal/`. Review
`tmp/static-report.json` locally. It separates HTML, CSS, media, host
and Wasm bytes and deduplicates by digest within each page. Counts use
uncompressed file sizes. The CLI checks declared files against the actual
tree, common HTML link and resource attributes and local CSS `url()`
references. Dynamic requests, external resources and arbitrary CSS or
HTML expressions require separate browser coverage. Exporters without a
plan receive an incomplete report and keep their original rendering path.
Do not deploy the report, the digest receipt or other files from `tmp/`.

## Reuse an unchanged page

An exporter that knows every input can declare `// vamp:rebuild v1`
alongside `// vamp:static directory` and use
[`rebuild_publication`](static_rebuild.blood). The
[Orchard example](../probes/publication/config/rebuild.blood) projects a
fresh ordered public list before it decides which pages to render.
It fingerprints each page's record, list, publication boundary, locale,
layout, media and assets. Pass `.None` for unknown dependencies. See
[the byte-for-byte comparison](../test/static_rebuild_tests.blood) for
changes that affect just one story, the archive, a shared image or every
page. The private rebuild report explains reuse and invalidation separately
from the compiled exporter cache. A manually edited `dist/` still stops
publication.
