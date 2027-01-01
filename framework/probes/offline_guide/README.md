# Public field guide

The [loopback server](../http_bench/guide.blood) mounts a two-page
edition at `/field/`. [SiteMount.guide](../../web/publishing.blood)
derives the manifest identity, launch URL, scope, icon paths and reading
list from the same directory mount. Only public GET responses with
status 200 and an explicit public cache decision can enter the list.
The fixture excludes a preview, an authenticated route, a submission
and an online-only page.

The [Blood reader](main.blood) uses the pinned DOM host's ordinary
fetch and local storage commands. One origin-local value contains the
edition date, mounted paths, public text, any captioned JPEG and a
digest of the complete list. An invalid date, incomplete response,
changed digest, duplicate path or path outside the mount cannot replace
the current edition. The digest checks completeness. It does not
authenticate data from another origin.

Use a later date for every change. The reader checks the stored edition
again after fetching an update. If another tab already saved a newer
edition it keeps that copy. A changed edition with the same date is also
refused. The reader reads back its write to detect storage errors.
Local storage has no atomic compare-and-swap operation. Two tabs writing
between those checks can still race.

The publication helper accepts up to 64 articles and 65,536 encoded
bytes, including inline photographs. This reader expects two entries
in order, the home page followed by `pine/`. For larger editions it
keeps the pending frame while the host grows its 4 KiB output buffer.
The publication helper checks the JPEG container. The illustrated reader
requires one captioned photograph on the home entry and decodes it with
Blood’s image package before saving or restoring the edition. It limits
the image to 262,144 pixels and 1,024 chunks and shows it across both
cards. Treat
all saved text as public and potentially stale. Store no accounts,
session data, mutation queues or preview grants. A fresh request to
the server can always serve the ordinary HTML without a running module.

## Reproduce

Use Blood 0.0.30, matching Chromium and ChromeDriver binaries and the
[pinned DOM host checkout](../../web/ISLANDS.md#build-the-island-examples)
in `VAMP_BLOOD_WEB`. From `framework/`, run

```sh
blood test --frozen --engine native web/publishing_tests.blood
BLOOD_NO_VERDICT_CACHE=1 blood test --frozen --engine native --show-output test/browser/offline_guide_tests.blood
```

The [browser probe](../../test/browser/offline_guide_tests.blood) uses
a disposable profile. It checks installation, service worker registration
and Cache Storage separately. It also tests offline use while open,
shuts down the browser and server, then starts a new browser with the
same profile. On reconnection it serves a truncated JSON document with
HTTP 200, retries with the complete document and explicitly clears local
storage and the HTTP cache to test online recovery. This simulates an
incomplete edition. It does not drop a connection in mid-transfer.
The probe also writes a newer edition through the browser storage API
and checks that an outdated server response cannot displace it.

## Local browser result

On Linux, Chromium 159 with ChromeDriver and the
[PWA automation switch](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/chrome/common/chrome_switches.h)
reported no installability errors. The test installed a standalone app,
closed the browser and launched the installed entry in a fresh process.
With the server stopped, the reader displayed the saved date and the
pine entry. Wetlands showed an explicit offline miss. A truncated
second edition left the old one intact. A full retry replaced it.

The unmodified Blood Web host exposes neither service worker
registration nor Cache Storage commands. Chromium reported zero
storage usage for both and an empty cache list. The probe intercepts
links inside the open reader. It cannot intercept arbitrary requests.
Offline launch depends on Chromium keeping fresh copies of the public
HTML, DOM host and Wasm in its HTTP cache for up to one hour. Connect
again after expiry or eviction. Other browsers, platforms and offline
launch after eviction remain unverified.
