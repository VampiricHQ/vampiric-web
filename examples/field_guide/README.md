# Pine walks

A static field guide to a fictional trail. The trail and its species card
share one captioned photograph. Each has an ordinary HTML address.
Open the trail at `/field/`, wait for **Saved**, install the guide and
launch it from the installed entry. The date identifies the edition.
Choose **Eastern white pine** and use the named trail link to return.
Wetlands stays online only. If you reach it offline, reconnect and
select Wetlands again.

## Create a clean project

Use Blood 0.0.30 and a development Vamp CLI build pinned to Blood 0.0.30 (built from
[VampiricHQ/cli](https://github.com/VampiricHQ/cli#build-from-source) `main`; published CLI 0.0.19
targets Blood 0.0.24 and cannot scaffold this checkout) with the
[pinned Blood Web host](../../framework/web/ISLANDS.md#build-the-island-examples).
Set `VAMP_CLI` to the absolute path of the CLI executable. Set
`VAMP_BLOOD_WEB` to the directory with `LICENSE` and `js/blood-dom.min.js`.
From this repository’s root, run the following against a fresh directory.
The preparation tool replaces the generated package, workspace, lock
and static entry point.

```sh
export BLOOD_TOOLCHAIN=0.0.30 BLOOD_TOOLCHAIN_AUTO=0
WEB="$PWD"
WORK="$(mktemp -d)"
cd "$WORK"
"$VAMP_CLI" new field_guide --static --no-wasm --no-seo --local "$WEB/framework/web" --json
cd "$WEB/examples/field_guide"
blood run tools/prepare.blood -- "$WORK/field_guide" "$WEB/extensions" "$WEB/framework" "$VAMP_BLOOD_WEB"
cd "$WORK/field_guide"
blood build guide_reader.bw_open_entry --frozen --target wasm32-unknown-unknown --emit cdylib --opt z --lto full -o "$PWD/assets/reader.wasm"
blood build field_guide.site.main --frozen --dev --opt 0 -o "$PWD/exporter"
./exporter first
```

Serve only the files under `first/` at `/field/` over HTTPS or loopback.
Provide directory indexes. Use `application/wasm` for Wasm and
`application/manifest+json` for the manifest. Set `Cache-Control` to
`no-store` on `edition.json` and `wetlands/index.html`. Give the rest of
the files `public, max-age=3600`. No server application, database or
compiler runs at the public origin.

## Change an edition

In the generated project, edit `content/pine.md`. Keep the stable
`pine` slug. Its one Markdown heading supplies the trail description.
Change the title to **Canopy loop**, the heading to **Look above the
aspens by the road** and the revision to **2**. Run `./exporter next`.
Replace the published tree with `next/` as a unit. In the reader,
select **Check for updates**.

The [exporter](static.blood.in) joins the slug to
[the species card](content/species.json) and the revision to
[one dated photograph](content/editions.json). Use public material only.
The ordinary pages use a dated JPEG file. The offline edition includes
the same JPEG bytes, caption, description and both cards in one digest.
The exporter and installed reader each decode the photo using Blood’s
image package. Keep each JPEG within 48,000 bytes, 262,144 pixels and
1,024 chunks, and the complete JSON within 65,536 bytes. Use an
audience-appropriate description and a later date for every change.
The reader checks storage again before replacing an edition. Avoid
simultaneous updates in multiple tabs because the browser cannot make
the check and replacement one atomic operation.

## Verify a fresh app

From `framework/`, with matching Chromium and ChromeDriver on the path
and the variables above set, run the [browser trial](../../framework/test/browser/field_guide_tests.blood).

```sh
VAMP_TEST_BROWSER=1 BLOOD_NO_VERDICT_CACHE=1 blood test --frozen --engine native --show-output test/browser/field_guide_tests.blood
```

The trial generates a project outside the checkout and serves only
exported files. The file server stops before each offline launch.
The exporter rejects a damaged JPEG before creating output. The installed
reader also rejects a complete, digest-matching edition with unreadable
image data. The first restart reads Bark loop. The second still reads
Bark loop after the server returns a short JSON file ending inside the
photograph. The fixture serves that file as an HTTP 200 response and
does not simulate a connection failure. The third reads Canopy loop
after a complete update. The test checks
the saved bytes, image source and decoded dimensions, caption, trail
and species links, and the instructions for an online-only page.

The [reader’s platform limits](../../framework/probes/offline_guide/README.md#local-browser-result)
apply here. All three installed launches passed locally on Linux with
Chromium 159 and matching ChromeDriver. The saved editions were 33,549
and 50,579 bytes. Launch relies on a fresh HTTP-cached shell and the
saved edition in local storage. Reconnect after cache expiry or eviction.
Other browsers and platforms remain unverified.

## Recipe inputs for Vamp CLI

Begin with a static project, no starter Wasm and no SEO extension.
The [local preparation tool](tools/prepare.blood) vendors
[`vamp_content` 0.0.1](../../extensions/vamp_content/README.md), the
[reader](../../framework/probes/offline_guide/main.blood) and its DOM
frame adapter. It checks the host digest before copying it and its
license. The [app package](package.blood.in) grants filesystem and
process access to the content extension for its image dependency.
This example uses existing photographs. It starts no image worker and
requires no registrations or migrations. The [lock](package.lock)
pins external packages. Automatic catalog installation remains separate.

## Sources

The photographs are unmodified 250-pixel Wikimedia Commons thumbnails.
Both source pages mark the photographs public domain in the United States.

- [Pine bark](https://commons.wikimedia.org/wiki/File:Pinus_strobus_bark.jpg) by Robert H. Mohlenbrock, USDA NRCS PLANTS Database.
- [White pine and aspen](https://commons.wikimedia.org/wiki/File:20240905-FS-R9SPFO-KC-015-WhitePineAspen-SuperiorNF.jpg) by the USDA Forest Service, Eastern Region.
- The [National Park Service species description](https://www.nps.gov/places/eastern-white-pine-pinus-strobus.htm) supplies the identification detail.
