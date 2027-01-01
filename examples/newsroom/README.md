# Daily science desk

This local newsroom trial consumes a fictional CMS change feed. The CMS
owns authoring. A single serving origin imports approved stories, checks
one editor’s revision grant and serves the current section, stories and
JSON Feed. A private preview never enters the public edition.

## Run the packaged reader

Use Blood 0.0.24 and set `VAMP_CLI` to an absolute path to the Vamp CLI
0.0.19 development executable. The first build needs the packages pinned
in the [app lock](package.lock) cached or available from their upstream
repositories. Start in the Web checkout and generate a fresh full-stack app
outside it.

```sh
export BLOOD_TOOLCHAIN=0.0.24 BLOOD_TOOLCHAIN_AUTO=0
WEB="$PWD"
WORK="$(mktemp -d)"
cd "$WORK"
"$VAMP_CLI" new newsroom --full-stack --no-wasm --no-seo --local "$WEB/framework/web" --json
cd "$WEB/examples/newsroom"
blood run tools/prepare.blood -- "$WORK/newsroom" "$WEB/extensions"
mkdir -p "$WORK/bundle/input"
cp fixtures/*.json "$WORK/bundle/input/"
cd "$WORK/newsroom"
blood build newsroom.reader.main --frozen --dev --opt 0 -o "$WORK/bundle/news"
cd "$WORK/bundle"
./news init
./news export first
./news serve
```

Read the port in the ready event and open
`http://127.0.0.1:PORT/en/science/`. The feed is at `/en/feed.json`.
The bundle runs without developer tools. Stop the origin with Ctrl+C.
Run `init` once against a new bundle. It creates a private working area,
imports two linked pages and loads an independent correction.

Use `./news export DIRECTORY` to create another read-only snapshot of the
approved edition. The destination must be new. Only the files in that
snapshot are public. Keep the executable, `private/` and `input/` outside
every public root. Previously distributed snapshots remain visible until
they are replaced. Immediate withdrawal is guaranteed only at the serving
origin.

## Follow the editorial trial

Run the [test](../../framework/test/newsroom_tests.blood) from `framework/`
with the same compiler and CLI environment.

```sh
blood test --frozen --engine native test/newsroom_tests.blood
```

1. [The opening page](fixtures/opening.json) identifies a section landing
   document and Alex Rivera’s byline. [The next page](fixtures/stories.json)
   attaches both stories to that author. The app reserves the CMS record
   ID `section` for the section page. It is never an item in the feed.
2. [The private correction](fixtures/correction.json) changes the count
   from twelve to twenty. The loopback fixture issues one short-lived
   editor session in `private/grant.json` at startup. The preview at
   `/editor/coral/2/` requires its session cookie and is private and
   non-storable. Approval requires the matching origin, form token,
   expected public revision, selected revision and exact draft digest.
   The trial rejects another revision and a repeated approval.
3. The single writer validates a complete candidate in a staging channel
   and atomically replaces `private/edition.json`. Only then does it
   invalidate the section, feed and changed story paths. The feed item
   ID survives the edit. The unaffected story keeps its validator.
4. The fixture supplies [the first withdrawal page](fixtures/interrupted.json)
   through `input/incoming.json` and submits the import form to
   `/editor/import/`. The incomplete batch is retained privately. The
   published cursor and every public byte stay unchanged. The next request
   supplies [only the missing page](fixtures/resumed.json). A reader holding
   the corrected story’s ETag then receives a 404. Subsequent exports omit
   the story, section link and feed item.

The review grant and local file transport are test adapters. Use the
application’s authenticated editor and a trusted CMS provider in a
deployment. The fixture has no live provider, distributed cache,
authoring UI or database migrations.

## Recipe inputs

The [preparation tool](tools/prepare.blood) vendors local 0.0.1 source
candidates for [CMS](../../extensions/vamp_cms/README.md) and
[Feeds](../../extensions/vamp_feeds/README.md) and installs the reviewed
lock in the generated app. CMS uses filesystem access. Feeds requires no
runtime grants. Both use the generated Web runtime. The app registers
the private review and import routes separately from the public
on-demand pages.

Edit [the origin](newsroom.blood.in) at `config/newsroom.blood`,
[the import and approval logic](review.blood.in) at
`app/data/review.blood`, and [the public projection](edition.blood.in)
at `app/pages/edition.blood`. The example fixes the section, editorial
grant and two publication timestamps to match its fixtures. Registration
as a public Vamp CLI recipe is separate.
