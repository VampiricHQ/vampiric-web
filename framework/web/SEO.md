# Set page metadata and check the result

For a localized publication, the [local feed package](../../extensions/vamp_feeds/README.md) uses the same public page plan for alternate links, structured articles, feeds and a sitemap.

Use a Vamp CLI build that lists `vamp seo audit` in `vamp commands` and
`--no-seo` in `vamp help new`. Use the matching Web source for the optional
head slot in `vamp_web.page_layout`.

New HTML applications include [vamp_seo](https://github.com/VampiricHQ/vamp_seo/tree/v0.0.1)
and an editable adapter in `app/pages/vamp_seo.blood`. JSON-only projects
skip it. To start with your own provider, run `vamp new garden --full-stack --no-seo`.
To add the adapter to an existing HTML app, run `vamp add seo`. It preserves
customized starters and leaves existing pages for you to wire up.

## Use the public record

Set the origin returned by `extension_seo_site` to your site's HTTPS origin
without a path or trailing slash. While it's empty, the adapter emits titles,
descriptions and text cards and omits absolute URLs. Keep the origin in app
configuration. A request Host header is not a reliable source.

An action can compute the head once it has loaded a record through the
reader's visibility rule. A page can do the same with the record passed
to it. For example, in a Post scaffold with title and body fields, a detail
action could call this response helper with the row it already selected.

```blood
priv fn post_response(post: Post, body: html.Html) -> http.Response needs { vamp_web.AssetUrls } {
    let head = seo_head("/posts/${post.id}", "${post.title} · Field Notes", post.body, true)
    let page = vamp_web.page_layout(post.title, "Field Notes", body,
        vamp_web.stylesheet_url(), .En, .None, .Some(head)) ?? return http.Response.status(500)
    http.Response.html(200, move page)
}
```

Pass plain text. The adapter shortens and normalizes excerpts and Blood
escapes text and attributes. The fourth argument selects an article. Supply
an optional public image path and its alt text next. The last argument
requests `noindex`. Keep private rows out of the response entirely.

```blood
let card = seo_head("/trails/lake/", "Lake trail", "A five-mile loop.", true,
    "/media/lake.webp", "Pines reflected in the lake")
let preview = seo_head("/preview", "Preview", "Review the layout.", false, "", "", true)
```

For a custom HTML template, insert the fragment once inside `<head>` in
place of the title and description. The standard layout keeps its charset,
viewport and stylesheet. With no fragment it still renders `title · site`.
Static pages in code call the adapter in `app/pages/pages.blood`. The
Hemocortex and JSON feed publisher uses `app/pages/metadata.blood` for its
home page, index and published stories. It reuses the selected body and cover.

To change defaults or delegate to your own plugin, keep the signature of
`seo_head` and return a typed `html.Html` fragment. No framework registration
or shared request state is needed. The separate `extension_sitemap` and
`extension_robots` helpers return file contents. Publish them explicitly and
include only public, indexable URLs in the sitemap.

## Audit a local project

```sh
vamp seo audit
vamp seo audit /posts/42 /trails/lake --json
vamp seo audit --feed content/posts.json
```

The audit works with custom renderers and with `--no-seo`. It runs local
application code. Use it with a trusted checkout and development data.

- Static sites render a fresh export in staging. The audit inspects every
  HTML file there and leaves `dist/` untouched. Use the same `--database` or
  `--feed` selection as a static build.
- Server apps run public HTML GET requests through the application router.
  The probe uses a temporary copy of local development storage or a migrated
  in-memory database if the file is absent. It follows local page links to
  discover concrete record URLs. Pass paths for unlinked examples. A route
  with no concrete example is reported as unchecked. A successful sample
  doesn't establish that every possible record or query string was tested.
- Non-GET requests, editor endpoints, JSON, assets and health checks are
  outside the audit. No live server or external crawler is needed.

The generated router works as it is. For an app that provides its own
`http.App` layer, define `seo_audit_response` in `config/seo_audit.blood`
as in [Journal](../journal/config/seo_audit.blood). The audit uses this
function to render one local GET at a time with the same isolated database.
Keep the app's `dispatch_metadata` and `migrations` functions available.
The router and metadata should agree on public paths.

Findings identify paths and suggest fixes for missing or repeated titles, descriptions,
canonical links, language, viewport, main content, headings, images and
accessible names. Pages marked `noindex` skip description and canonical
advice. Exit status 1 indicates findings, unchecked routes or a failed run.
Use `data.audit.pages` in JSON for per-page findings and `errors` for execution
failures. Check contrast, keyboard interactions, focus and browser-script
changes separately. An HTML audit alone cannot establish accessibility.
