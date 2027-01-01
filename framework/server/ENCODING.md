# Serve gzip on a native release

## Fingerprinted files

Use the matching Web and CLI sources. New full-stack apps select the
request-aware fingerprint route when their bundled server supports it.
Older runtimes keep the identity route. In an existing app, update the
vendored Web runtime and change the fingerprint handler in
`config/routes.blood` to

```blood
if info.name == "fingerprint" {
    return vamp_server.asset_request(config.assets, req.param(0) ?? "", req)
}
```

Update the route's handler name to `"vamp_server.asset_request"` too. The
existing `asset_response(bundle, file)` remains available for identity reads.

Create `app/assets/encodings.json` with the single value `["gzip"]` and run
`vamp build --release`. Omit the file to keep the original manifest. Only
native release packaging adds compressed files. Working assets and static
exports are unchanged. There is no Brotli provider in this path.

The release stores a gzip variant for CSS or Wasm of at least 256 bytes
when level 6 saves space. URLs still use the original fingerprint. Each
entry in the manifest's optional `gzip` list identifies the exact original
file and the SHA-256 digest of the compressed bytes. The release inventories
both files. The server loads the variant by digest, verifies it and compares
the decoded bytes with the original under a strict output limit at boot.
The 4 MiB file and 16 MiB bundle limits include compressed representations.
A broken declared variant fails startup. An unlisted file cannot be requested.

## Public HTML

After authorization and visibility checks, pass a buffered reader response
to `vamp_server.public_html_response(req, move response)`. See
[Journal's reader hook](../journal/app/actions/conditional.blood). Opt in only
for data shared by all readers of a representation. Keep personalized actions
outside this hook. Cache directives, cookies set by the action, variation by
cookie or authorization, non-HTML, SSE and streamed output are excluded.

The helper compresses eligible GET and HEAD responses between 1,024 and
262,144 bytes at level 1. Both paths preserve the media type, use the selected
length for HEAD, add `Accept-Encoding` to `Vary`, and match validators against
the selected representation. Explicit zero weights override wildcards. Missing
preferences select identity. Rejecting all available representations returns
406. Journal rechecks publication even on cache hits.

## Reproduce

From `framework/` with Blood 0.0.30, run

```sh
blood test --engine native web/encoding_tests.blood server/encoding_tests.blood
BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --show-output test/encoding_tests.blood
```

The [loopback test](../test/encoding_tests.blood) starts Journal with an
editor and a separate public listener sharing a database. It checks missing,
corrupt and stale bytes, round trips CSS, Wasm and a published article, then
withdraws the article with a warm validator. The CLI workspace also has
`blood test --engine native vamp/encodings_tests.blood`.

One Linux x86-64 run on loopback used 40 sequential fresh connections per
coding after warm-up. The test reads all Journal threads' Linux schedstat
CPU counters. Other systems can run the checks without CPU metrics.

| Buffered public article | Body bytes | Mean server CPU | Mean client elapsed |
| --- | ---: | ---: | ---: |
| Identity | 4,672 | 335,720 ns | 464,749 ns |
| gzip | 670 | 197,384 ns | 268,846 ns |

This synthetic article repeats one sentence. The run measures a correctness
fixture with fixed ordering, local cache effects and no network delay. Time
differences vary between runs. Use representative content and repeated trials
before choosing a production policy.
