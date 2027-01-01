# Local publication search and private directories

[Install `vamp_search` v0.0.1](https://vampiric.dev/ecosystem/search/) with `vamp add search` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This is a source package for Blood 0.0.24. The package has no runtime capability grants or setup steps. Its pinned dependencies are Blood HTML, Vampiric Filters and Vampiric Pagination.

From this directory run the standalone examples and tests.

```sh
export BLOOD_TOOLCHAIN=0.0.24 BLOOD_TOOLCHAIN_AUTO=0
blood check --frozen
blood lint --frozen
blood test --frozen
blood test --frozen --engine native
```

## Build a public edition

Use the publication's existing reader policy to set `listed` and its route planner to build the URL. Include only text suitable for a public file. Pass one complete edition at a time. Stage the new index, HTML and assets together and replace the previous edition only on success.

```blood
let pages: Vec<vamp_search.Page> = [
    .{ key: "fern", locale: "en", listed: true,
       document: .{ title: "Fern", heading: "Bracken", url: "/en/guides/fern/", excerpt: "Shaded slopes" } },
]
let index = vamp_search.publication("en", pages, true)?
let fragment = index.finder("/assets/search.wasm")?
let results = vamp_search.read_public(index.encode())?.find("fern slopes")?
assert results[0].document.url == "/en/guides/fern/"
```

The fragment embeds the same public JSON in an escaped HTML attribute. It contains an alphabetical list of links usable without scripting. The optional [Blood adapter](browser/main.blood.in) reveals the input only after startup. It runs each query in the browser, shows up to eight ranked links and announces the number of matches. The page must include the pinned Blood Web DOM host for this enhancement.

[The Web trial](../../framework/test/search_tests.blood) assembles an independent workspace with the two adapter templates and Web's existing `island_dom` helper. It compiles the module, checks the host digest and opens the files over loopback with Chromium and ChromeDriver. From `framework/` with [the pinned host checkout](../../framework/web/ISLANDS.md#build-the-island-examples) set in `VAMP_BLOOD_WEB`, run

```sh
blood test --frozen --engine native test/search_tests.blood
```

## Search a private directory

The [two-organization example](search_tests.blood) passes a trusted member and a model projection function separately from request parameters.

```blood
let pairs = [("q[text_cont]", "fern"), ("page", "1")]
let results = vamp_search.directory(member, records, visible, pairs, 10)?
let body = results.render("/members")?
```

Use the current authenticated context for each call. The model callback returns `.None` for hidden rows and a permitted document otherwise. Filter data at the database too. Only these projections participate in scoring, highlighting, counts or page links. Keep private responses out of shared caches and exports. Recheck permission on the destination route.

## Budgets and matching

- One publication per language (`en` or `fr`). At most 1,024 candidate rows, 256 visible documents and 65,536 encoded bytes per public index. Titles and headings allow 192 bytes each, local URLs 384 and excerpts 512. The HTML, host and Wasm have separate transfer costs.
- A query accepts 96 UTF-8 bytes and six distinct whitespace-separated terms. Empty input yields no matches. Matching uses Blood lowercase substring comparisons. Every term must match. Whole titles score 16, title fragments 8, headings 4 and excerpts 1 per term. Ties sort by URL. The alphabetical list uses lowercase title then URL, without locale-specific collation.
- Server pagination allows 1–100 rows per page. Query keys are allowlisted. Duplicate controls and out-of-range pages fail explicitly. Highlighting marks matched words in escaped text.
- Rebuild the complete bounded index on each changed publication. The tests compare the bytes and ranks with a clean edition after renaming and withdrawing pages. Copies already downloaded remain with the reader.
