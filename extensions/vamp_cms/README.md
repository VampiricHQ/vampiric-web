# Import a collection from a CMS

[Install `vamp_cms` v0.0.1](https://vampiric.dev/ecosystem/cms/) with `vamp add cms` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This Blood 0.0.24 package reads a bounded JSON change feed or a complete snapshot from a generated Hemocortex publication. It needs filesystem access. It ships no network client, credentials, setup steps or hosted service.

## Read a public edition

Choose a private, existing directory outside the public tree. Use a separate source name for each provider, site and locale. Give each channel one writer. A reader can open the last complete edition while another process fetches pages.

```blood
let feed = vamp_cms.Channel { directory: "storage/sources", source: "north-en" }
let edition = feed.refresh()?
let stories = edition.published()?
```

Provide the app's implementation of `vamp_cms.Source.fetch(source, preview, after)`. Pass credentials to the transport separately. The cursor is a public sequence identifier. Never use a bearer token or a URL as the cursor. For a file import use `feed.sync(pages)?` with the ordered JSON page strings. For an offline rebuild use `feed.offline()?.published()?`.

A first response can contain a story whose author appears later in the same snapshot.

```json
{"after":"","next":"p2","more":true,"rows":[{"id":"post-1","kind":"story","revision":1,"title":"Snow","slug":"snow","author":"ada","media":["lake"]}]}
```

```json
{"after":"p2","next":"v1","more":false,"rows":[{"id":"ada","kind":"author","revision":1,"title":"Ada"}]}
```

Each delta starts at the last committed cursor. Keep stable IDs and increase the revision whenever a row changes. An identical repeated row is harmless. Withdraw with an explicit tombstone such as `{"id":"post-1","kind":"deleted","revision":2}`. Tombstones prevent an old update from resurrecting a page. The next complete refresh can discard them. An expired cursor causes one retry from the beginning. A failed retry keeps the prior edition. Serialize records, references and cursor together with a single atomic file replacement.

Use `preview: true` only for a separate, authorized draft input. Preview editions cannot supply a public projection. Scope both public and private upstream requests in the source adapter. Only trusted adapters can declare content public. A downloaded edition cannot enforce immediate revocation.

## Import Studio content

Use the generated reader inside one read-only transaction. The [example](../../framework/test/fixtures/cms/reader.blood.in) selects published posts, content, covers and ordered gallery references. Map those rows to `vamp_cms.PublishedPost`. Pass the complete list and an increasing snapshot revision to `feed.studio(revision, posts)?`. An empty list represents a complete withdrawal. Failed or interrupted reads must never call this function.

The Web [collection test](../../framework/test/cms_source_tests.blood) compares those rows with a paginated import and registers only the resulting stories as public pages. Feed limits are 64 pages, 128 records and 512 KiB per page, 4,096 stored rows and 8 MiB per batch or saved edition. Each story accepts at most 32 asset IDs. The importer records references only. The application owns file transfer, retention and publication.

## Verify locally

Run from this package with the pinned compiler.

```sh
export BLOOD_TOOLCHAIN=0.0.24 BLOOD_TOOLCHAIN_AUTO=0
blood check --frozen
blood lint --frozen
blood test --frozen
blood test --frozen --engine native
```

From the Web checkout's `framework/` directory, select a Vamp CLI 0.0.19 executable with `VAMP_CLI` and run the embedded provider trial. It creates a disposable app and database. The first run may need access to the pinned Blood dependencies.

```sh
VAMP_TEST_HEMOCORTEX_EMBEDDED=1 blood test --engine native --frozen test/cms_source_tests.blood
```
