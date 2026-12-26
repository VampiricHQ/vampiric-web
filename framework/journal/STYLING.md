# Night Journal styles

Blood renders the views. Readers load one local [stylesheet](public/assets/vamp.css) at `/assets/vamp.css`. The checked-in file works offline. Only maintainers changing styles need the build tools.

The [CSS entry point](app/assets/vamp.css) uses Tailwind CSS 4 and daisyUI 5. It scans only the Blood views. Keep complete utility names in the markup so [Tailwind can detect them](https://tailwindcss.com/docs/detecting-classes-in-source-files). Use daisyUI semantic colors and component classes for the default light and system dark themes. A new app can reuse this entry point with its own `app/views/` and rebuild after generating views.

The [daisyUI include list](https://daisyui.com/docs/config/#include) keeps the bundle small. When a view needs another component, add its module name to the list before rebuilding.

## Rebuild on Linux x86-64

From `framework/journal/`, follow the [standalone build](https://daisyui.com/docs/install/standalone/) with the pinned [Tailwind executable](https://github.com/tailwindlabs/tailwindcss/releases/tag/v4.3.5) and [daisyUI plugin](https://github.com/saadeghi/daisyui/releases/tag/v5.8.3). Keep both tools in a disposable directory. The checksums below are the upstream release asset digests. Stop if either check fails.

```sh
build=$(mktemp -d)
mkdir "$build/assets"
cp app/assets/vamp.css "$build/assets/"
cp -R app/views "$build/views"
curl -fsSL https://github.com/tailwindlabs/tailwindcss/releases/download/v4.3.5/tailwindcss-linux-x64 -o "$build/tailwindcss"
curl -fsSL https://github.com/saadeghi/daisyui/releases/download/v5.8.3/daisyui.mjs -o "$build/assets/daisyui.mjs"
echo "e47695cee3f0d90623a91f3939b08bdee610eb5ad99340adff9d4145b284d6cc  $build/tailwindcss" | sha256sum --check
echo "b1e758e7a719ca213ec51b2ebcc58678dd5b79a845b2853cb8a7426b53680762  $build/assets/daisyui.mjs" | sha256sum --check
```

Once both pass, compile the copy and install the resulting CSS. Keep the temporary build outside the app so unrelated files cannot affect the utility set.

```sh
chmod u+x "$build/tailwindcss"
"$build/tailwindcss" --input "$build/assets/vamp.css" --output "$build/vamp.css" --minify
mkdir -p public/assets
cp "$build/vamp.css" public/assets/vamp.css
rm -r -- "$build"
cd ..
blood test --engine native test/styles_tests.blood
```

The test checks reader selectors, theme support, license notices and a 32 KiB uncompressed size budget. Update its class expectations alongside intentional changes to the views.

Both [Tailwind CSS](https://github.com/tailwindlabs/tailwindcss/blob/v4.3.5/LICENSE) and [daisyUI](https://github.com/saadeghi/daisyui/blob/v5.8.3/LICENSE) use the MIT license. Keep both copyright notices and the shared license text in the CSS entry point and compiled output.
