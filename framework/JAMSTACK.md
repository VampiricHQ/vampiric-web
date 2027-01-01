# Publishing from Studio

The [application guide](APPLICATIONS.md) shows how to start a server, a static site or a JSON API. All three use the same project layout. Choose when each piece of content becomes public.

| Reader need | Execution point | How changes reach the reader |
| --- | --- | --- |
| Public landing page, guide, release note | Blood renders HTML during the build | Publish the next complete static directory |
| Public page with a changing counter | CDN serves the page, browser reads a JSON endpoint | Refresh the counter independently |
| Account dashboard or draft preview | Web server authenticates the reader and renders HTML | Recheck access and read current records on each request |
| Browser and mobile apps sharing data | A versioned API returns an explicit JSON representation | Clients refresh the same resource after a successful write |

## Try a database-backed site

Use [Vamp CLI 0.0.18](https://github.com/VampiricHQ/cli/releases/tag/v0.0.18), Blood 0.0.24 and access to the pinned Hemocortex dependencies. After [installing the CLI](https://github.com/VampiricHQ/cli#install-for-your-user), run `vamp new field_notes` and press Enter four times for a static blog with Studio, Blood WebAssembly and daisyUI. In scripts, `vamp new field_notes --yes` does the same thing.

In the 0.0.19 Web and CLI source builds, `--yes` uses [automatic enhancement](web/ISLANDS.md). The archive gets a details button. Home and article pages stay script-free. Choose `--static --hemocortex --islands` to add a reading goal, or `--static --hemocortex --wasm` to use the 0.0.18 client.

The following example uses the same blog with plain HTML and CSS. To add a **Larger text** button, replace `--no-wasm` with `--preact`. For Tailwind alone, append `--style tailwind`. See [browser code in static pages](web/STATIC.md#browser-code-in-static-pages) for the Wasm tools and client API.

```sh
vamp new field_notes --static --hemocortex --no-wasm
cd field_notes
vamp build --release
vamp db studio
```

The generator prepares a private `storage/databases/development.hcx`. A fresh clone can recreate the example with `vamp db prepare` and `vamp db seed`. The first build includes `/posts/first-frost/`. The second post, **Field notes**, is a draft.

### Publish an illustrated post

1. In **Assets**, upload three PNG, JPEG or WebP images up to 512 KiB each. Use files you can publish. The exporter preserves the original bytes, including embedded metadata.
2. In **posts**, select **Field notes**. Choose the first image in `cover_id` and describe it in `cover_alt`. Leave `published` unchecked. Review and save.
3. Add two rows in **post_images**. Select the draft’s ID (2 in the sample data) in `post_id` for both rows. Choose one of the other images in each `asset_id`, fill in `alt` and set `position` to 20 and 10 respectively. Review and save.
4. In a second terminal in the project, rebuild with the database address from **Connect**. Substitute your own port.

```sh
vamp build --release --database hc://127.0.0.1:4949
```

With the draft still private, the build omits `dist/posts/field-draft/` and its three otherwise unused images. Set `published` to true, save and repeat the build. Serve `dist/` over HTTP. At `/posts/field-draft/` the cover precedes the body, then the image at position 10 appears before 20. Ties use ascending link ID. Reusing the cover in a gallery keeps one copy on the page.

Clear `published`, save and rebuild to withdraw the post. The next `dist/` drops its page and any images no longer used by public posts. Shared images stay available. Deploy the complete new directory to update the live site.

### Use the same data from other tools

For a local agent, configure an MCP client with `vamp` and arguments `db studio --mcp --database hc://127.0.0.1:4949`. Use the running server’s port to share the editor session. Grant a trusted local client only the data access you intend. The client can modify records.

After stopping Studio, use `vamp build --release` to read the closed default file, or specify `--database storage/databases/development.hcx`. Only one owner can open an embedded file. A database file and its companion directory stay on the authoring machine. Preserve both in backups.

## Trace the publication

1. The CLI selects `config/static.blood` and runs the compiled exporter in a staging directory. It passes an explicit source in `VAMP_DATABASE`.
2. `app/data/publication.blood` reads published rows and their image links under a read-only snapshot. It batches article text and loads one image at a time. The application defines publication policy. Adding another table to Studio does not expose it.
3. `app/pages/publication.blood` uses the [static planner](web/STATIC.md) for the index, archive and article pages. User text is escaped. An image shared by several articles produces one digest-named file under `dist/media/`.
4. Review `dist/` and deploy its contents together, including the generated CSS and any public scripts. For an existing Cloudflare Worker, use its configured name and preview the deployment with `cf deploy dist --dry-run`. Keep the old release available until the new URLs and assets pass HTTP checks.

The model resembles Gatsby’s build-time data layer. A native Blood program performs the query and rendering. The [252-page build comparison](web/STATIC_BENCHMARK.md#whole-builds) measures first builds, unchanged builds and a one-post edit. The separate route-planning test isolates validation costs. For your own site, record page count, data size and compiler cache state.

## Add live data without publishing private content

A public HTML document can contain a placeholder for a live value and a stable URL for a versioned API. Fetch that value when the page loads. Keep a useful fallback for a missing connection. A per-user value belongs behind an authenticated request. Static HTML, client-side filters and bundled JSON cannot keep a draft secret.

Use the [server and API examples](APPLICATIONS.md) to generate a resource and its JSON actions. Authorize each operation in the service, share the same reader rule across list, detail and HTML routes, and test denial with a second identity. Return only the fields the client needs. Keep write credentials out of the site. The local Studio API is for trusted development. A public service needs its own access controls.

For a public CDN, cache digest-named media for long periods, revalidate HTML and avoid shared caching for personalized responses. Treat each deployment as a snapshot. Purge removed public files as appropriate, bearing in mind that previously downloaded material can persist. For higher request volume, run several stateless request workers against one database owner. Measure queueing, database contention and slow responses before raising concurrency.

## Keep a project current

For sites created before 0.0.8, back up the project, database and companion directory first. Check `tmp/` for an existing development database. Create a fresh site and port your changes using the [new app layout](../README.md#vampiric-web). The CLI leaves old paths and generator receipts in place.

Run `vamp web update --dry-run`, then `vamp web update` to upgrade the project's tracked framework libraries. Reconcile local edits and rerun application tests before rebuilding. Use `--offline` to select the installed distribution. For the global launcher, upgrade from 0.0.2 by running `./bin/vamp install` in the verified 0.0.8 bundle. The older updater cannot read the Studio manifest. Subsequent CLI updates use `vamp update --cli-only`.
