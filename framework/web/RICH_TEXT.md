# Structured rich text

A generated field leaves existing plain text columns untouched. In an app
with a single-ID `Post` model and no `body` field, run these commands.

```sh
vamp generate storage
vamp generate rich_text Post body --dry-run --json
vamp generate rich_text Post body
vamp db migrate
vamp test test/post_body_rich_text_tests.blood
```

The CLI creates `app/models/post_body.blood`,
`app/helpers/post_body.blood` and a focused test. Additional fields share
a separate document table. Identify a receipt by model and field, for
example `vamp destroy rich_text Post body --dry-run`. A pending migration
cannot be removed while another field depends on it.

## Store and render

* Load a policy-scoped typed record and its trusted owner. Never accept an
  owner ID from a submitted form. Keep document writes and record changes
  in the same database transaction. On deletion also remove that record's
  documents within the same transaction, before its ID can be reused.
* Use `read_post_body(row, owner, handle)` to load the saved revision and
  structured document. Use `save_post_body(tx, row, owner, handle, revision, doc)`
  with zero to create and the current revision to update. A stale revision
  returns `RichIssue.Conflict`. Authorize every read, write and referenced
  attachment through the current session and policy providers.
* Use `render_post_body(row, owner, handle)` for a private response. Its
  `markup` and `plain` alternatives redact revoked attachment references.
  The download route checks access again. Do not cache a private render
  as a public fragment.
* Version one accepts at most 64 paragraphs, 128 total spans and 64 KiB of
  encoded JSON. Spans are text, emphasis, links or private attachment IDs.
  Links are local absolute paths or HTTPS URLs with plain ASCII hosts.
  Literal text is escaped. There is no HTML import or raw markup node.

## Edit without scripts

Render `post_body_form(doc)` inside an authenticated form. The fallback
textarea requires an explicit conversion checkbox before removing any
existing formatting or attachment links. For the structured editor, call
`post_body_form(doc, true)`. Each part has a style, text, optional URL and
optional attachment ID. The server handles adding and removing parts and
paragraphs. Use a save button for persistence and re-render intermediate
edits when the submit action changes the document structure.

After validating CSRF, the submitted revision and ownership, call
`edit_post_body(doc, pairs, enhanced)` with just that field's controls.
Reject invalid controls and oversized requests. Keep the editable
structured version when validation fails. The outer request body limit
also applies to URL-encoded form input, which can be larger than the
stored JSON.
