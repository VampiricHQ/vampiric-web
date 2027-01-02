# Field notes · Carnet de terrain

This local recipe builds a bilingual garden handbook and release blog from
a fresh Vampiric Web static project. Serve the contents of one directory
at `/manual/` on a static host that supports directory indexes. The pages,
feeds and alphabetical index work without scripts. The optional search box
runs in the reader’s browser against the headings already in the HTML.

## Prepare a project

Use Blood 0.0.30, a development Vamp CLI build pinned to Blood 0.0.30 (built from
[VampiricHQ/cli](https://github.com/VampiricHQ/cli#build-from-source) `main`) and the
[Blood Web host pinned by Web](../../framework/web/ISLANDS.md#build-the-island-examples).
Published Vamp CLI 0.0.19 targets Blood 0.0.24 and cannot scaffold this Blood 0.0.30 checkout.
Set `VAMP_CLI` to the executable and `VAMP_BLOOD_WEB` to the absolute path
of the Blood Web directory containing `LICENSE` and `js/blood-dom.min.js`.
The setup tool verifies the host digest and copies the license. The first
build needs the packages in the lock in the local compiler cache, or
network access to fetch them.

Run these commands from this checkout’s root. Keep the generated directory
outside the checkout and use a fresh project named `handbook`. The setup
tool replaces its generated package, workspace, lock and static entry point.

```sh
export BLOOD_TOOLCHAIN=0.0.30 BLOOD_TOOLCHAIN_AUTO=0
WEB="$PWD"
WORK="$(mktemp -d)"
cd "$WORK"
"$VAMP_CLI" new handbook --static --no-wasm --no-seo --local "$WEB/framework/web" --json
cd "$WEB/examples/handbook"
blood run tools/prepare.blood -- "$WORK/handbook" "$WEB/extensions" "$WEB/framework" "$VAMP_BLOOD_WEB"
cd "$WORK/handbook"
blood build search_island.bw_open_entry --frozen --target wasm32-unknown-unknown --emit cdylib --opt z --lto full -o "$PWD/assets/search.wasm"
blood build handbook.site.main --frozen --dev --opt 0 -o "$PWD/exporter"
./exporter first
```

Publish **only** `first/site/` at `/manual/`. Keep the other files private.
No application, compiler, database, remote assets or search API is needed
on the host. Serve the Wasm file with the `application/wasm` media type.
The example uses `https://garden.example` for canonical URLs. Set `ORIGIN`
and the edition timestamp in `config/static.blood` before publishing your
own site. Rebuild the exporter after changing Blood files.

## Edit the handbook

Edit `content/*.md` and `content/authors.json` in the generated project.
The [content package](../../extensions/vamp_content/README.md) describes
the front matter and headings. Each public page has at least one heading.
Use IDs ending in `-en` and `-fr` with the same stem for translations. The
`release-` prefix selects the release section. Public slugs determine
reading order. One public snapshot supplies the Web route plan, navigation,
language links, RSS, Atom, JSON Feed, sitemap and localized search indexes.

To exercise a rename, change `slug: fern` to `slug: alpine` in
`content/fern-en.md`, keeping the ID. The example reserves `/en/fern/`
as a forwarding page for that record. To withdraw the French release,
move `content/release-fr.md` out of the public directory. Export to a new
directory, giving the previous stage as the second argument.

```sh
./exporter second first
./exporter clean
```

The second stage reuses verified HTML with matching inputs. Its feeds,
indexes and navigation are projected again from the current sources.
Compare `second/site/` with `clean/site/` and replace the mounted tree as
a unit. Copying over a prior deployment can leave withdrawn files online.
For layout changes, increment the renderer version or omit the prior stage.

## Verify the complete reader journey

From `framework/`, with the same environment and matching Chromium and
ChromeDriver executables on PATH, run the [integration test](../../framework/test/browser/handbook_tests.blood).

```sh
VAMP_TEST_BROWSER=1 blood test --frozen --engine native test/browser/handbook_tests.blood
```

The test creates a fresh project, applies this recipe, compares every public
byte after the edits and resolves links and anchors. A file-only loopback
host then serves the export to separate script-free and enhanced profiles.

## Recipe inputs for Vamp CLI

The starting mode is static with the generated Wasm and SEO options
disabled. The Web checkout supplies route planning and incremental export.
The recipe vendors the local 0.0.1 candidates for `vamp_content`,
`vamp_feeds` and `vamp_search`, including the search island and DOM frame
adapter. The [app manifest](package.blood.in) grants filesystem and process
access to the content package for its image dependency. The remaining two
extensions need no capabilities. This text-only example starts no image
worker. There are no migrations or server registrations. The [workspace](workspace.blood.in)
and [lock](package.lock) pin the compiler and external packages.
The [preparation tool](tools/prepare.blood) is the local recipe. Automatic
installation from the Vamp CLI catalog remains a separate step.
