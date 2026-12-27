---
name: vamp-maintainer
description: Find and fix a failing route, editor form or model rule in a Vampiric application using the installed vamp CLI and Blood tests.
---

# Fix a Vampiric application

Read the app's AGENTS.md. For a URL start with `vamp context --route 'GET /posts/42' --json`.
For a known model use `vamp context Post --json`. Follow the returned source and test paths.
Use `vamp docs --search TERM` or the optional local documentation tool for a missing convention.

Make the reported test fail first. For reader changes check the list and a direct URL.
A hidden record must look missing. For a form check rejected input and stored values.
Edit the shared rule at its declaration. Preview a generator before applying it.
Review `data.app_edits` separately from changes the CLI will make.

Run the focused test and the app's required checks. Return changed paths, observed results
and any unverified behavior. Leave request bodies, database rows and secrets out of reports.
