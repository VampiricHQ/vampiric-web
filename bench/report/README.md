# Watch an agent fix a draft leak

Run the following from this directory with Blood 0.0.30.

```sh
blood check
blood lint
blood test
blood run
```

Open `tmp/index.html` directly from disk. The page works without scripts or a server.
Its links to local evidence use this checkout's layout. Select the brief to copy it.
From the framework workspace, with Chromium and its matching ChromeDriver on PATH,
run the independent browser check after the export.

```sh
VAMP_TEST_REPORT=1 blood test --engine native test/browser/report_tests.blood
```

The report is an exercise. No paid model, ordinary vs focused benchmark or
ranked result is implied. The [size measurements](../agents/observations/guide-scale.json)
came from one scale run. They count returned bytes. The scheduling follow-up
comes from a separate [maintainer handoff](../../roadmap/10-proof.md).
See [the full method](../agents/README.md) for live trial controls, the four
independent regressions and the pinned starter.

## Review before exporting

- [ ] Read [the public fixture](fixtures/draft.json). Limit the brief to the public task.
      Exclude transcripts, access details, private paths, held-out assertions and
      anything that could identify a participant. Escaping protects HTML syntax.
      It cannot identify confidential prose.
- [ ] Keep the exact starter revision, the same task and equal conditions. Leave both
      workflow fields null if only the demonstration is available. Never import the
      scoring harness's synthetic attempts as measured data.
- [ ] A reviewed pair uses the fields in [Trial](export.blood). Record one aggregate
      per condition. Include every failure and retry, the exact model, machine, effort,
      time limit and token budget. Check every total against the reviewed source.
      Use null for unavailable usage. Suppress comparison if any control differs.
- [ ] Check the revision and all three evidence links offline. Tab through the three
      anchors and open the noon follow-up with Return. Check mobile width, zoom and
      focus visibility. Replay in a new directory and remove only that directory afterward.
- [ ] Compare scale values with the observation file whenever updating the walkthrough.
      Review the HTML as a public artifact before sharing it. The exporter writes only
      the ignored local output. Remove that file when finished.
