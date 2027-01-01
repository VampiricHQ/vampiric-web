# Optional GraphQL reader

[Install `vamp_graphql` v0.0.1](https://vampiric.dev/ecosystem/graphql/) with `vamp add graphql` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This Blood 0.0.24 source package handles a bounded subset of GraphQL reads. Applications opt in by declaring operation names, one collection, a single list association and two public types. The package has no network, database or file capabilities. No route is installed automatically.

## Bind a reader

Use the same `@derive(std.Json, std.JsonSchema)` records that an HTTP controller returns. Keep tenant keys, join columns and unpublished fields in separate storage types. The [bookshop consumer](../../framework/test/fixtures/graphql/consumer_tests.blood.in) shows a complete SQLite example.

```blood
let reader = vamp_graphql.bind<Author, Post>(.{
    root: "authors", parent: "Author", relation: "posts", child: "Post",
    operations: ["Books", "Cards"], declaration: "bookshop.library",
    extra_rows_per_parent: 257,
})?
let plan = reader.plan(document, .{ page_size: 20, cost: 64, rows: 560, queries: 2 })?
```

`reader.sdl()` emits the schema from the public JSON declarations. Strings and booleans use their GraphQL scalars. The custom scalar `Long` represents a signed 64-bit integer encoded as a JSON number. `Issue.path` locates a rejected selection, and `Issue.extensions` carries the application declaration and error code.

```graphql
query Books {
  authors(limit: 2) {
    id
    name
    total
    posts(limit: 4, offset: 3) { id title }
  }
}
```

The grammar requires one named query with one root. Arguments are literal nonnegative integers. Each list defaults to ten rows starting at offset zero. Duplicate selections, unknown arguments, aliases, directives, variables, fragments, introspection, mutations and subscriptions are refused. The reader exposes scalar fields and one level of associated records.

## Load and render

1. Check the input byte limit at the HTTP boundary. Call `reader.plan` before doing any database work. The plan bounds document bytes, depth, per-list size, selected field cost, rows including offsets and additional scans, and the number of SQL statements.
2. Apply the trusted viewer's model scope to both queries, including counts. Use `plan.page` for the parent list and `vamp_web.association_page` to batch the child lookup in groups of 64 IDs. Skip it entirely when `plan.children` is absent. Enforce the query budget with `sql.QueryBudget` and keep the loader's scans bounded. A plan cannot measure arbitrary SQL.
3. Supply `Vec<vamp_graphql.Row<Author, Post>>` to `vamp_graphql.render(plan, rows)`. It checks page sizes and public projections before emitting the selected fields in query order. An error can be returned as `vamp_graphql.Errors { errors: [issue] }`.

The bookshop reserves 129 rows for a bounded count probe and 128 for a child window per parent. It rejects a larger shelf. Database indexing, admission limits and reader authorization remain application decisions.

## Verify

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen` and `blood test --frozen --engine native` here. From `framework/`, run `blood test --frozen --engine native test/graphql_reader_tests.blood`. The latter creates an isolated consumer and compares HTTP JSON pages and GraphQL results with hidden and cross-tenant rows present.
