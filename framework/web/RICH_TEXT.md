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

The CLI creates `app/data/post_body.blood`,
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
* Version one accepts at most 64 blocks, 128 total spans and 64 KiB of
  encoded JSON. Span kinds are `text`, `emphasis`, `strong`, `link` and
  `attachment`. Links are local absolute paths or HTTPS URLs with plain
  ASCII hosts. Literal text is escaped. There is no HTML import or raw
  markup node.

### Block styles

Each entry in `RichDocument.paragraphs` has a `spans` array and an optional
`block` string. An ordinary paragraph uses `""`. Encoding omits that key,
so earlier version-one documents keep their original representation.

| `block` | HTML |
| --- | --- |
| `""` | `<p>` |
| `h2`, `h3` | `<h2>`, `<h3>` |
| `quote` | `<blockquote>` |
| `bullet` | One `<li>` in a `<ul>` |
| `number` | One `<li>` in an `<ol>` |

Adjacent items of the same kind share a list. A different block ends
the list. Plain text joins blocks with a newline and adds no markers.
For example, this document renders a heading followed by a two-item list.

```blood
let doc = vamp_web.RichDocument { paragraphs: [
    .{ block: "h2", spans: [.{ text: "Trail conditions" }] },
    .{ block: "bullet", spans: [.{ kind: "strong", text: "Carry water" }] },
    .{ block: "bullet", spans: [.{ text: "Keep to the path" }] },
] }
let view = vamp_web.render_rich_text(doc, [])?
```

For a custom inline renderer, pass `vamp_web.render_rich_blocks(doc, contents)`
one typed `html.Html` fragment per block in document order. It validates
the document and the fragment count, then applies the same wrappers and
list grouping. The inline renderer must escape text, validate its links
and recheck attachment access before building those fragments.

## Edit without scripts

Render `post_body_form(doc)` inside an authenticated form. The fallback
textarea requires an explicit conversion checkbox before removing any
existing formatting or attachment links. For the structured editor, call
`post_body_form(doc, true)`. Select a block style, choose a style for each
part and enter its text, optional URL or attachment ID. **Move block**
moves the entire block, including every part and its style. Use a save
button for persistence and re-render intermediate edits when the submit
action changes the document structure.

For custom forms, `vamp_web.rich_inputs(doc, "body", true)` returns the
usual span controls first, then `body_0_block`, `body_1_block` and so on.
The default includes these extra controls only if a block has a style.
Submit every block control exactly once, or omit them all to retain
existing styles. `vamp_web.valid_rich_block(value)` checks a style when
recovering a submitted draft. Send one `body_action` such as `up_1` or `down_0` to
move a block by one place. Indices start at zero. Plain conversion
requires confirmation even for a heading with just one text span.

After validating CSRF, the submitted revision and ownership, call
`edit_post_body(doc, pairs, enhanced)` with just that field's controls.
Reject invalid controls and oversized requests. Keep the editable
structured version when validation fails. The outer request body limit
also applies to URL-encoded form input, which can be larger than the
stored JSON. If the additional controls would exceed that limit for an
older document, the editor keeps the original controls available.
Shorten the text and save to make room for block styles.

### Apply a selection to a structured part

The [WebKitGTK trial](../../tools/webkit/README.md#edit-a-structured-document)
adds keyboard shortcuts to one form. Include
`vamp_web.rich_shortcuts(doc, "body")` once alongside
`vamp_web.rich_form(doc, "body", true)`. The shortcut help and destination
field stay hidden until the host finds selection and submission support.
Large documents keep the ordinary controls when space is tight.

| Command in a text part | Result |
| --- | --- |
| Ctrl+I | Emphasize the selected text. |
| Ctrl+K | Link the selection to the destination entered above the editor. |
| Ctrl+Shift+L or Ctrl+Shift+N | Make the block a bulleted or numbered item. |
| Ctrl+Z | Restore the previous command's draft when it is still current. |

After checking the session, CSRF token, ownership and request size, split
the controls by name. Decode all `body_*` fields with `edit_rich_text`.
Pass just the five `doc_*` fields to `rich_shortcut`. A normal submit
returns `.None`. Apply a returned `(selection, command)` with
`rich_command(draft, "body", selection, command)`. The
[textarea offsets](https://html.spec.whatwg.org/multipage/form-control-infrastructure.html#textFieldSelection)
count UTF-16 units. The server rejects a range inside a surrogate pair,
across fields or through an attachment. Text pasted into a textarea stays
literal. HTML import and nested inline styles remain unavailable.

Keep undo state on the server, scoped to the editor, document and current
draft. Pass a previous document to `rich_shortcut` only when the submitted
draft still matches the result of the last command. The fixture keeps
one previous command. Handle `RichIssue.Conflict` without silently
discarding a user's work. On a stale save, display the latest authorized
version alongside the submitted draft. Supply the name of the textarea
as the optional fourth argument to `rich_form` to restore focus. Require
an explicit review before submitting against the new revision. Repeat
attachment checks on both save and render.

### Exercise a generated editor

The generated helper accepts the same name and value pairs as the browser.
Try this in a test in the app that generated `Post.body`. The heading
starts between two list items. Moving it up joins them into one list
and keeps the first item's bold style.

```blood
test "moving a heading brings two list items together" {
    let doc = vamp_web.RichDocument { paragraphs: [
        .{ block: "bullet", spans: [.{ kind: "strong", text: "Read <first>" }] },
        .{ block: "h2", spans: [.{ text: "Rivers" }] },
        .{ block: "bullet", spans: [.{ text: "Explore" }] },
    ] }
    let fields = vamp_web.rich_inputs(doc, "body", true)?
    fields.push(("body_action", "up_1"))
    let result = edit_post_body(doc, fields, true)?
    let view = vamp_web.render_rich_text(result, [])?
    assert view.markup.as_str() == "<h2>Rivers</h2><ul><li><strong>Read &lt;first&gt;</strong></li><li>Explore</li></ul>"
    assert view.plain == "Rivers\nRead <first>\nExplore"
    assert (try edit_post_body(result, [("body", view.plain.clone())])) is .Err(.Conversion)
}
```

Upgrade strict document readers before enabling the new controls. A
version-one reader that rejects unknown keys or span kinds may reject a
styled document. Clients that only display text can use the plain
projection from a current renderer.
