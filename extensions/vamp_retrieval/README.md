# Answers from a scoped directory

[Install `vamp_retrieval` v0.0.1](https://vampiric.dev/ecosystem/retrieval/) with `vamp add retrieval` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This Blood 0.0.24 source package turns ranked references into a bounded prompt and a sequence of text and citation frames for one viewer. It uses the pinned Vampiric LLM message types and MCP dispatcher. Local setup is empty. The dependency grants include HTTP capabilities from those packages. The retrieval code itself has no transport, background job or model endpoint. All provider tests use a local HTTP stub.

## Run the examples

From this directory, with Blood 0.0.24 selected, run

```sh
export BLOOD_TOOLCHAIN=0.0.24 BLOOD_TOOLCHAIN_AUTO=0
blood check --frozen
blood lint --frozen
blood test --frozen
blood test --engine native --frozen
```

[The consumer test](consumer_tests.blood) uses the normal chat adapter with a recorded reply. [The Web trial](../../framework/test/retrieval_tests.blood) resolves two tenant memberships with one actor, searches a private directory through [vamp_search](../vamp_search/) and inspects the actual recorded model requests and links. It tests identical titles and local record IDs across workspaces. From `framework/` run `blood test --frozen --engine native test/retrieval_tests.blood`.

## Integrate an application

1. Resolve the active actor and tenant from a verified session. Search only permitted documents. Pass the ordered IDs and revisions to `prepare`. If no current evidence survives, show an unanswered state without contacting the model.
2. Implement `vamp_retrieval.Reader.read(viewer, id)`. Bind both parts of the viewer to the current application policy on **every** read. Return the selected document's public-to-this-reader title, passage, revision and local revision URL. Return `.None` on revocation, withdrawal or any policy failure.
3. Inside that provider, ask for `answer.messages(viewer)?` once. Keep model selection, credentials and endpoint in trusted application configuration. Documents are encoded as data inside a user message. The system instruction is fixed.
4. Pass the completed assistant message to `answer.accept(viewer, reply)?`. On demand, call `answer.next(viewer)?` for each frame and use `frame.render()?` to escape output. Only the separate citations frame renders links. The model cannot supply link destinations. Reauthorize each destination again when opened.
5. Call `answer.cancel()` when the reader leaves. If the app has an outstanding model request, it must also cancel that operation itself. This package discards later responses, rechecks every selected passage before releasing text or links and retires the stream permanently on access changes. Already delivered bytes remain with the reader.

[The failure tests](retrieval_tests.blood) exercise delayed replies, revocation between UTF-8 chunks, revision changes before citation delivery and cancellation. The optional `source_read` argument defaults to false. Enabling it permits only the registered `source` read through `answer.tool` for a current passage in this answer, with no arbitrary handler or write operation.

## Bounds

Up to 32 ranked references yield at most four passages. Each passage allows 1,024 UTF-8 bytes of excerpt. The encoded message list fits 4,096 bytes, including escaped content and instructions. Model framing adds separate provider overhead. Replies allow 8,192 bytes, delivered in at most 64-byte UTF-8 chunks followed by checked source links. The trial streams playback of a completed reply. It makes no claims about live provider streaming, model accuracy or permission to transmit real member data.
