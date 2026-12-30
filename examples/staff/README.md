# Staff events in a fresh Vampiric app

A fictional events team can see its own organization. Editors can rename only the events they own. Viewers have read access. The same session and policy checks apply to a table, a direct URL and an ordinary HTML form.

## Build the exercise

Install [Vamp CLI](https://github.com/VampiricHQ/cli/releases/latest) separately and put its `bin/` directory on your `PATH`.

Start at the Vampiric Web checkout root with Blood 0.0.24, Clang, Botan 3 with its development files, Git and `patch`. The package installs require GitHub access. Use the exact app name `staff` and generate authentication first so identities are migration 001.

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
cp -R "$sample/app" "$sample/config" "$sample/db" "$sample/test" .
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
| Resolve the actor and reload their role | [app/policies/event.blood](app/policies/event.blood) |
| Bind the permission scope before lookup and update | [app/models/event.blood](app/models/event.blood) |
| Declare the writable title and project per-record permissions | [app/admin/events.blood](app/admin/events.blood) |
| Verify form credentials, bind fields and handle conflicts | [app/controllers/admin/events.blood](app/controllers/admin/events.blood) |
| Render navigation and the editor | [app/views/admin/events.blood](app/views/admin/events.blood) |
| Check tenant separation, revoked access and stale edits | [test/admin_events_tests.blood](test/admin_events_tests.blood) |
| Verify a bcrypt sign-in, claim one TOTP counter in SQLite and invalidate a grant after reset | [test/mfa_tests.blood](test/mfa_tests.blood) |

The [migration](db/migrate/002_create_events.blood) models one staff role per identity. A composite foreign key ties the event owner to the same tenant. A conditional update rechecks tenant, ownership, version, current role and local identity status together. A stale submission returns 409 with the user's escaped input.

The example renders up to 50 rows in ID order. It registers no create or delete route. A real application should supply its own membership selection, pagination, audit and disclosure rules.

The HTTP tests use the authentication generator's deterministic session fixtures. The MFA test also calls the installed auth adapter with a fictional bcrypt digest and a public TOTP test vector. An atomic conditional update accepts the counter once. The shareable account provider opens worker-local connections to a temporary SQLite database. The test supplies the matching grant to the request layer. In an app, retrieve the grant from protected server storage for the exact session on each request. The normal server returns 503 for staff routes until an application configures reviewed session and identity providers and a trusted authority shared with the session controller. Never enable test providers in a live server.
