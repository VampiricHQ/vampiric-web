# One resource in a static site, a server or a JSON API

Start with the output you want to deploy. Follow the [installation guide](https://github.com/VampiricHQ/cli#install-for-your-user)
for [Vamp CLI 0.0.12](https://github.com/VampiricHQ/cli/releases/tag/v0.0.12)
and install Blood 0.0.24. The CLI copies Web and Server into
`framework/vamp_web/` and `framework/vamp_server/` in each new app. Use
`--local /absolute/path/to/framework/web` to try a matching development checkout.

## Choose a project

Run `vamp new journal` in a terminal. The wizard asks up to four questions.

1. **Mode** defaults to static. Choose server to serve HTML and JSON together.
   The JSON API preset skips the browser questions and leaves out views and assets.
2. **Database** defaults to Hemocortex with Studio. Choose 2 for pages in
   code on a static site or SQLite on a server.
3. **Frontend** defaults to Blood WebAssembly. Choose 2 for Preact or 3
   for HTML and CSS.
4. **Styling** defaults to daisyUI with Tailwind. Choose 2 for Tailwind alone.

Four Enters match `vamp new journal --yes`. Choosing 2 at each step matches
`vamp new journal --full-stack --preact --style tailwind`. These options
also work in scripts. A bare command without a terminal or local checkout
override takes the wizard defaults. Explicit modes keep their own defaults.

| Starting point | Edit first | What `vamp build --release` produces |
| --- | --- | --- |
| `vamp new journal --yes` | [Studio](JAMSTACK.md) and `clients/browser/main.blood` | Static blog with the Blood browser module |
| `vamp new field_notes --static --no-wasm` | `app/pages/pages.blood`, `config/static.blood` | Public files in `dist/` |
| `vamp new myblog --static --hemocortex` | `app/data/publication.blood`, `app/pages/publication.blood` | Static blog with published articles, covers and ordered galleries |
| `vamp new garden --full-stack --no-wasm` | `config/routes.blood` and a generated resource | Server bundle with assets |
| `vamp new catalog --api --hemocortex` | `app/data/post.blood`, `app/actions/posts.blood` after generating Post | Hemocortex server bundle without the HTML views or editor |

Use a static build when all readers should receive the same published
snapshot. Serve requests when the answer depends on the current user,
permissions or live changes. A static frontend can also call a separate
JSON service. The service checks each caller's access.

### Choose the browser code

Explicit `--static` projects start with HTML and CSS. Explicit `--full-stack`
projects include SQLite and a Blood browser package. Both modes accept
one frontend flag and either `--style daisyui` or `--style tailwind`.

- `--wasm` builds the rule in `clients/browser/main.blood`. Check the
  toolchain with `vamp doctor --browser`. Static projects include a
  [loader](web/STATIC.md#browser-code-in-static-pages). For full-stack
  projects, package the client with `vamp assets build --wasm` and connect
  your own host to the relevant form. Validate submissions on the server.
- `--preact` adds a **Larger text** control to the prerendered page. Edit
  `public/frontend/application.js`. The runtime ships alongside it.
- `--no-wasm` keeps the HTML and CSS and needs no browser toolchain.

## Start with the static template

```sh
vamp new field_notes --static --no-wasm
cd field_notes
vamp build --release
```

The starter's `site_pages` and `render_site_page` functions describe its pages.
The generated server can preview those same pages with `vamp db prepare`
and `vamp server`. For data-driven pages and images, see the
[static exporter guide](web/STATIC.md). Only the exporter runs at build time.
A custom directory exporter controls its own files. Adding a server route
does not automatically export it.

To turn the starter into a server project, keep the views and routes and
remove `config/static.blood` from the app after saving any exporter work.
The next build will produce a server. A static host only needs the files
inside `dist/`. Keep the authoring database and private services separate.

## Serve JSON from a controller

A controller route that returns JSON is an API endpoint. In a full-stack
app with a Post scaffold, run `vamp generate controller Post --output json`
to add JSON actions alongside the HTML actions in `app/actions/posts.blood`.
Both run under the same `vamp server` and share the model's visibility rule.

For a new app that only serves JSON, start with the slim SQLite preset.

```sh
vamp new catalog --api
cd catalog
vamp generate resource Post title:str published:bool=false
vamp generate controller Post --output json
vamp db prepare
vamp routes --json
vamp context Post
vamp api schema
vamp check --lint
vamp test
vamp server --port 3000
```

Each generator accepts `--dry-run --json` to preview the plan. The first
creates a model, controller, migration, fixtures and tests. The second adds
the JSON actions, typed client and request tests. Look for `"output":"json"`
in the route list. The generated URLs start with `/api/v1/` by convention.
The controller declares the response format independently of the URL.
`vamp api schema` reports public fields and parameters for the JSON routes.
The health checks at `/up` and `/ready` stay out of the schema.

In another terminal, try the private defaults.

```sh
curl -i http://127.0.0.1:3000/api/v1/posts
curl -i http://127.0.0.1:3000/api/v1/posts/1
curl -i 'http://127.0.0.1:3000/api/v1/posts?limit=0'
```

Expect `200` with `[]`, `404` with `{"error":"not_found"}` and `400` with
`{"error":"invalid_input"}`. Stop the server with Ctrl+C.

### Find the implementation by convention

The model is singular. Files that handle collections of records use the
plural. For example, `BlogPost` gives `blog_post.blood` and `blog_posts.blood`.
Use `vamp context --route 'GET /api/v1/posts/9'` to find one request path.

| Responsibility | Generated Post example |
| --- | --- |
| Registered routes | `config/routes.blood` registers the Post controller's routes and dispatches requests |
| Controller actions | `app/actions/posts.blood` declares the JSON routes, `PostsApi`, its reader and the public representation |
| Access rule | `visible_posts_scope` in `app/data/post.blood` controls list, count and detail |
| Database changes | `database/changes/001_create_posts.blood` and `database/migrations.blood` |
| Starting records for `vamp db seed` | `database/starting_data.blood` |
| Example records for tests | `test/sample_data/posts_tests.blood` |
| Tests | `test/posts_tests.blood`, `test/posts_api_tests.blood` |

The JSON reader calls the scoped model queries directly so it can paginate
and serialize a public projection. To change a JSON response, edit
`PublicPost` and its mapper. Do not expose the persistence record by default.
The example returns `id` and `title` while keeping `published` private.
Keep generated registrations and receipts in version control. Add forward
migrations when the data model changes. Run `vamp db schema dump` to write
the schema to `database/schema.json`.

New development databases live in `storage/databases/`. SQLite uses
`development.sqlite3` and Hemocortex uses `development.hcx`. Vamp keeps
using existing development files under `tmp/`, including named databases
such as `tmp/archive_development.sqlite3`. Back them up before clearing
that directory. Test databases still use `tmp/test.sqlite3` or `tmp/test.hcx`.

### Test publication and withdrawal

Append this test to `test/posts_api_tests.blood` in the API-only app.
It uses the generated typed client and a private in-memory database.

```blood
test "the list and detail agree when a post is published and withdrawn" {
    provide { std.sys.Clock.Live, sql.sqlite.Memory, Application(.{}, app_routes(false)), http.Call.Loopback } {
        let _ = sql.migrate(migrations())?
        let post = save_post(.None, PostInput { title: "First frost" })?
        let url = "/api/v1/posts"
        let detail = "$url/${post.id}"
        let client = PostsApi.Http.Client { base: "http://local" }
        assert client.list(.None, .None)?.is_empty()
        assert http.call(.Get, detail).status == 404

        let _ = sql"UPDATE posts SET published = TRUE WHERE id = ${post.id}".exec()?
        let public = PublicPost { id: post.id, title: "First frost" }
        assert client.list(.None, .None)? == [public.clone()]
        assert client.detail(post.id)? == public

        let _ = sql"UPDATE posts SET published = FALSE WHERE id = ${post.id}".exec()?
        assert client.list(.None, .None)?.is_empty()
        assert http.call(.Get, detail).status == 404
    }
}
```

Run `vamp test test/posts_api_tests.blood`. The first published read fails
while the model denies every row. In `visible_posts_scope` replace only
`sql"1 = 0"` with `sql"published = TRUE"`. Keep the optional ID condition.
Run the focused test again, then `vamp check --lint` and `vamp test`.
Rows created as drafts are still hidden on both URLs.

## Read relationships and choose a delete policy

In a fresh app, generate the parent before the child.

```sh
vamp generate resource Post title:str
vamp generate resource Comment post:references body:str
vamp db migrate
vamp test test/comments_tests.blood
```

Use `has_posts()?`, `post_exists(id)?` or `find_post(id)?` for the current reader.
The first two return booleans. The third returns an optional Post, as do
`first_post()?` and `last_post()?` in ID order. All five respect `visible_posts_scope`.

In `app/data/comment.blood`, the generator adds functions for both records.
`comment_parent_post(comment)?` checks both reader scopes. A hidden link yields `.NotFound`.
Use `post_has_comments(post)?`, `post_comments_count(post)?` or `post_comments(post, 20, 0)?`
for one parent. Use `posts_with_comments` with trusted predicates for a page
of parents. A unique reference such as `user:references:unique` on Profile
gives User an optional `user_profile(user)?` and a `user_has_profile(user)?` check.

By default a comment blocks deletion of its post. If all comments should
go with their post, use `post:references:cascade` when generating Comment.
The database deletes every linked row, including hidden ones, and follows
further cascading links. A restricted link can block the whole transaction.
Use a forward migration for existing tables.

For ordinary single-ID records, `delete_post(id, scope)?` requires a trusted,
nonempty write predicate without `WHERE`. A denied or absent row returns
`.NotFound`. [Owned records](web/CRUD.md) use their own owner and version
checks. See the [downstream delete test](test/relationship_smoke_tests.blood)
and [session helpers](web/IDENTITIES.md).

## Share one Hemocortex database with Studio

For HTML and JSON from the same database, generate a full-stack app in a
fresh directory. This profile can opt into the Hemocortex adapter, which
needs access to the pinned Git dependencies. For an API-only project
use `vamp new catalog --api --hemocortex` and replace `generate scaffold`
below with `generate resource`. Omit `--hemocortex` for SQLite in either
explicit profile. Adding `--database` alone cannot install an adapter.

```sh
vamp new garden --full-stack --hemocortex --no-wasm
cd garden
vamp generate scaffold Post title:str body:str published:bool
vamp generate controller Post --output json
vamp test test/posts_api_tests.blood
vamp db studio
```

New Hemocortex projects open `storage/databases/development.hcx` by default. For
concurrent access, pass the same Studio address to preparation and serving.
In this profile the HTML and JSON actions live in `app/actions/posts.blood`
and the JSON record lives in `shared/posts.blood`. Both readers use the same
model scope. To opt into publication, test the access rule first. Use
`sql"published = TRUE"` in place of `sql"1 = 0"` for this example.

Keep Studio running. In another terminal in `garden`, substitute the
`hc://` address printed by Studio for the sample address below.

```sh
db=hc://127.0.0.1:4949
vamp db prepare --database "$db"
vamp server --database "$db" --workers 2 --port 3000
```

Refresh Studio's table list and add a row to `posts` with a title, body and
`published` set to `true`. Compare `/posts` and `/api/v1/posts`. Set it to
`false` and check that both detail URLs return 404. The controller adds
read endpoints by default. Browser writes need separate authentication,
authorization and input validation. Keep Studio's private link and
unauthenticated database port on the local machine.
