# Reviewed CSV imports and private reports

[Install `vamp_reports` v0.0.1](https://vampiric.dev/ecosystem/reports/) with `vamp add reports` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This Blood 0.0.30 package maps a bounded UTF-8 CSV to declared
fields. It also writes quoted CSV and packages small exports with the
pinned `vamp_archive` adapter. It has no runtime capabilities or setup actions.

Copy `reports.blood` and `package.blood` into a workspace member such as
`vendor/vamp_reports`, add `Dep { name: "vamp_reports", caps: [] }` to
the app and refresh its lock with `blood pkg lock`.

## Preview and approve

Declare headings, field names and limits on the server. Headings match
exactly in any order. The reader accepts a leading UTF-8 BOM, LF or
CRLF record endings, doubled quotes and embedded newlines in quoted
cells. Every field is required. Integers must use canonical decimal
notation within the declared range.

```blood
let columns: Vec<vamp_reports.Column> = [
    .{ heading: "Product", field: "name", kind: .Text(80) },
    .{ heading: "Stock", field: "units", kind: .Integer(1, 999) },
]
let view = vamp_reports.preview("Stock,Product\n5,Desk\n", columns)?
let key = view.key(.{ tenant: 12, actor: 8 })?
```

Show `view.issues()` and `view.rows()` to an authorized reviewer before
confirmation. Row one is the heading. Row numbers count logical records
across embedded line breaks. Columns use input positions. For a missing
heading, the column is its declared position. Structural syntax errors
stop parsing at the first ambiguous boundary. No invalid preview can
issue an approval key.

The [worked consumer](../../framework/test/fixtures/report/consumer_tests.blood.in)
binds approval to the source, declaration and authenticated scope. Keep
the approved key and source in private application storage. A key is a
comparison value, never an access credential. Use a unique receipt and
enqueue its ID in the approval transaction. Recreate the preview on
each Web checkpoint and call `batch` with the stored key, cursor and
limit. Recheck permission and normal form validation on each write.
Commit the rows and checkpoint together. Clear the source on success
and sweep expired records even after interruptions.

## Export and expire

Apply the same scoped filters and keyset ordering to the HTML and CSV.
Start a `Csv` with declared headings and call `append` for each visible
row. Propagate errors and discard a failed report. The writer quotes
every cell, doubles embedded quotes and inserts an apostrophe before
potential spreadsheet formulas. The apostrophe remains part of the
exported text. `text()` provides the CSV and `archive("stock.csv")`
provides a ZIP containing those bytes.

The example stores the UTF-8 CSV privately as `text/plain` with a
`.csv` filename, using Web's supported upload types. Use a dedicated
download route that checks the session, owner, current membership
and expiration before reading a blob. Keep it out of general download
routes. Expiry denies reads immediately. Schedule detachment and purge
separately. The application chooses the retention period up to one day
using `expiry(now, lifetime)` in Unix seconds.

Inputs and outputs are limited to 512 KiB, 32 columns, 1,000 data rows
and 4,096 bytes per unescaped cell. Totals count as data rows when
included. This adapter handles small in-memory reports.

## Verify

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen`
and `blood test --frozen --engine native` here. With Blood 0.0.30 first
on PATH and the pinned dependencies cached, run
`blood test --frozen --engine native test/report_tests.blood` from
`framework/`. The [integration test](../../framework/test/report_tests.blood)
uses SQLite, private memory blobs and a disposable Web consumer.
