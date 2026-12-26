![Vampiric Web. Two reader routes share one visibility rule.](brand/previews/project.png)

# Vampiric Web

*The lifeblood of your next app.*

[Website](https://vampiric-web.voxel-north-technologies-inc.workers.dev/) · [Documentation](https://vampiric-web.voxel-north-technologies-inc.workers.dev/docs/) · [Try Night Journal](https://vampiric-web.voxel-north-technologies-inc.workers.dev/demo/) · [Website source](site/)

**What would the first ten minutes of Rails feel like in [Blood](https://blood-lang.org/)?**

We want to go from an empty folder to an editable, server-rendered application with one command for each familiar job. Generate a resource. Run a migration. Submit a form. Read a failing test that points to the exact page you need to fix.

The goal is an open-source web framework for Blood. Generated code should be ordinary Blood that you can read, change and compile into a native program.

**Status · Design experiment.** The [Blood example](examples/visibility/) and [interactive mockup](demo/) work today. The server, SQLite integration and generator are planned. Blood itself is [early pre-alpha](https://github.com/anomalyco/blood/tree/v0.0.24). Use fictional data locally.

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

Open [demo/index.html](demo/index.html) from a local copy in any browser. Publish the post. Return it to drafts. Turn off the shared rule and run the checks. The test catches the one URL that still shows a draft. Expand the proposed scaffold command to see what files it would write.

### Run it in Blood

With [Blood 0.0.24](https://github.com/anomalyco/blood/releases/tag/v0.0.24) on your path, run these commands from the repository root.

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

[![Under construction. Vampiric loading.](brand/previews/benchmarks.svg)](https://vampiric-web.voxel-north-technologies-inc.workers.dev/benchmarks/)

The framework comparison and model leaderboard are **coming soon**. We’ll evaluate application performance separately from model accuracy, token use and time to a working change. The [benchmark plan](BENCHMARKS.md) includes an experiment with a coding skill and a documentation MCP server.

## What the framework would do

We’ll borrow the [Rails scaffold workflow](https://guides.rubyonrails.org/command_line.html#generating-scaffolds) and build on Blood’s [HTTP](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/http/README.md) and [SQL](https://github.com/anomalyco/blood/blob/v0.0.24/pkg/sql/README.md) packages. Blood already supplies routing, form parsing and migrations. The opportunity is to connect them with a predictable layout, typed views, useful form errors and tests that exercise a request without a live server.

1. **Build the journal by hand.** Persist a draft in SQLite. Show a validation error for a blank title without losing the body. Keep the editor local.
2. **Test the actual responses.** Check both URLs across all three states. A hidden post must leave no text in the response body. Break the detail lookup and make the failure easy to understand.
3. **Build a second resource.** Add pages with a different visibility rule. Extract only the repeated pieces. If a simple starter app is more useful than a generator, keep the starter.

[Read the proposed workflow](DESIGN.md) · [Contribute an experiment](CONTRIBUTING.md) · [Brand guide](brand/README.md) · [Printable reference](brand/guide.pdf) · [Omarchy theme](https://github.com/maplepreneur/omarchy-vampiric-theme) · [Read the Blood primer](https://publish.obsidian.md/maplepreneur/blog/what-can-blood-replace-today)

An independent [Maplepreneur](https://github.com/maplepreneur) project at Voxel North. Released under the [MIT License](LICENSE).
