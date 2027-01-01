# Public API reference

[Install `vamp_openapi` v0.0.1](https://vampiric.dev/ecosystem/openapi/) with `vamp add openapi` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This optional Blood 0.0.30 source package produces an [OpenAPI 3.1.1](https://spec.openapis.org/oas/v3.1.1.html) JSON document and a standalone HTML reference. It takes the raw output of `vamp api schema` or the serialized version 1 `vamp_web.ApiSchema` for the running app. Keep that input private. It can describe internal controllers.

Copy this package into a local workspace, register it as a member and depend on `vamp_openapi` with no grants. Give a separate build tool the filesystem grant if it saves the output. From an app using the mounted route in the [Web test](../../framework/test/openapi_tests.blood), the build step can select just the list operation.

```blood
let selected: Vec<vamp_openapi.Publish> = [
    .{ method: "GET", path: "/api/v1/notes", operation: "desk_list" },
]
let docs = vamp_openapi.publish(schema, "Trail notes", "1", selected)?
std.sys.write_text("openapi.json", docs.specification)?
std.sys.write_text("index.html", docs.page)?
```

The selection order determines the output order. A missing, duplicate or renamed operation fails the build. A sample is a single reviewed public response record, supplied as a JSON value. Its properties must exactly match the projection. Lists wrap the sample in an array. Use fictional values. Type checks cannot decide whether text is safe to publish.

The exporter supports Web's scalar response fields, JSON bodies, path and query parameters, session cookies, explicitly declared bearer tokens, origin and CSRF headers, bodyless 204s and declared error responses. It rejects unknown input types and authentication headers. No request to a service is needed to read the resulting HTML.

Run `vamp_openapi.check_client(previous, proposed, selected)?` before replacing a saved schema. A removed or changed property, a changed success status or a new mandatory parameter identifies the consuming operation, path and field. Added properties and optional parameters are accepted. This is a compatibility check over Web declarations, with no general-purpose OpenAPI parser.

## Local tests

Run `blood check --frozen`, `blood lint --frozen`, `blood test --engine vm --frozen openapi_tests.blood` and `blood test --engine native --frozen` here. The native suite includes a file-based consumer for the Web integration test. From `framework/`, run `blood test --engine native test/openapi_tests.blood` to exercise mounted operations and a controlled client break. The source package has no registry entry.
