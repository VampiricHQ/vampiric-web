# From a form to a reader page

## Design for the next change

An agent should be able to trace a failing request to a test and one editable rule. A visitor should be able to read the page as soon as the HTML arrives. The next builder should be able to change the rule without running the generator again.

Use the same test case for all three. Give a coding agent the draft bug. Inspect what the browser receives. Then give a different builder the job of scheduling a post for noon. If the list and direct link have separate clocks or separate rules, revisit the scaffold.

## Proposed workflow

This sketch uses [Vamp CLI](https://github.com/VampiricHQ/cli) to illustrate the [Web workflow](roadmap/CLI.md). To run the current example, use the [Blood instructions](README.md#run-it-in-blood).

```text
vamp new journal
cd journal
vamp generate scaffold Post title:str body:str published:bool=false
vamp db prepare
vamp context Post
vamp test test/posts_tests.blood
vamp server --editor
```

A generator can see that `published` is a Boolean. It cannot know what a reader should see. Generated readers start closed. The developer supplies the publication rule and action in the journal, then exercises the rule through both reader routes. See the [worked changes](roadmap/CONVENTIONS.md).

## What lands in the application

| Proposed path | What a developer edits |
| --- | --- |
| `database/changes/001_create_posts.blood` | An explicit table definition. Existing rows and new drafts start private. |
| `app/data/post.blood` | Title validation and the query for posts visible to readers. |
| `app/actions/posts.blood` | List from the shared query. Look up a single ID within that same query. |
| `app/pages/posts.blood` | Typed, escaped HTML for the list, post and form. |
| `config/routes.blood` | Reader routes. Keep the local editor separate. |
| `test/posts_tests.blood` | A fresh in-memory database per test. Assert status, links and response body. |

A first save with an empty title should preserve the body and show a useful error beside the field. A successful save should survive a restart. Only an explicit publish action changes visibility.

## What would change our minds?

- Rename `title` to `headline`. If a stale template reference fails only at runtime, reconsider how we generate views.
- Build a second resource with a different publication rule. If it requires editing the generator, move the rule into the app.
- Ask a Rails developer to fix the broken direct link. Record the first confusing step, files touched and time to a green test. Compare with the plain Blood example.

Build the journal by hand first. Run the [parallel worker experiment](roadmap/04-server.md#s01-prove-the-worker-pool-runs) alongside it. The [roadmap](ROADMAP.md) adds live updates after the working HTTP app, with jobs, accounts, storage and release tooling in later tasks.

## Naming

Vampiric Web is the framework. Use `vamp` for every command, generator and build. The proposed Blood library is `vamp_web`. Check distribution names before releasing a package.
