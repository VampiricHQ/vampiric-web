# Public feeds and localized discovery

[Install `vamp_feeds` v0.0.1](https://vampiric.dev/ecosystem/feeds/) with `vamp add feeds` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This Blood 0.0.30 package renders [RSS 2.0](https://www.rssboard.org/rss-specification), [Atom](https://www.rfc-editor.org/rfc/rfc4287) and [JSON Feed 1.1](https://www.jsonfeed.org/version/1.1/) from the same dated collection. It uses [vamp_seo 0.0.1](https://github.com/VampiricHQ/vamp_seo/tree/v0.0.1) for canonical URLs and the sitemap. It has no runtime capability grants or setup actions.

## Build one edition

From this directory, set the toolchain and run the package tests. The first run needs the pinned dependencies in the package cache or network access to fetch them.

```sh
export BLOOD_TOOLCHAIN=0.0.30 BLOOD_TOOLCHAIN_AUTO=0
blood check --frozen
blood lint --frozen
blood test --frozen
blood test --frozen --engine native
```

A Blood application can consume the package with a local dependency on `vamp_feeds`. This example needs no Web runtime.

```blood
test "publish a note under a subpath" {
    let edition = vamp_feeds.publish(
        .{ origin: "https://notes.example", mount: "/garden/", title: "Garden notes",
           author: "M. Gray", updated: "2026-01-03T12:00:00Z" },
        [.{ path: "/en/rain/", indexed: true }],
        [.{ key: "weather-en", path: "/en/rain/", language: "en", group: "weather",
            title: "Rain", summary: "Snow & rain", published: true,
            created: "2026-01-02T09:00:00Z", updated: "2026-01-02T10:00:00Z" }])?
    assert edition.heads[0].canonical == "https://notes.example/garden/en/rain/"
    assert edition.json.contains("https://notes.example/garden/id/weather-en")
}
```

## Connect a Web publication

1. Select a complete, authorized public collection with one clock reading. Use the configured HTTPS origin and directory mount from the [publication plan](../../framework/web/publishing.blood). For each public route supply the canonical **unmounted** directory path or explicit `.html` path and its `indexed` flag. The sitemap includes ordinary indexed pages alongside articles.
2. Give each translation its own permanent public key and the same optional group as its siblings. The key allows ASCII letters, digits, hyphens and underscores and is limited to 128 bytes. Keep the origin and mount stable for a given feed. The item ID uses the mount and key, so a slug change preserves it. A missing translation produces no speculative link. Two published records with the same group and language fail.
3. Use plain text titles and summaries up to 4,096 bytes. Give the edition and records RFC 3339 timestamps. The edition time belongs to the snapshot, so retries use the same value. The earliest allowed modification is publication. The latest is the edition time. Private rows must stay out of the plan and source. Draft, future, absent, unlisted and 404 entries are omitted from discovery.
4. Write `edition.rss`, `edition.atom`, `edition.json` and `edition.sitemap` as `rss.xml`, `atom.xml`, `feed.json` and `sitemap.xml` under the staged root. Use a single sitemap owner. For each article, insert its `Head.markup` once in the HTML head. It supplies the canonical link, reciprocal English and French alternates when both exist, and a JSON-LD Article. Avoid a second canonical link from the app's SEO adapter.
5. For a subsequent publication use `current.changes(previous)`. Apply its file writes to a staged copy, re-render changed heads in `invalidate`, and remove old metadata at `retired` paths. The current route plan decides which pages to delete. Check output ownership, then promote the complete edition together. A withdrawal cannot retract files or feed entries a reader has already downloaded.

The feed window is 1 to 100 records, newest publication first, then ascending permanent ID. The sitemap and head lists include all visible records beyond the window. Inputs are capped at 50,000 pages and 50,000 articles. The [Web integration test](../../framework/test/feed_tests.blood) sends three complete snapshots into an isolated package copy, then compares the parsed URLs with Web's public routes through a rename, translation and withdrawal.
