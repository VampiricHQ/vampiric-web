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
The HTML and JSON actions share `app/controllers/notes.blood`. Other scaffolds
keep their local editor and expose only read actions as JSON. Generating
authentication disables the demo editor throughout the application.

## Follow one write

1. Read `config/routes/notes.blood` and `app/controllers/notes.blood`. New and edit
   require a session with write access. A GET cannot submit a mutation.
2. Connect the same reviewed session store, identity provider and trusted authority as
   `sessions_handle` in `notes_private`. Replace the default denial with an application
   policy. Read [the identity integration guide](IDENTITIES.md) before enabling access.
   The test service in `test/notes_tests.blood` demonstrates provider wiring only.
3. The browser submits a same-origin form with the session token. An edit or deletion
   includes `lock_version` and can use a POST override. The controller verifies the
   session before resolving PATCH, PUT or DELETE. Both transports call `notes_policy`
   with the final operation. It obtains the owner through `private_owner`.
4. `change_note` in `app/models/note.blood` checks ownership and the submitted version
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
