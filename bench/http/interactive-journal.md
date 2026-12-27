# One generated Journal, three browser modes

On December 27, 2026, two live readers both showed a publication within
**81.2 ms** and cleared a withdrawal within **83.1 ms**. Neither needed
someone to click Refresh. In the other modes the driver explicitly
reloaded both readers as soon as the editor confirmed the change.
Plain HTML was faster than either enhanced mode for that scripted task.
The optional client remains opt-in.

## Reproduce the run

Use Linux x86-64, Blood 0.0.24, the [WebKitGTK setup](../../tools/webkit/README.md)
and [Wasm tools](../../framework/probes/wasm/README.md). This sample used
WebKitGTK 2.54.3 and WebKitWebDriver 2.54.5 with a private Xvfb display.
To include the separate Chromium run, use matching Chromium and
ChromeDriver 159.0.8154.112 on PATH. From `framework/`, run

```sh
VAMP_TEST_WEBKIT=1 VAMP_TEST_WASM=1 VAMP_TEST_SYSTEM=1 \
  xvfb-run -a dbus-run-session -- blood test --engine native --show-output \
  test/browser/interactive_journal_tests.blood test/browser/interactive_metrics_tests.blood \
  test/browser/visit_order_tests.blood
```

The [Blood test](../../framework/test/browser/interactive_journal_tests.blood)
generates a [disposable app](../../framework/test/fixtures/interactive/README.md),
builds its assets and runs one development executable with two workers,
eight in-flight requests allowed and a fresh SQLite database for each
mode. Each run starts three fresh WebKit sessions. The first edits a Post.
The other two read the list and the detail.

1. **Plain HTML** uses the same pages and no WebKit extension.
2. **Visits** enables reader navigation, in-place edits and title feedback.
3. **Live** also enables SSE. Every publication and withdrawal must
   converge without a navigation in either reader.

All modes sent exactly four POSTs after seeding. A rejected title focused
the invalid field, described its error and preserved the body. Pressing
Enter saved the correction as a draft. Publish exposed it, Back returned
to the list and the reopened editor withdrew it. The database recorded
three updates and one final private row. Both readers matched fresh
GETs. The [reordered visit](../../framework/test/browser/interactive_order_tests.blood),
[reconnect](../../framework/test/browser/interactive_recovery_tests.blood)
and [asset failure](../../framework/test/browser/interactive_fallback_tests.blood)
checks use separate databases outside the measurements.

## Measurements

These [WebKit samples](interactive-journal.jsonl) are one local run per mode.
The build and browser startup are outside the timings. Other work ran
on the machine. These observations include driver overhead and polling.
They measure time to find the expected text, without measuring paint.

| Milliseconds | Plain HTML | Visits | Live |
| --- | ---: | ---: | ---: |
| Migrate and start listener | 13.7 | 14.4 | 13.7 |
| Cold list visible | 34.2 | 38.5 | 42.6 |
| Warm list visible | 11.2 | 14.8 | 15.9 |
| Blank title to hint | No local hint | 90.2 | 125.8 |
| Publish to both readers | 69.2 | 123.8 | 81.2 |
| Withdraw to both readers | 63.9 | 95.1 | 83.1 |
| Server CPU for the sequence | 35.7 | 40.8 | 50.7 |

The author visited the same seeded list twice. The HTML body was
**1,024 bytes** on both visits in plain and visits modes and **1,057
bytes** in live mode. These sizes come from an independent GET of the
same list. The stylesheet was **30,447 bytes**. The two enhanced modes
loaded **16,168 bytes** of Wasm on first edit. Neither list requested the
module. File sizes exclude transport headers. The [Chromium
check](interactive-chromium.json) separately observed a published detail
of 1,178 HTML bytes and 1,443 transfer bytes on each visit.

| Observed requests | Plain HTML | Visits | Live |
| --- | ---: | ---: | ---: |
| Cold list | 2 | 2 | 4 |
| Warm list | 1 | 1 | 3 |
| Open both readers | 4 | 4 | 8 |
| Detail and edit | 2 | 3 | 5 |
| Type | 0 | 0 | 0 |
| Reject | 1 | 1 | 1 |
| Correct | 4 | 4 | 6 |
| Publish | 4 | 4 | 6 |
| Back | 1 | 1 | 3 |
| Reopen | 2 | 2 | 4 |
| Withdraw | 4 | 4 | 6 |

The [recorder](../../framework/test/browser/interactive_metrics_tests.blood)
counts completed requests between tagged health checks. It counts each
SSE connection once and excludes events, probes and independent GETs.
Background revalidation can cross a measurement boundary. CPU sums
Linux scheduler running time across the server threads from the first
list visit through withdrawal. It includes logging, checkpoints and
verification reads within that interval. It excludes WebKit, WebDriver,
compilation and the test process. Do not compare this sequence with
the steady-state HTTP throughput sweep.
