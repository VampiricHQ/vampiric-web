# Send an article before related stories are ready

The [loopback example](../probes/http_bench/stream_page.blood) opts a single
public detail route into ordered HTTP/1.1 streaming. The usual buffered
response stays the default. The probe's gate and metrics are test controls.
They are absent from Night Journal and generated applications.

## Wire one route

1. Resolve access and status before rendering. Ask `page_stream_head` whether
   to stream. Use the ordinary buffered action on `.None`, including for
   HEAD, non-200 responses, range or conditional reads and any response that
   requires a validator computed over the complete body.
2. Build the initial article with typed HTML and call `vamp_web.stream_page`.
   It uses the regular `page_layout`, including the chosen head, stylesheet,
   language and visit revision. Handle a layout or size failure here while
   a normal error status is still possible.
3. Provide one `vamp_server.PageStreams.Local(handle, max_pages)` per reactor.
   Admit the page with `PageStreams.start(meta.conn_id, move page)`, then
   enqueue a bounded job with that same generational connection ID. If the
   queue refuses the job, cancel its slot before returning 503.
4. Return `http.Outcome.Pull`. In `http.Exchange.pull`, check the flight
   against the owning connection and call `PageStreams.pull`. In
   `on_close`, always call `PageStreams.cancel`. The pull transport closes
   the connection at the end of the document.
5. Let a single worker produce complete typed sections in order. Check
   `PageStreams.state` between bounded operations. Pause on `.Busy`, stop on
   `.Closed` and call `append` on `.Ready`. Give the job a deadline and make
   any external work cancellable. Finish with `finish(id, false)`, or
   `finish(id, true)` after an error or deadline. The latter emits the
   pre-escaped fallback and closes the document. The committed status stays
   unchanged. Both append and finish wake the reactor.

The [page queue](../web/stream_page.blood) holds one section per connection
and reserves room for a safe ending. The limit defaults to 65,536 bytes
and can be lowered. Each pull transfers at most 16,384 bytes. The producer
must also bound the work and memory used to construct each section.
`PageStreams.counts().peak_bytes` reports the largest individual page queue.
Transport buffers and worker allocations are separate.

## Reproduce the proof

From `framework/` with Blood 0.0.24, run

```sh
blood test web/stream_page_tests.blood server/stream_page_tests.blood
BLOOD_NO_VERDICT_CACHE=1 blood test --engine native --show-output test/stream_page_tests.blood
```

The [independent test](../test/stream_page_tests.blood) waits for the client
to receive the complete article, issues a second request and only then
releases the related stories. The final HTML must equal the buffered
response byte for byte. It also checks refused admission, a hidden record,
HEAD, conditional reads, layout failure, a failed or timed-out section,
disconnect, a throttled reader and shutdown.

On Linux x86-64, one direct loopback run received the first 518 bytes
through the article in 116,159 ns. With an unread response of more than
8 MiB, the peak application queue was 32,807 bytes. There were zero active
pages and zero outstanding producers after completion. These are observations
from one correctness run. Browser paint, reverse-proxy buffering and
comparative performance remain unmeasured.
