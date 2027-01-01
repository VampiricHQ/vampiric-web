# Birch Studio and Open Workshop

One generated app publishes a studio portfolio under `/en/studio/` and an
event campaign under `/en/campaign/`. Both use the same project card and
[theme package](../../extensions/vamp_theme/README.md). Each brand supplies
its own navigation, illustration, colours, landing page and contact address.
The generated public tree contains HTML, CSS and SVG files. Enquiries are
rendered on the server and stored in a private SQLite database.

## Build a local release

Use Blood 0.0.30 and Vamp CLI 0.0.19 with `VAMP_CLI` set to the absolute
path of the development executable. Run the following from the checkout
root. The preparation tool installs the local theme into a fresh generated
project named `portfolio`, updates its package and workspace, and replaces
the generated static entry point. Its only dependency is already in the
app lock. Initial generation needs the pinned Blood packages cached or
network access to fetch them.

```sh
export BLOOD_TOOLCHAIN=0.0.30 BLOOD_TOOLCHAIN_AUTO=0
WEB="$PWD"
WORK="$(mktemp -d)"
cd "$WORK"
"$VAMP_CLI" new portfolio --static --no-wasm --no-seo --local "$WEB/framework/web" --json
cd "$WEB/examples/portfolio"
blood run prepare.blood -- "$WORK/portfolio" "$WEB/extensions/vamp_theme"
cd "$WORK/portfolio"
mkdir "$WORK/bundle"
blood build portfolio.site.main --frozen --dev --opt 0 -o "$WORK/bundle/site"
cd "$WORK/bundle"
./site export
./site serve
```

Read the port in the ready event. Open `http://127.0.0.1:PORT/en/studio/`
or `http://127.0.0.1:PORT/en/campaign/`. Use the same host and port for the
form. The local server checks the browser’s origin on submission. Stop it
with Ctrl+C. The binary and the public files are sufficient to run the
example from the bundle, without a CLI, compiler or development server.

Use a new empty bundle for each export. The public directory can be served
separately if the two enquiry and thank-you paths still reach the server
on the same origin. Keep `leads.sqlite` and all of its side files outside
`public/`. The server chooses the destination from the matched route,
rejects extra form fields, validates a bounded request and redirects after
a successful insert. Only the local inbox is implemented. There is no mail
delivery or external CRM.

## Edit the sites

The [brand definitions](brands.blood.in) become `app/pages/brands.blood`
in the generated project. Edit the two records, the shared card and the
two original SVG illustrations there. The [route plan](static.blood.in)
becomes `config/static.blood`. It enumerates the public landing and project
pages, opens the server on loopback and keeps the form routes on the
server. The [enquiry view and handler](enquiries.blood.in) become
`app/pages/enquiries.blood`. The server creates the demonstration
`leads` table on its first run.

The local recipe starts from static mode without the generated Wasm or
SEO options. It vendors `vamp_theme` 0.0.1 alongside Web. The theme adds no
runtime grants or registrations. The app uses the generated HTTP and
SQLite capabilities. The recipe is local to Web and awaits a reviewed CLI
catalog entry.

## Exercise the reader journey

From `framework/`, with the same compiler and CLI environment and matching
Chromium and ChromeDriver executables on PATH, run the [browser trial](../../framework/test/browser/portfolio_tests.blood).

```sh
VAMP_TEST_BROWSER=1 blood test --frozen --engine native test/browser/portfolio_tests.blood
```

The test generates a fresh project and launches the packaged server with
an empty tool search path. In a script-free profile it opens a project by
keyboard, submits an invalid email, checks the linked error and retained
values, then corrects the address and submits again. It verifies one
campaign lead, checks that the database has no public URL and compares
both static exports byte for byte before and after submission.
