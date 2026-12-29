# Build a static site with Vampiric

From a framework checkout, create a site with the pinned Blood 0.0.24 toolchain.

```sh
vamp new field_notes --static --local /path/to/framework/web
cd field_notes
vamp build
```

Deploy **only `dist/`** to the root of a static host such as Cloudflare Pages.
The starter writes `index.html` and `about/index.html`, a fingerprinted stylesheet
and an asset manifest. The exported pages work without a database or app process.
Use `vamp build --release` to require a frozen lockfile. `vamp ci` also builds the
site with a frozen lockfile after its checks and tests.

## Edit pages and reuse them on the server

In `app/views/pages.blood`, add a `SitePage` to `site_pages`, then customize
`render_site_page`. Both the exporter and `config/routes.blood` call this view.
Use `/` for home and lowercase paths such as `/guide/start` for directory indexes.
Segments may contain letters, digits, underscores and hyphens. Omit trailing
slashes. The framework reserves `/assets`, `/up` and `/ready`.

The starter ships precompiled Tailwind CSS, daisyUI and page styles in
`public/assets/vamp.css`. For lasting changes, edit `app/assets/vamp.css`
and regenerate the public stylesheet with your Tailwind workflow. The static
build fingerprints the files declared in `app/assets/manifest.json`.
Creating the app with `--wasm` adds the portable Blood browser package and
requires the Wasm toolchain at build time. The asset manifest lists that
module for compatible hosts. Ordinary browsers still use HTML and CSS.

Run `vamp test test/boot_tests.blood` and `vamp build` after changing a view.
For a local preview through the app, run `vamp db prepare` and `vamp server`.
To turn the project into a server application, remove `config/static.blood`
and run `vamp build`. The page definitions, routes, tests and asset files stay
in place. Server builds can then use `--release --target linux-x64`.

## Bring an existing Blood renderer

A project with the usual `package.blood` entry `NAME.main` can supply a
second entry called `NAME.site.main` in `config/static.blood`. The CLI
uses the presence of that file to select static builds. It runs the local
exporter from the project root with one argument.

- The generated starter receives the fingerprinted stylesheet URL and writes
  a JSON array of `path` and `markup` strings to stdout. The complete report
  must fit within 4 MiB. The CLI validates each path and writes the pages.
- For a larger site, put the exact line `// vamp:static directory` in the
  exporter file. The argument then names an empty staging directory. Write
  all public files there, including `index.html` and assets. The exporter
  owns asset generation in this mode. Return exit code zero when done.

For example, use this directory exporter in a package named `landing` with
the `html` dependency and access to `.Env`, `.Stdio` and `.Fs`.

```blood
namespace landing.site

// vamp:static directory
pub fn main() -> u8 needs { std.sys.Env, std.sys.Stdio } fails { std.sys.IoError } {
    let args = std.os.args()
    if args.len() != 1 { return 2 }
    let page = html"<main><h1>Landing</h1></main>"
    provide { std.sys.SystemFs } {
        std.sys.write_text("${args[0]}/index.html", page.as_str())?
    }
    0
}
```

Both modes validate the staged files before publishing. Keep the site within
25,000 files, 2,048 directories and 200 MiB total. Use ordinary files with
ASCII letters, digits, underscores, hyphens and dots in their names. Hidden
entries and symlinks are rejected. A successful rebuild swaps in the complete
new directory, dropping stale pages. When the contents are unchanged the CLI
leaves `dist/` untouched.

Keep source files outside `dist/`. The CLI checks `tmp/static.sha256` before
replacing a previous build. If the receipt is missing or files in `dist/`
were edited, move the directory aside and rebuild. A failed renderer leaves
the last published site in place.
