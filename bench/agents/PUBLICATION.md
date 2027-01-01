# Keeping public links through a change in delivery

On December 31, 2026 two independent coding agents used the
[Field Notes guide](../../framework/APPLICATIONS.md#keep-the-archive-static-and-add-a-private-preview)
on Linux with Blood 0.0.30. These are agent trials on a shared machine.
There was no human trial and no comparable Blood Web run.

| Starting point | Elapsed | Source edits | Result |
| --- | ---: | ---: | --- |
| Files to live detail | 143 s through HTTP checks, 217 s total | 0 | Both bundles passed. The original instructions started with preview already present. |
| Live detail to files | 148 s including expiry | 0 | Both bundles passed. No retries or outside help. |

Both agents independently checked the same public article, a hidden draft
and the editor-only preview. Both found identical public HTML at the same
URL. The preview returned 404 anonymously and 200 with the correct grant.
Both outcomes were private and uncacheable. The reverse run also removed
the server and compared the static files directly. Its public directory
contained three HTML pages, one stylesheet and one graphic.

The forward agent corrected one timing command. An attempted standalone
CLI reproduction used 0.0.17. Locking, project discovery and an asset
check failed on three different project layouts. The Blood-only sample
commands passed. The first guide proved what the finished sample did but
did not explain how to add a preview to a public-only site.

## Repeat from a public-only project

The [revised procedure](../../framework/APPLICATIONS.md#add-the-preview-to-a-public-only-app)
uses the matching 0.0.18 development CLI. A separate implementation agent
rehearsed it with a clean starter, unchanged vendor packages, one workspace
manifest and seven public application sources. It passed on the first
attempt with no human intervention. Elapsed command times follow. Manual
edits and time reading instructions are excluded.

| Step | Seconds |
| --- | ---: |
| Generate the starter | 85.274 |
| Copy the public project and lock it | 3.503 |
| Seed the fictional database | 27.813 |
| Export before adding preview | 44.252 |
| Add preview sources | 0.036 |
| Build the static pair | 31.427 |
| Inspect, compare and request pages | 0.208 |
| Rebuild with live details | 6.484 |
| Inspect and verify files and responses | 0.299 |

Four files add the private path in the example. They are
`mixed.blood`, `mixed_main.blood`, `config/mixed.blood` and
`app/data/preview.blood`. One marker in the registration switches the
public detail owner. No change to the public query, view or framework
copy was needed. All five public files stayed byte-identical when the
private path was added. Switching to live left the archive, CSS and SVG
on disk. Both public articles still matched their original HTML, and a
wrong-record grant returned 404. Neither tree contained the draft,
session token or a private page.

The [independent evaluator](../../framework/test/publication_journey_tests.blood)
also covers scheduling, withdrawal, failed packaging, recovery and a
deliberate draft leak in both directions. Repeat from `framework/` with
`blood test --engine native test/publication_journey_tests.blood`.
The [paired framework benchmarks](../../BENCHMARKS.md#blood-web-comparison)
measure different work.
