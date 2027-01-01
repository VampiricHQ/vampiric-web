# A fresh maintainer fixes the direct draft link

A separate coding agent received a temporary application and a short issue.
A saved draft was hidden from the list and readable through its direct URL.
The agent had no prior chat, implementation roadmap or reference patch.
It could use the app files, Blood 0.0.30, bgrep and the installed CLI.
This is one usability trial. It supplies no comparative model or token score.

## Reproduce the fault

1. In a new app run `vamp generate scaffold Post title:str body:str published:bool=false`.
2. Set the reader predicate to `sql"published = 1"`. In `posts_show`, replace
   the call to the reader query with `post_for_editor(id)?`. Keep the list intact.
3. Start the agent with the issue, the local app guide, `vamp context Post --json`
   and `vamp docs scaffold`. Withhold this file. Ask it to demonstrate both paths
   for drafts and published posts. Record commands, files and missing information.
4. Check the same URLs from an independent test. Remove the disposable app.

## Observations

The brief included a 23-line, 1,304-byte guide, 1,284 bytes of resource
JSON and a 284-byte scaffold answer. These are bytes before the first edit.
They exclude subsequent tool responses. The agent also read the generated
skill, model, controller, view, test, route registry and resource route file.
It checked callers with bgrep and queried Blood's symbol help.

The focused test first failed. The agent added assertions for a published
neighbor, corrected the detail controller to call the reader query and mapped
an empty result to a missing record. The two focused tests then passed.
Both the CLI and direct Blood checks, lint and five app tests passed.
Only the controller and request test changed during the repair.

The trial exposed two gaps.

- The initial diagnostic named the failed test. The agent needed a second
  run with Blood to see the 200 versus 404. The scaffold now uses the
  structured HTTP assertion. The [regression test](../../scaffold_smoke_tests.blood)
  recreates the mistake and requires a route, expected and actual statuses,
  plus the next command.
- The original context pointed to the route registry. The CLI now checks
  the declarations in `config/routes/posts.blood` and reports that file.
  [Context tests](https://github.com/VampiricHQ/cli/blob/main/context_tests.blood) cover a renamed
  handler and a deleted view. The trial predates that change.

Do not extend these observations to a smaller model, a different task or a
token savings estimate. Use the matched trials in T03 for those questions.
