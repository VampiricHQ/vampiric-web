# Read the installed Vampiric documentation over MCP

Configure an optional local stdio client with the absolute path to your compiled
`vamp` and the two arguments `docs`, `serve`. No project directory, authentication,
network connection, skill installation or model is needed. The [server](../../framework/vamp/docs/mcp.blood)
lives in the CLI so its generator list, version and recipes cannot drift from
`vamp docs`. This separate package is a Blood protocol client for verification.

| Tool | Arguments | Response |
| --- | --- | --- |
| `version` | Empty object | Version and source |
| `search` | `query`, optional `version` | Up to five topics |
| `topic` | `query`, optional `version` | Exact topic or generator shorthand |
| `generator_schema` | `query`, optional `version` | Registered generator arguments and examples |

The lookup is a pure function of typed arguments and the installed registry.
MCP has no tool for running a command or reading an app. Stdio is the only
service the server loop needs. Each request has an 8 KiB frame limit, a
1 KiB argument limit and a 128-byte query limit. Answers use up to 4 KiB
of JSON before transport framing. Unknown topics, unknown fields, incompatible
versions and partial matches on exact lookups fail.

From the checkout root build the CLI. Run the probe from this directory.

```sh
cd framework
blood build vamp.main -o tmp/bin/vamp
cd ../integrations/docs-mcp
blood check
blood lint
blood test
blood run -- ../../framework/tmp/bin/vamp
```

The probe opens a local child process, sends a real initialization and tool
sequence, compares a complete topic to CLI JSON, tries an unavailable operation
and disconnects. It also closes a second connection before initialization.
For ordinary terminal use run `vamp docs change-field` or `vamp docs --search test`.
