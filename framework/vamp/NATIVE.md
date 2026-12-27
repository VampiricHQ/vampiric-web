# Read public records in a Blood UI window

A full-stack project owns one server policy, one JSON contract and separate HTML
and native views. The desktop client makes read-only HTTP requests to loopback.
The editor, migrations, database connection and credentials stay in the server.

## Start from a new full-stack project

Run these commands at the application root. Skip an existing scaffold or API.

```text
vamp generate scaffold Post title:str body:str published:bool
vamp generate api Post
vamp generate client desktop --dry-run --json
vamp generate client desktop
blood pkg lock
blood test --engine native shared/reader_tests.blood test/posts_api_tests.blood
vamp db prepare
vamp assets build
vamp server --port 3000
```

With multiple APIs, pass the resource explicitly, for example
`vamp generate client desktop Post`. The generator supports one client with a
single integer key and public `title` and `body` text fields. It requires
the shared package from a current full-stack template. API-only applications
keep their own public type. Preview `vamp destroy client Post --dry-run --json`
to check which files the inverse operation owns. Refresh the lock after removing
the workspace member.

## Run the client

Use the [Blood 0.0.24 UI prerequisites](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/ui/README.md#add-it-to-a-project).
On Linux use a graphical session, Clang 19 or newer, Vulkan, wgpu-native v29,
Wayland, XCB, xkbcommon, FreeType, HarfBuzz and Fontconfig. The compiler needs
the development headers and the linker needs the matching libraries.
Use a Clang installation under the SDK prefix when the compiler restricts
header reads to its toolchain directory. Keep host configuration outside the app.

The local Linux probe uses [wgpu-native v29.0.1.1](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1).
Point `BLOOD_CC` to Clang in the SDK's `bin/` directory. Its adjacent
`clang.cfg` sets `-DUI_LINUX_HAS_WGPU=1`, the SDK header path with `-isystem`,
the library path with `-L`, and that runtime path with `-Wl,-rpath`.
Use the matching Clang resource directory and a loader search path containing
`libwgpu_native.so`. A standard system installation can use the default compiler.

In a second terminal run `blood build --frozen vamp_desktop.main -o tmp/reader`.
Pass the server's actual port to `tmp/reader 3000`. Use Tab and Enter to
select a post, scroll the list, use Refresh to reload and Escape to close.
The client reads up to 50 posts and refreshes every 15 seconds while online.
A failed request clears the displayed rows and offers Retry. A new request or
window close cancels the old task. A late result cannot restore cleared data.

A newly generated policy hides all rows. Add a test for visibility on the list
and direct URL before changing the predicate in `app/models/post.blood`.
Use the local editor only in a disposable development project with the
`--editor` server option. A withdrawn post disappears on the next fetch.
The app stores no offline copy.

Generating the desktop client registers its resource in the display block of
`shared/public.blood`. Edit `displayable` outside that block to change the
HTML, public JSON and native readers together. The server checks only rows
already selected by its visibility policy and page window. Invalid data fails
the whole response with HTTP 500 and the native reader offers Retry. A missing
or withdrawn row still returns 404. Other resources keep their own rendering.
Earlier apps without the display block keep their original behavior.

## Find one change

| Responsibility | File |
| --- | --- |
| Visibility and database query | `app/models/post.blood` |
| Explicit projection and public HTTP service | `app/api/posts.blood` |
| JSON record | `shared/posts.blood` |
| Pure display validation | `shared/public.blood` |
| Loading, missing, retry, withdrawal and close | `shared/reader.blood` |
| Focused state tests | `shared/reader_tests.blood` |
| HTTP client | `clients/desktop/client.blood` |
| Desktop text and semantic theme roles | `clients/desktop/view.blood` |
| HTML rendering and browser styles | `app/views/posts.blood` and `app/assets/` |

The `vamp_public` package has no capabilities. The desktop package depends on
that package, HTTP and Blood UI. It cannot import the server model. Building
a server release stages the shared sources and client workspace metadata for
the frozen build. The release contains the server and its selected web assets.

In a disposable Post app, adding one derived body byte count took three
production files and one test. The formatting function went in
`shared/public.blood` and its two calls went in `app/views/posts.blood`
and `clients/desktop/view.blood`. The server projection and transport type
were unchanged. On the local Linux host, the focused UTF-8 fixture took
6.97 seconds in the Blood VM and checking those three files took 12.81 seconds.
These are single-run development timings under concurrent load.

## Verify locally

Run `tmp/reader --check 3000` for the list and post 1 probes. Run
`tmp/reader --window-test 3000` for a bounded native window walkthrough.
Use `blood test --engine native clients/desktop/view_tests.blood` to check
scroll movement, keyboard selection and cancellation with a long list.
The executable reports elapsed nanoseconds from starting the reader to
submitting the empty or detail view. A nonzero exit indicates a host, transport
or interaction failure.

From the framework workspace run
`blood test --engine native test/native_reader_tests.blood` to generate a fresh
application, test the dependency boundary and compare HTML and native HTTP
results for a draft, publication and withdrawal. Set `VAMP_NATIVE_WINDOW=1`
on a host with the required display and GPU to include three real windows.
The public window stays open during withdrawal. It polls every 200 ms in
`--follow-test` mode and exits successfully after clearing the detail.
The test removes its temporary application, lock, database and binaries.

### Local observations

On Linux x86-64 with Blood 0.0.24, a Wayland session, Vulkan and wgpu-native
v29.0.1.1, the generated development reader was 6,085,416 bytes. A fresh
window reached the empty view in 731 ms, the public detail in 527 ms and
the empty view after withdrawal in 466 ms. These are three separate launches
under concurrent load. Each measurement includes the local HTTP read.

The live test also withdrew the selected post through a separate editor
while the detail window stayed open. The reader cleared the detail, rejected
late data in the focused test and returned an empty list and 404 on a fresh
read. HTTP requests to the HTML routes agreed at all three stages. Browser
rendering and other desktop operating systems require separate verification.

See the [experimental mobile adapters](MOBILE.md) for shared lifecycle tests
and the outstanding platform launch requirements.
