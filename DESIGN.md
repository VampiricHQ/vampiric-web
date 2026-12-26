# From a form to a reader page

## Design for the next change

An agent should be able to trace a failing request to a test and one editable rule. A visitor should be able to read the page as soon as the HTML arrives. The next builder should be able to change the rule without running the generator again.

Use the same test case for all three. Give a coding agent the draft bug. Inspect what the browser receives. Then give a different builder the job of scheduling a post for noon. If the list and direct link have separate clocks or separate rules, revisit the scaffold.

## Proposed workflow

The following is a design sketch. Only `blood test` exists today. The command name is provisional.

```text
vampiric new journal
cd journal
vampiric generate scaffold Post title:str body:str published:bool=false
vampiric db migrate
vampiric server
blood test
```

A generator can see that `published` is a Boolean. It cannot know what a reader should see. We want a developer to write that decision in one place and exercise it through both reader routes.

## What lands in the application

| Proposed path | What a developer edits |
| --- | --- |
| `db/migrate/001_create_posts.blood` | An explicit table definition. Existing rows and new drafts start private. |
| `app/models/post.blood` | Title validation and the query for posts visible to readers. |
| `app/controllers/posts.blood` | List from the shared query. Look up a single ID within that same query. |
| `app/views/posts.blood` | Typed, escaped HTML for the list, post and form. |
| `config/routes.blood` | Reader routes. Keep the local editor separate. |
| `test/posts.blood` | A fresh in-memory database per test. Assert status, links and response body. |

A first save with an empty title should preserve the body and show a useful error beside the field. A successful save should survive a restart. Only an explicit publish action changes visibility.

## What would change our minds?

- Rename `title` to `headline`. If a stale template reference fails only at runtime, reconsider how we generate views.
- Build a second resource with a different publication rule. If it requires editing the generator, move the rule into the app.
- Ask a Rails developer to fix the broken direct link. Record the first confusing step, files touched and time to a green test. Compare with the plain Blood example.

Keep queues, accounts, live updates, deployment tooling and a general-purpose ORM out of the first experiment.

## Naming

Vampiric Web is a working name for this framework. A separate [workflow engine](https://github.com/jessejamesrich/vampiric) already uses the Blood package name `vampiric`. Check available names before distributing a CLI or package.
