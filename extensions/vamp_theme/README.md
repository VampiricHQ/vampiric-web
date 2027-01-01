# Shared layouts for Vampiric Web

[Install `vamp_theme` v0.0.1](https://vampiric.dev/ecosystem/theme/) with `vamp add theme` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

`vamp_theme` is a Blood 0.0.30 package for sites that share HTML and
ordinary CSS. It follows the [layered project workflow in Nuxt](https://nuxt.com/docs/4.x/getting-started/layers)
with explicit parents and replacements. Theme code has no capability grants
or setup actions. The application owns routes, authorization, navigation
destinations and the typed body passed to each page.

## Install in a local project

Copy `package.blood`, `theme.blood` and `layout.blood` under
`vendor/vamp_theme/`. Add that directory to your workspace and
`Dep { name: "vamp_theme", caps: [] }` to the app, then run `blood pkg lock`
and review the changes. The generated Web project already depends on
`vamp_web` and `html`. No renderer, CSS framework, script or icon library
is required at runtime.

## Make an app-owned change

Declare a shared base, a brand and an app layer. A layer that changes an
existing slot must list exactly that slot in `replace`. All markup slots
use typed Blood HTML. Build sites separately by choosing a different leaf
name in the same registry.

```blood
let base = vamp_theme.Layer {
    name: "base", origin: "shared/layout.blood", revision: "2",
    header: .Some(html"<strong>Collection</strong>"),
    footer: .Some(html"<p>Printed in winter</p>"),
    palette: .Some(.{ paper: .{ r: 255, g: 255, b: 255 },
        ink: .{ r: 25, g: 32, b: 38 }, accent: .{ r: 40, g: 66, b: 88 } }) }
let studio = vamp_theme.Layer {
    name: "studio", parent: "base", origin: "brands/studio.blood", revision: "1",
    styles: [.{ logical: "studio.css", css: "header { border-block-end: 2px solid var(--accent); }" }] }
let app = vamp_theme.Layer {
    name: "local", parent: "studio", origin: "app/header.blood", revision: "edited",
    replace: [.Header], header: .Some(html"<strong>Birch Studio</strong>") }
let theme = vamp_theme.resolve([studio, app, base], "local")?
let header = theme.owner(.Header)
let sources = theme.sources()
```

The source list records names, paths, revisions, slots and stylesheets in
application order. The last declaration of a slot wins. A shared upgrade
can supply a new footer without rewriting the app’s header. Missing parents,
cycles, ambiguous layer names, stale replacement declarations and duplicate
asset names fail resolution. Each failure includes its origin. Related
sources are included for collisions and cycles.

## Build and render

Use Web’s fingerprinting API for each resolved stylesheet, write the original
CSS bytes under the returned filename and serve those files under `/assets/`.
Keep the manifest for the current site. Render the selected styles in their
original layer order, independent of manifest sort order.

```blood
let entries = Vec.new<vamp_web.AssetEntry>()
for sheet in theme.stylesheets() {
    let file = vamp_web.fingerprint(sheet.logical, sheet.css)?
    std.sys.write_text("public/assets/${file.file}", sheet.css)?
    entries.push(file)
}
entries.sort_by { a, b => a.logical.cmp(b.logical) }
let previous = vamp_web.AssetManifest {}
let manifest = previous.advance(move entries)?
let page = vamp_theme.Page { title: "Work", navigation: "Explore",
    links: [.{ label: "Visit", path: "/visit/" }],
    body: html"<article>Furniture and lighting.</article>" }
let view = theme.render(page, |logical| manifest.url(logical))?
```

Use a fresh staging directory with `public/assets/` already created. The
app’s build step needs filesystem access to write the files. Pass the
previous verified manifest for incremental builds. Missing, repeated and
external stylesheet URLs are rejected. Supply only trusted, developer-owned
CSS. The theme generates `theme.css` first and applies extra stylesheets from
base through app in declaration order. The generated palette checks both
text and accent against the background using the
[WCAG minimum contrast ratio of 4.5 to 1](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html).
App CSS can change the cascade, so check the rendered page too.

## Run the checks

Run these from the package directory with the locked HTML dependency cached.

```sh
export BLOOD_TOOLCHAIN=0.0.30 BLOOD_TOOLCHAIN_AUTO=0
blood check --frozen
blood lint --frozen
blood test --frozen
blood test --frozen --engine native
```

With Chromium and a matching ChromeDriver on PATH, run the
[Web trial](../../framework/test/theme_tests.blood) from `framework/`.

```sh
VAMP_TEST_BROWSER=1 blood test --frozen --engine native test/theme_tests.blood
```

Its [editable consumer](../../framework/test/fixtures/theme/consumer_tests.blood.in)
builds two brands, upgrades the shared base, removes one brand and checks
the other’s output byte for byte. The script-free reader checks tab order,
focus rings, labels, computed colours and actual asset requests at 390 and
1280 pixels. The environment flag makes missing browser tools a failure.
