# Local content for Vampiric Web

[Install `vamp_content` v0.0.1](https://vampiric.dev/ecosystem/content/) with `vamp add content` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This package reads public Markdown pages and a JSON author
collection. It uses Blood 0.0.24 and the locked Markdown 0.0.1 and Image
0.0.7 releases.
There are no setup actions.

From this directory, run the package checks.

```sh
export BLOOD_TOOLCHAIN=0.0.24 BLOOD_TOOLCHAIN_AUTO=0
blood check --frozen
blood lint --frozen
blood test --frozen --engine native
```

For a local app, copy `content.blood`, `markup.blood` and `package.blood`
into `vendor/vamp_content/`, add that directory to the workspace members
and add `Dep { name: "vamp_content", caps: [.Fs, .Process] }` to the app's
dependencies. Run `blood pkg lock` and review the lock changes. Image declares
filesystem and process capabilities for its worker. Rendering uses existing
manifest entries and starts no worker.

## Create a guide

Use a flat front matter block with exactly these six fields. Values are
literal strings with surrounding whitespace removed. Use a distinct stable
ID for each translation. Choose lowercase ASCII letters, digits, hyphens
and underscores for IDs, slugs and locales, starting with a letter or digit.

```markdown
---
id: plant-7
slug: fern
locale: en
revision: 1
title: Forest fern
author: alex
---
## Habitat

Follow the [leaf guide](#fronds).

::callout {"title":"Observe","text":"Keep to marked paths."}

## Leaf shapes {#fronds}

::gallery {"caption":"Forest","photos":[{"source":"fern.jpg","alt":"Unfurling frond"}]}
```

Save the guide as `content/fern.md`. Give `content/authors.json` this array.

```json
[{"id":"alex","name":"Alex","revision":"1"}]
```

Run the following in a build step with filesystem access and handle
`std.sys.IoError`, `std.Malformed` and `vamp_content.Issues` before publishing.

```blood
let fern = vamp_content.Source.read("content/fern.md")?
let authors = vamp_content.Source.read("content/authors.json")?
let assets: Vec<vamp_content.Asset> = [
    .{ logical: "vamp-image/fern.jpg/320-160.webp", file: "vamp-fern.webp" },
]
let site = vamp_content.compile([fern], authors, assets, vamp_content.component)?
let nav = site.navigation("en")
let page = site.pages[0]
let article = html"<article><h1>${page.title}</h1>${page.body}</article>"
```

In a real build, pass logical and file names from the active public asset
manifest. Omit the gallery and pass an empty asset list for a text-only
guide. Pass a different Blood function taking `vamp_content.Component` and
returning `html.Html` to customize the callout and gallery views. Documents
cannot select a function or embed application code.

## Link and rebuild

The guide's path is `/en/fern/` regardless of the input filename. Use
`##` and `###` at the start of a line for plain-text navigable headings.
By default an ID uses the lowercase ASCII words in the heading, separated
by hyphens. Add ` {#an-id}` for a stable or localized heading. Each
section between headings and directives is rendered separately by
`vamp_markdown`. Keep reference definitions in the same section as
their links. Raw tags remain escaped. Fenced code examples stay literal.

Local fragments and root-relative links with fragments must identify a
heading in this complete collection. A missing image, broken anchor,
duplicate slug within a locale or invalid record prevents publication.
Inspect `Issues.messages` for up to 128 diagnostics. Anchor errors identify
the first line of the Markdown section. Keep source locations private.

Pass only authorized, complete snapshots. Limits are 4,096 pages, 128 KiB
per input, 256 active asset entries, 16 photos per gallery and 1 MiB of
rendered body per page. Keep original files outside the publication tree.
Use `Page.id` and `Page.revision` in the typed page collection, then declare
dependencies on the author and the active variants for each source in
`Page.media`. The [framework test](../../framework/test/content_source_tests.blood)
compares navigation, HTML and the Web dependency plan across a move,
rename, repair and clean input order. Its serialized HTML is used for
comparison only. In app code, render the typed `Page.body` directly.

Run the integration test from `framework/` with the pinned compiler.
Put the 0.0.24 binary directory first on `PATH` for the disposable project's
child process. With the standard toolchain directory, run

```sh
export PATH="$HOME/.blood/toolchains/v0.0.24:$PATH"
blood --version
blood test --frozen --engine native test/content_source_tests.blood
```
