# Vampiric Web site

[Open the Cloudflare preview](https://vampiric-web.voxel-north-technologies-inc.workers.dev/) · [Docs](https://vampiric-web.voxel-north-technologies-inc.workers.dev/docs/) · [Why Blood?](https://vampiric-web.voxel-north-technologies-inc.workers.dev/why-blood/) · [Benchmarks](https://vampiric-web.voxel-north-technologies-inc.workers.dev/benchmarks/)

Edit the fragments in `site/pages/`. The shared navigation, layout and page list are in [build.py](build.py). The language comparison is built from [WHY-BLOOD.md](../WHY-BLOOD.md). The example source, brand assets and journal demo come from their canonical files in this repository.

From the repository root with Python 3.10 or newer, build the static files.

```sh
python3 site/build.py
```

Serve the resulting `_site/` directory from the root of a local static web server. Check the mobile menu, both post states, copy buttons, documentation links and demo. The benchmarks page publishes the framework sweep results; the model leaderboard deliberately contains no results yet.

## Deploy

The preview uses the static-assets Worker named `vampiric-web`. The production domains are managed separately. Use a checkout directory named `vampiric-web`, since the Cloudflare CLI derives the Worker name from it. Check the signed-in account and confirm the generated name in `.cloudflare/output/v1/workers/default/worker.config.json` after the dry run.

```sh
cf whoami
python3 site/build.py
cf deploy _site --dry-run
cf deploy _site
```

This is a manual upload. A Git push by itself does not deploy the preview.

## Artwork

[The castle](art/castle.png) is drawn on a 520 × 320 grid. Regenerate it with `uv run site/art/castle.py`. The [headline](art/headline.svg) uses a local installation of Dank Mono. Run `rsvg-convert -w 2040 site/art/headline.svg -o site/art/headline.png` after editing. The site serves the rendered headline and wordmark. Other text uses Dank Mono where installed and falls back to a system monospace. Keep font binaries out of the repository.
