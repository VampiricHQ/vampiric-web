# Staff events in a fresh Vampiric app

A fictional events team can see its own organization. Editors can rename only the events they own. Viewers have read access. The same session and policy checks apply to a table, a direct URL and an ordinary HTML form.

## Build the exercise

[Install Vamp CLI](https://vampiric.dev/cli/#install) and put `~/.local/bin` on your `PATH`.

Start at the Vampiric Web checkout root with Blood 0.0.30, Clang, Botan 3 with its development files, Git and `patch`. The package installs require GitHub access. Use the exact app name `staff` and generate authentication first so identities are migration 001.

```sh
repo="$PWD"
sample="$repo/examples/staff"
vamp version
trial=$(mktemp -d)
cd "$trial"
vamp new staff --local "$repo/framework/web"
cd staff
vamp generate authentication
vamp add auth
vamp add permissions
vamp add admin
patch --dry-run -p1 < "$sample/register.patch"
cp -R "$sample/app" "$sample/config" "$sample/database" "$sample/test" .
patch -p1 < "$sample/register.patch"
blood check --frozen
vamp db prepare --environment test
vamp context Event
vamp test test/admin_events_tests.blood
vamp test test/mfa_tests.blood
vamp check --lint
vamp test
```

The [patch](register.patch) adds a route registration, a handler and migration 002. It leaves the starter files intact. The example calls the package APIs directly so you can trace the policy, query and view separately.

## Follow one request

| Operation | Where it lives |
| --- | --- |
| Match the four routes under `/admin/events` | [config/routes/events.blood](config/routes/events.blood) |
| Resolve the actor and reload their role | [app/permissions/event.blood](app/permissions/event.blood) |
| Bind the permission scope before lookup and update | [app/data/event.blood](app/data/event.blood) |
| Declare the writable title and project per-record permissions | [app/admin/events.blood](app/admin/events.blood) |
| Verify form credentials, bind fields and handle conflicts | [app/actions/admin/events.blood](app/actions/admin/events.blood) |
| Render navigation and the editor | [app/pages/admin/events.blood](app/pages/admin/events.blood) |
| Check tenant separation, revoked access and stale edits | [test/admin_events_tests.blood](test/admin_events_tests.blood) |
| Verify a bcrypt sign-in, claim one TOTP counter in SQLite and invalidate a grant after reset | [test/mfa_tests.blood](test/mfa_tests.blood) |

The [migration](database/changes/002_create_events.blood) models one staff role per identity. A composite foreign key ties the event owner to the same tenant. A conditional update rechecks tenant, ownership, version, current role and local identity status together. A stale submission returns 409 with the user's escaped input.

The example renders up to 50 rows in ID order. It registers no create or delete route. A real application should supply its own membership selection, pagination, audit and disclosure rules.

The HTTP tests use the authentication generator's deterministic session fixtures. The MFA test also calls the installed auth adapter with a fictional bcrypt digest and a public TOTP test vector. An atomic conditional update accepts the counter once. The shareable account provider opens worker-local connections to a temporary SQLite database. The test supplies the matching grant to the request layer. In an app, retrieve the grant from protected server storage for the exact session on each request. The normal server returns 503 for staff routes until an application configures reviewed session and identity providers and a trusted authority shared with the session controller. Never enable test providers in a live server.

## Run the staff office exercise

The [office version](office/) is a separate recipe for a fresh `staff` project. The original four admin routes and authentication exercise above remain independent. Use Blood 0.0.30 with the local Web and CLI sources and a populated package cache. Set `VAMP_CLI` to the absolute development executable, then run this from `framework/`.

```sh
blood test --frozen --engine native test/staff_office_tests.blood
```

The [trial](../../framework/test/staff_office_tests.blood) starts with `vamp new staff --no-seo --local /absolute/path/to/web/framework/web`. It copies the office files, adds [Audit](../../extensions/vamp_audit/) and [Reports](../../extensions/vamp_reports/) from this checkout and pins Permissions 0.0.1. Audit receives Clock, Fs and Stdio. It registers `office_routes()`, dispatches Program to `office_handle`, installs `create_program_001()` and seeds the two fictional teams with `program_seed()`.

Use [the schedule](office/app/data/program.blood) to adjust a draft and its existing sessions in one transaction. Review an application's saved upcoming filter before approving the batch. A reviewer advances [one approved event](office/app/admin/batches.blood) at a time. Access is checked again for the original coordinator on each item. The [report](office/app/pages/program.blood) and its saved CSV link read the same upcoming rows and reload the viewer's active role. Only published items link to a committed change.

This is one publication run per organization on loopback. The harness provisions temporary session and form values after moving the release. The seed contains no login credentials. A deployed application would use its own session provider and job scheduler.
