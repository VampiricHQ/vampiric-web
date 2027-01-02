![Vampiric Web. The agentic-first web framework. An open-source experiment in Blood.](https://raw.githubusercontent.com/VampiricHQ/vampiric.dev/main/brand/previews/project.png)

# Vampiric Web

**The agentic-first web framework.**

Vampiric Web is an open-source web framework written in [Blood](https://blood-lang.org/). Start with [Night Journal](framework/journal/) to see how a single publishing rule can protect both a post list and a detail page.

> [!WARNING]
> **Vampiric Web is in alpha. Expect breaking changes, even between patch releases.**
> Version 0.0.8 changes the layout of generated apps. Upgrading the CLI leaves existing files and generator receipts in place. Back up your app and databases, generate a fresh project in another directory and port your application code and tests. Keep the new workspace and generator receipts. See the [project guide](https://vampiric.dev/docs/structure/).

| What you want to find | Where to look in 0.0.8 | Previous location |
| --- | --- | --- |
| Who can perform an action | `app/permissions/`, `test/permissions/` | `app/policies/`, `test/policies/` |
| How the browser responds to input | `app/interactions/`, `config/interactions.blood` | `app/behaviors/`, `config/behaviors.blood` |
| Example records for tests | `test/sample_data/` | `test/fixtures/` |
| Changes to tables and columns | `database/changes/`, `database/migrations.blood` | `db/migrate/`, `db/migrations.blood` |
| Starting records and the schema snapshot | `database/starting_data.blood`, `database/schema.json` | `db/seeds.blood`, `db/schema.json` |
| Web and Server source managed by Vamp | `framework/vamp_web/`, `framework/vamp_server/` | `vendor/vamp_web/`, `vendor/vamp_server/` |
| New local development databases | `storage/databases/` | `tmp/` |

Vamp continues to use existing development databases in `tmp/`. Check that folder before deleting temporary files. Test databases still use `tmp/`.

Routes in `config/routes.blood` connect URLs to actions in `app/actions/`. An action can return HTML from `app/pages/` or JSON. Both can use the same rules in `app/data/`.

[Website](https://vampiric.dev/) · [Documentation](https://vampiric.dev/docs/) · [Install Vamp CLI](https://vampiric.dev/cli/#install) · [Try Night Journal](https://vampiric.dev/demo/) · [Website source](https://github.com/VampiricHQ/vampiric.dev/tree/main/site)

[Vampiric Web 0.0.26](https://github.com/VampiricHQ/web/releases/tag/v0.0.26) supports [mixed static and server releases](framework/APPLICATIONS.md#keep-the-archive-static-and-add-a-private-preview), [optional Wasm islands](framework/web/ISLANDS.md) and [gzip negotiation](framework/server/ENCODING.md). See the [roadmap](ROADMAP.md#work-remaining) for verified scope and the [Blood Web comparison](BENCHMARKS.md#blood-web-comparison) for paired measurements. [Subscriptions, SQLite sync and mobile delivery](roadmap/12-connected-apps.md) remain experimental. Blood itself is [early pre-alpha](https://github.com/anomalyco/blood/tree/v0.0.30). Use fictional data locally and keep the [recorded support boundaries](roadmap/PROGRESS.md) in mind.

[Automatic enhancement](framework/web/ISLANDS.md) is the default for new static and full-stack apps. A fresh Hemocortex blog loads one small script on the archive and none on home or article pages. Add a typed Blood component when a page needs Wasm. Existing apps keep their frontend when you update Web.

## Create a Web app

[Vamp CLI](https://vampiric.dev/cli/) is a separate toolkit for Blood and Vampiric projects. Its goal is to be the [Vite+](https://viteplus.dev/guide/) of the Blood ecosystem. Today it can create, test and build Web apps. Managing Blood versions and deploying to Vampiric Cloud are [on the CLI roadmap](https://github.com/VampiricHQ/cli/blob/main/ROADMAP.md).

On Linux x86-64, install [Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30), Git and Clang 16 or newer. Then run the [Vamp CLI installer](https://vampiric.dev/cli/#install).

```sh
curl -fsSL https://vampiric.dev/cli/install.sh | bash
```

If the installer updates your PATH, open a new terminal. These examples use Vamp CLI 0.0.26. Check `vamp version` and start the wizard.

```sh
vamp new journal
```

Press Enter four times or run `vamp new journal --yes` for a static blog with Hemocortex, Studio, automatic enhancement and daisyUI. Inside `journal/`, run `vamp build --release` to generate `dist/` and `vamp db studio` to edit posts, covers and ordered galleries. The default blog needs no Wasm toolchain. To try a Blood island, create a separate project with `vamp new reading --static --hemocortex --islands`.

Choose **Server** for an application that serves HTML, JSON or both. Choose **JSON API** to start without views or browser assets. Both use the same controller conventions and let you choose Hemocortex or SQLite. HTML projects can use Blood WebAssembly, Preact or plain HTML and CSS, with daisyUI or Tailwind alone. For a server without browser build tools, use `vamp new garden --full-stack --no-wasm`.

The CLI includes the Web runtime. See the [command reference](https://vampiric.dev/docs/cli/) for generators, tests and release builds. To try local framework changes, pass the absolute path to this checkout’s `framework/web` directory with [`vamp new --local`](https://github.com/VampiricHQ/cli/blob/main/README.md#create-an-independent-app).

Choose a [static site, full-stack server or JSON API](framework/APPLICATIONS.md).
The guide follows a Post from its model to both JSON routes and tests publication
and withdrawal. To edit posts and images locally and serve files from a CDN,
[publish from Studio](framework/JAMSTACK.md) or write a
[custom static exporter](framework/web/STATIC.md).

## Run a relational example locally

Each link opens the setup instructions in a separate public repository. With Git and Blood 0.0.30 you can run the app with [Hemocortex](https://github.com/VampiricHQ/hemocortex) embedded on your computer. Each guide also covers running the database as a separate local server.

- [Nightwire](https://github.com/VampiricHQ/nightwire#run-locally) lets you submit stories, vote on the front page and reply in a thread.
- [Coven](https://github.com/VampiricHQ/coven#run-locally) lets you switch between friends and see which posts each person can read.
- [Fangmates](https://github.com/VampiricHQ/fangmates#run-locally) lets you play both sides of a match and exchange private notes.

## Try an application workflow

The [application examples](examples/README.md) pair each project with a runnable trial. Start with a [multilingual handbook](examples/handbook/README.md), a [storefront](examples/storefront/README.md), a [partner API](examples/dispatch/README.md) or a [collaborative board](examples/project_board/README.md). Each guide lists its local setup and explains which services the trial simulates.

## Work on the framework

This repository contains the [framework library](framework/web/), server, browser code, example apps and tests. Use Blood 0.0.30 and Clang 16 or later. From the checkout root, check the [implementation roadmap](ROADMAP.md) or build the [Night Journal server](framework/README.md#run-night-journal-on-loopback) directly.

```sh
blood run tools/roadmap/main.blood -- --next
blood run tools/roadmap/main.blood -- --check
(cd framework && blood check && blood lint && blood build journal.main -o ./journal-app)
```

See the [workspace guide](framework/README.md) for tests and [app conventions](roadmap/CONVENTIONS.md) for the project layout. Command implementations, generators and releases live in [VampiricHQ/cli](https://github.com/VampiricHQ/cli).

## What does agentic-first mean?

Imagine asking a coding agent to fix a draft that anyone can read by guessing its URL. A month later, you want posts to go live at noon. We’re designing the framework around both changes.

- **For agents**, use Rails-style conventions so the agent knows where to look. A failing test should name the route and show the expected and actual response.
- **For clients**, send usable HTML in the first response. Measure how quickly a reader sees the post and how many bytes the browser downloads.
- **For builders**, keep the publishing rule in one ordinary Blood function. You should be able to add scheduling without asking the original agent how the app works.

[Give the bug to a coding agent](https://vampiric.dev/docs/#agent) · [See how we’ll test these goals](BENCHMARKS.md)

## Why Blood?

A publishing rule might need a clock and a database. Blood lets a handler name the services it needs and lets a test supply its own versions. That gives us a way to test a scheduled post at noon without waiting for noon or touching real data.

Blood can also derive routes and typed clients from a single service declaration. Our experiment is to carry those checks through a Rails-style scaffold. Rename a field and the build should tell you which form still uses it. We’ll start with server-rendered HTML and measure the cost of changing a working app. We’d keep production apps on Rails today.

[Compare Blood with Go, Rust, Elixir, JavaScript, Python, Ruby, Java and PHP](WHY-BLOOD.md) · [Run the effect test](examples/effects/main.blood)

## Start with a bug

In *Night Journal* you write a post called **First snow**. It’s a draft, so it vanishes from the list. What happens if a reader types `/posts/42`?

Both pages should use one rule. A draft has the same reader response as a missing post. Publish it and both pages should change together.

| What the writer does | Reader opens `/posts` | Reader opens `/posts/42` |
| --- | --- | --- |
| Save a draft | Empty list | 404 |
| Publish | First snow | 200 |
| Return it to drafts | Empty list | 404 |

### Try it without a compiler

Open [the online demo](https://vampiric.dev/demo/) in any browser. Publish the post. Return it to drafts. Turn off the shared rule and run the checks. The test catches the one URL that still shows a draft. Expand the proposed scaffold command to see what files it would write.

### Run it in Blood

With [Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30) on your path, run these commands from the repository root.

```sh
cd examples/visibility
blood check
blood test
blood run
```

The three tests cover drafts, published posts and unknown IDs. The example models a single record in memory and prints the results. It never starts a network listener.

```text
Draft   /posts []   /posts/42 404
Published   /posts [First snow]   /posts/42 200
Draft   /posts []   /posts/42 404
```

## Benchmarks and AI efficiency

[![Benchmarks. Measured HTTP baselines.](https://raw.githubusercontent.com/VampiricHQ/vampiric.dev/main/brand/previews/benchmarks.svg)](https://vampiric.dev/benchmarks/)

Local HTTP and browser measurements are recorded in [BENCHMARKS.md](BENCHMARKS.md), evaluated separately from model accuracy, token use and time to a working change. The matched model leaderboard stays empty until reproducible matched model runs exist; T03 and T04 verify the scoring and replay harness offline with synthetic transcripts.

## What the framework would do

We’ll borrow the [Rails scaffold workflow](https://guides.rubyonrails.org/command_line.html#generating-scaffolds) and build on Blood’s [HTTP](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/http/README.md) and [SQL](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/sql/README.md) packages. Blood already supplies routing, form parsing and migrations. The opportunity is to connect them with a predictable layout, typed views, useful form errors and tests that exercise a request without a live server.

1. **Build the journal by hand.** Persist a draft in SQLite. Show a validation error for a blank title without losing the body. Keep the editor local.
2. **Test the actual responses.** Check both URLs across all three states. A hidden post must leave no text in the response body. Break the detail lookup and make the failure easy to understand.
3. **Build a second resource.** Add pages with a different visibility rule. Extract only the repeated pieces into a scaffold. Keep the publishing rule editable in the app.

[Read the proposed workflow](DESIGN.md) · [Contribute an experiment](CONTRIBUTING.md) · [Brand guide](https://github.com/VampiricHQ/vampiric.dev/blob/main/brand/README.md) · [Printable reference](https://github.com/VampiricHQ/vampiric.dev/blob/main/brand/guide.pdf) · [Omarchy theme](https://github.com/maplepreneur/omarchy-vampiric-theme) · [Read the Blood primer](https://maplepreneur.ca/blog/what-can-blood-replace-today)

An independent [Maplepreneur](https://github.com/maplepreneur) project at Voxel North. Released under the [MIT License](LICENSE).
