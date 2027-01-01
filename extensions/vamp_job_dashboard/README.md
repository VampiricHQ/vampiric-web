# Review a failed job in a private operator view

[Install `vamp_job_dashboard` v0.0.1](https://vampiric.dev/ecosystem/job_dashboard/) with `vamp add job_dashboard` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This Blood package uses the pinned `vamp_admin` renderer. It
registers no routes. The default `Queue.Closed` binding refuses every read
and retry. The [consumer](../../framework/test/fixtures/job_dashboard/consumer_tests.blood.in)
shows a private GET and POST under an application-owned route. It works
without an exporter or an external collector.

1. Apply the [queue control migration](../../framework/web/JOBS.md#queue-control)
   and `vamp_server.job_trace_schema()`. Use `enqueue_traced` to link each
   job to its originating request. Missing links remain invisible.
2. Verify the current session. Scope `Queue.inspect` to an authorized queue,
   the request ID, the job ID and a parked, uncancelled job. Display the
   current attempt count, prior manual retry count and aggregate queue state.
   Omit input, exception text, lease tokens and application record IDs.
3. Render `preview(request, job, form_token)` on the private URL. Always
   return `Cache-Control: private, no-store`, including on denial. The form
   submits to the same URL. A GET never changes queue state.
4. Verify the POST's session, origin, CSRF token and exact form fields.
   Recheck current operator access. Pass the submitted revision to
   `confirm`, and implement `Queue.retry` with
   `vamp_server.retry_reviewed_job`. The server checks the prior manual retry
   count while holding the queue lock and audits the authenticated operator
   in the same transaction. Retain those audit rows while retry is possible.
   An old revision cannot authorize a second retry after another failure.

The view reports the current delivery cycle. It does not reconstruct
individual attempts from a private log. An accepted retry returns the job
to the same queue and resets the attempt counter. Handlers must still be
safe on repeated delivery.

Run `blood check --frozen`, `blood lint --frozen` and `blood test --frozen
--engine native` here. In `framework/`, `blood test --engine native
test/operations_tests.blood` builds the isolated Web consumer.
