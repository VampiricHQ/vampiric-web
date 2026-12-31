# One convention for a maintainer and a coding agent

**Proposed app contract.** This is the experience to build. The development CLI supports [discovery](https://github.com/VampiricHQ/cli/blob/main/README.md). The [implementation cards](09-agents.md) describe how to make each example true.

When a visitor opens `/posts/42`, a route chooses an **action**. The action asks the **data** code for the post. If the reader can see it, the action returns an HTML **page** or JSON. For developers familiar with MVC, actions live in controllers, data rules live in models, and pages are views.

## Predict the file from the name

| I want to change… | First place to edit for Post | Convention |
| --- | --- | --- |
| Which URLs exist | `config/routes.blood` | Method, path, handler and name in one registration |
| Which records exist for readers | `app/data/post.blood` → `visible_posts` | Singular record, one scoped query for list and detail |
| Who may perform a protected operation | `app/permissions/post.blood` | Check the rule in `test/permissions/` |
| How a request becomes a response | `app/actions/posts.blood` → `show` | Plural controller, named action, typed input |
| Which actions return JSON | `app/actions/posts.blood` | Declare JSON output on the controller route. Share the model scope with HTML and map only public fields |
| What the reader sees | `app/pages/posts.blood` → `show` | Typed HTML, no query or policy decision |
| What happens while typing | `app/interactions/title_feedback.blood` | Register the interaction in `config/interactions.blood`. The server checks the same rule on save |
| A column on an existing table | `database/changes/002_add_summary_to_posts.blood` | Next unused ID in this example. Register in `database/migrations.blood` |
| Which records a fresh database starts with | `database/starting_data.blood` | Load them with `vamp db seed` |
| Which example records tests can use | `test/sample_data/posts_tests.blood` | Keep test data separate from the app’s starting records |
| What must remain true | `test/posts_tests.blood` | One discoverable resource suite first. Separate a worker or transport suite when needed |
| A background action | `app/jobs/publish_post.blood` | Named verb, typed payload and explicit effects |
| What starts at boot | `config/app.blood` and `main.blood` | Providers in config, process lifetime in main |

Use `BlogPost → blog_post → blog_posts → /blog_posts`. Plural overrides are declared once and used everywhere. Use the same names for route discovery, filenames, help and test selection. Static resource names take precedence over `{id}`. New apps start with one route file and one migration registry. An empty extension directory can wait for its first use.

## Who owns each fact?

- **The application** owns editable Blood, policies, tests, migrations and the short project guide. Generator output becomes ordinary application code immediately. An applied migration stays immutable.
- **Blood** checks types, effects, derives and declared failures. A derive can describe fields or a protocol. The application still decides what a reader is allowed to see.
- **The framework** owns boot, adapter boundaries, default rendering, error mapping and tested helpers. Generated apps track the matching packages in `framework/vamp_web/` and `framework/vamp_server/`. Use `vamp web update` to update them.
- **The CLI** plans changes, checks collisions, records ownership and invokes the toolchain. Its help, JSON discovery and offline docs use the same registry. A receipt records what was written. App behavior never depends on a receipt.
- **The browser** receives working HTML first. The [Hotwire-style interactivity plan](11-interactivity.md) keeps Tailwind and daisyUI on ordinary HTML elements. A live notification tells a Blood client to fetch the authorized representation again. It carries no post body. Enable browser subscriptions only after H03 and S07 prove the required capabilities.

Avoid a second editable resource specification or an agent-only application DSL. Compute metadata from declarations. Keep disposable indexes under `tmp/`. New development databases live under `storage/databases/`. Check older apps for existing development databases in `tmp/` before clearing that directory.

## Example 1 · Fix a draft leak

Proposed terminal transcript, with illustrative positions. These are design fixtures. The command should answer a routine question in one screen.

```text
$ vamp context --route 'GET /posts/42'
posts.show   GET /posts/{id}
handler      app/actions/posts.blood:19  show
reader rule  app/data/post.blood:12        visible_posts
view         app/pages/posts.blood:27        show
also uses    posts.index
check        vamp test test/posts_tests.blood

$ vamp test test/posts_tests.blood
VAMP_REQUEST_STATUS  GET /posts/42  expected 404  got 200
test/posts_tests.blood:31  draft is missing by ID
handler  app/actions/posts.blood:19  show
next     vamp context --route 'GET /posts/42'
```

Read the named test and the two model call sites. If show uses an unrestricted lookup, change it to call the same scoped query as index with a bound ID. Keep or strengthen the failing assertion. Test hidden, published, withdrawn and unknown. The smallest repair can be one edited caller. The proof still covers both URLs.

## Example 2 · Add a field without replacing the scaffold

```text
vamp generate field Post summary:str=Pending --dry-run --json
vamp generate field Post summary:str=Pending
vamp db migrate
vamp check --changed
vamp test --changed
```

The planner proposes a forward migration and its registration. It points at remaining model, permitted input, form and test edits. A non-null column on a populated table needs an explicit backfill plan. Omit the default in this example and preview must refuse the unsafe plan. The explicit default above preserves old rows. A field rename starts with `vamp context Post --field title`. An agent can inspect affected references before editing. Never replay the original scaffold over hand-written work.

## Example 3 · Schedule publication at noon

Start with a working app that has the explicit Post publication rule. Add nullable UTC `publish_at` and keep old records' behavior. The reader scope becomes `published AND (publish_at IS NULL OR publish_at <= now)`. Bind one clock reading per request. Inject 11:59:59, noon and 12:00:01. Both URLs must agree at all three times and go private immediately on withdrawal. The queued event, cache and browser are consumers of this decision. None should become a second authority on which rows are visible.

## Example of the generated app guide

Keep the initial guide small enough to read on every task. Fill in only commands that ship with that version. A newly created app has no Post yet. The resource name below is illustrative.

```text
This is a Vampiric Web app. Write code and tests in Blood. Use vamp from the app root.
Find one resource with vamp context NAME or vamp context --route 'GET /posts/42'.
Routes live in config/routes.blood. Edit a reader rule in app/data/<singular>.blood.
Actions and typed views use app/actions/<plural>.blood and app/pages/<plural>.blood.
Keep access rules out of templates. Bind request fields explicitly.
Add a new migration for existing data. Never edit an applied migration.
Preview generators with --dry-run --json. Generated source belongs to this app.
Run vamp test test/<plural>_tests.blood, then vamp check. Use vamp ci before handoff.
If a type fails, read the first source diagnostic. Use vamp expand SYMBOL for derives.
```

## Keep these conventions honest

For a new default, show the smallest generated diff, the locator result and the failure a maintainer will see. Try it on both Post and Page. Delete an optional helper if neither needs it. A shortcut that lowers token count but hides a failed test or sends a reader private data fails acceptance. Use the [evaluation and showcase plan](10-proof.md) to measure the cost of the next change.
