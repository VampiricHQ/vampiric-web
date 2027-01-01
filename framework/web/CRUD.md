# Owned records in generated applications

The experimental owned scaffold adds HTML and JSON writes to a full-stack project. A fresh
project denies every private request. The generated tests demonstrate the complete flow
with two test identities and a separate policy. Those providers never ship in an app build.

## Build a Note

```sh
vamp generate authentication
vamp generate scaffold Note title:str body:str --owned --dry-run --json
vamp generate scaffold Note title:str body:str --owned
vamp generate controller Note --output json
vamp db prepare
vamp test test/notes_tests.blood
vamp test test/notes_api_tests.blood
vamp context --route 'PATCH /notes/1' --json
vamp api schema --json
```

The record name and plural are configurable. The initial owned shape takes two required
strings, `title` followed by `body`. The migration adds an indexed owner foreign key, a
positive lock version and a publication flag. The generation receipt records `--owned`.
The HTML and JSON actions share `app/actions/notes.blood`. Other scaffolds
keep their local editor and expose only read actions as JSON. Generating
authentication disables the demo editor throughout the application.

## Follow one write

1. Read `config/routes/notes.blood` and `app/actions/notes.blood`. New and edit
   require a session with write access. A GET cannot submit a mutation.
2. Connect the same reviewed session store, identity provider and trusted authority as
   `sessions_handle` in `notes_private`. Replace the default denial with an application
   policy. Read [the identity integration guide](IDENTITIES.md) before enabling access.
   The test service in `test/notes_tests.blood` demonstrates provider wiring only.
3. The browser submits a same-origin form with the session token. An edit or deletion
   includes `lock_version` and can use a POST override. The controller verifies the
   session before resolving PATCH, PUT or DELETE. Both transports call `notes_policy`
   with the final operation. It obtains the owner through `private_owner`.
4. `change_note` in `app/data/note.blood` checks ownership and the submitted version
   in the write transaction. A stale form returns 409 with the submitted text escaped
   and its original version intact. An ordinary save cannot change publication or
   ownership. A successful form write redirects with 303.
5. `visible_notes_scope` controls the list, count and detail projections. Publication
   requires an application-defined action. Public refresh events are dispatched after
   the transaction commits and only when the visible row changes.

| Route | Required input | Success |
| --- | --- | --- |
| GET /notes or /notes/{id} | Public scope | 200 or 404 |
| GET /notes/new or /notes/{id}/edit | Authorized cookie | 200 |
| POST /notes | title, body | 303 |
| PATCH or PUT /notes/{id} | title, body, lock_version | 303 |
| DELETE /notes/{id} | lock_version | 303 |

The API uses the same paths under `/api/v1`, omits HTML forms and requires a session
cookie, matching Origin, one `X-CSRF-Token` header and a JSON object. Use a JSON
integer for the version. Creation returns 201 and updates return 200 with the new
version. Successful deletion returns 204. The error statuses include 403 for denied
access, 404 outside the owner scope or after deletion, 409 for a stale version and
422 for invalid fields. Read endpoints retain the generated typed client. The compiled
schema lists the write parameters and response types.

## Validate a partial edit

The [workshop example](../test/model_change_tests.blood) uses
`vamp_web.change_plan` with the editable names from `FormFields`. It
extends title and body with calendar dates, an explicit list of statuses
and a bounded seat count. Keep ownership, publication and the expected
revision outside the editable list.

Decode bounded form pairs with `plan.form` or an allowlisted JSON object
with `plan.json`. Missing keys mean `Absent`. An empty control or JSON
null means `Clear`. Both paths normalize text line endings and collect
field codes in declaration order. JSON integer fields require numbers.
The application merges a draft with prior values, checks transitions and
required fields on submission and appends record errors with an empty
field name. Translate the codes in the current locale.

Check the revision before treating a repeat as unchanged. Call
`plan.changed` with the previous editable values and validated changes.
If the list is empty, return the current revision without writing.
Otherwise use a conditional update inside a transaction and dispatch the
saved change notification only after commit. A `SavedChanges` report
contains just the field names and saved revision.

## Edit an invoice and its lines together

An application can opt into one level of nested edits. The
[invoice fixture](../test/nested_form_tests.blood) shows the complete HTTP handler,
SQLite store and script-free form. Configure the fields in the order the application
reads them.

```blood
let form = vamp_web.NestedForm {
    parent: ["memo"], collection: "lines", fields: ["description", "quantity"],
    integers: ["quantity"], limit: 8,
}
```

Give each row a stable key such as `book` or `new7`. The key identifies a control
throughout correction. Only the stored ID identifies an existing line. Use
`form.render("/invoices/1", visit.form_token, changes)` to render labelled controls,
including a removal checkbox on each existing row. Add a blank `.Add` row for a new
entry. Decide in the application whether a completely blank entry can be skipped.

The HTML control `lines[book][quantity]` corresponds to the first quantity below.
Send this object with the normal session cookie, Origin and CSRF header.

```json
{
  "memo": "After",
  "lock_version": 3,
  "lines": [
    {"key":"book", "id":10, "lock_version":2, "description":"Blue", "quantity":2},
    {"key":"pen", "id":11, "lock_version":3, "remove":true},
    {"key":"new7", "description":"Lamp", "quantity":3}
  ]
}
```

1. Call `vamp_server.nested_input` with the trusted authority, scheme flag, route
   format and form. Both formats yield the authenticated visit and `NestedChanges`.
   Fields and keys use 1–48 ASCII letters, digits or underscores. Each level permits
   1–16 writable fields. Requests allow up to 32 rows and 65,536 bytes. Repeated
   IDs, duplicate fields and undeclared names fail decoding.
2. Validate the submitted strings before saving. The `integers` list also accepts
   JSON numbers for those child fields. Attach one `NestedError` to each invalid
   control using `form.path(row.key, "quantity")`. Render the same changes and errors
   to preserve values, versions and focus, or return each error's `problem()` as
   JSON with its field path and code.
3. Pass the session actor and route's invoice ID to `vamp_server.save_nested`.
   Implement `NestedStore` using the supplied transaction. Scope every lookup
   to the actor and invoice, return `None` for inaccessible records, and guard
   every update and delete with the submitted version. Insert new rows under
   that invoice. Return false if a conditional write misses. A conflict or
   database error rolls back all writes. Only explicit removals delete lines.

Run `blood test --engine native test/nested_form_tests.blood` from `framework/`.
The live browser case needs Chromium and ChromeDriver on PATH.
