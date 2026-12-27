# Revalidate public reader responses

Journal returns an ETag on public HTML lists and details. Copy its exact quoted
value into `If-None-Match` on the next GET or HEAD. An unchanged representation
returns an empty 304 with the same ETag, Vary and Cache-Control headers. An edit,
different language or newly visible item can change the response. A withdrawn
record returns 404 even with `If-None-Match: *`. Reader responses use
`Cache-Control: no-cache` so browsers revalidate before reuse. Personalized
responses disable storage.

For another public controller, authorize, resolve publication and select the
final representation first. Pass its language and rendered HTML to
`vamp_web.PublicValidators.from_html`. Supply an optional timestamp only when it
tracks every change, including translations and layout. Journal omits it. Use
`last_modified()` for the corresponding header and `unchanged(tags, since, now)`
for GET and HEAD, where `tags` and `since` are the optional If-None-Match and
If-Modified-Since header values. The [HTTP validator rules](https://www.rfc-editor.org/rfc/rfc9110.html#section-13.1.2)
give entity tags priority. Keep representation headers on a 304 and remove the
body. Omit validators whenever the current representation cannot be established.
