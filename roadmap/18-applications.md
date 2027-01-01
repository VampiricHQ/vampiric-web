# Applications to prove in fresh projects

Each trial starts outside the checkout with a [generated project](../framework/APPLICATIONS.md#choose-a-project). Build the smallest complete journey in Blood 0.0.30 using the [app conventions](CONVENTIONS.md). Keep its fictional data, setup instructions and reproducible test in Web. Run the packaged app without developer tools. For static output, serve only the exported files.

After a trial passes, give [Vamp CLI](https://github.com/VampiricHQ/cli) the starting mode, pinned extensions, grants, registrations, migrations and editable files for a reusable recipe. Repeat the same test against a fresh project generated from that recipe. Keep each app's decisions in the app.

Checked trials link to their implementation and results. Other files and checks are proposed. Run the commands from `framework/` with loopback services, temporary storage and provider stubs. Use the [browser prerequisites](../framework/test/browser/README.md) where indicated. A skipped check leaves that target open. Local evidence covers neither hosted delivery nor live integrations.

Set `VAMP_CLI` to the absolute CLI executable path. E02, E09 and E11 read browser assets directly from the [pinned Blood Web checkout](../framework/web/ISLANDS.md#build-the-island-examples). Set `VAMP_BLOOD_WEB` to that directory even when the CLI bundles a host. E01, E02, E06, E09 and E11 need matching Chromium and ChromeDriver binaries.

## E01 Launch two marketing sites from one portfolio

- [x] The [portfolio](../examples/portfolio/README.md) and [script-free browser trial](../framework/test/browser/portfolio_tests.blood) verified two branded mounts, validation and private lead capture.

**Requires** X02 V09

**Files** New `examples/portfolio/` and `framework/test/browser/portfolio_tests.blood`.

1. Export a studio portfolio and a campaign site under separate mounts. Share project cards and a theme. Give each brand its own navigation, images, contact details and landing page.
2. Link each static page to a server-rendered enquiry form. Label the controls, link validation errors to their fields and preserve input on correction. Route leads by the configured mount.

**Verify** Run `VAMP_TEST_BROWSER=1 blood test --engine native test/browser/portfolio_tests.blood`. With scripts disabled, use the keyboard to open a project, correct an invalid email and submit. Expect one lead for the right brand and no enquiry data in either export.

**Stop** Keep lead capture on the server. Defer CRM delivery.

## E02 Publish a multilingual documentation site and blog

- [x] [Handbook](../examples/handbook/README.md) and [Chromium trial](../framework/test/browser/handbook_tests.blood) passed from a fresh static app with and without scripts.

**Requires** X03 X05 X06 V09

**Files** New `examples/handbook/` and `framework/test/browser/handbook_tests.blood`.

1. Publish English and French guides and release posts under a shared subpath. Build section navigation, previous and next links, a language switcher and feeds from the same public records.
2. Find a heading through static search, follow its anchor and change language. Offer an alphabetical index without scripts. Rename a page, leave a link at its old path and withdraw a translation.

**Verify** Run `VAMP_TEST_BROWSER=1 blood test --engine native test/browser/handbook_tests.blood`. Compare clean and incremental exports. Every navigation link resolves, the old URL reaches the renamed guide and the withdrawn translation disappears from results, feeds and alternate links.

**Stop** Require no application process for reading or search.

## E03 Run a newsroom with a headless CMS

- [x] The [newsroom](../examples/newsroom/README.md) passed its [packaged origin trial](../framework/test/newsroom_tests.blood), including an interrupted import and withdrawal with a stale validator.

**Requires** X04 X05 V11 V10

**Files** New `examples/newsroom/` and `framework/test/newsroom_tests.blood`.

1. Import a section, two stories and a shared byline from a paginated CMS fixture. Let an editor preview a correction while the public story, section page and feed still show the approved text.
2. Approve that exact revision. Refresh the affected pages and feed after commit. Interrupt the next import, resume it and withdraw the corrected story while a reader holds its previous validator.

**Verify** Run `blood test --engine native test/newsroom_tests.blood`. The correction appears once under the same feed ID. A failed import changes no public output. After withdrawal expect a 404 and no listing or feed entry.

**Stop** Keep authoring external. Limit withdrawal guarantees to the serving origin.

## E04 Operate an internal staff back office

- [x] The [staff exercise](../examples/staff/README.md#run-the-staff-office-exercise) and its [packaged trial](../framework/test/staff_office_tests.blood) passed with two organizations and one reviewed publication run.

**Requires** X07 X17 W07

**Files** Extend [staff events](../examples/staff/README.md). Add `framework/test/staff_office_tests.blood`.

1. Give a coordinator one form for an event and its sessions. Correct a rejected row, save the schedule and review a bulk change across the organization's upcoming events.
2. Give a reviewer a filtered report and a link from each changed event to its history. Revoke the coordinator's access between batches and attempt to reopen a saved report.

**Verify** Run `blood test --engine native test/staff_office_tests.blood`. An invalid session leaves the event unchanged. Match reported totals to committed rows and their audit entries. The revoked coordinator cannot download the report. A second organization sees only its own events.

**Stop** Keep staff roles, approval rules and report columns in the example.

## E05 Sell memberships to independent organizations

- [x] The [workspace exercise](../examples/memberships/README.md#race-for-a-seat-in-two-workspaces) and [membership release trial](../framework/test/membership_service_tests.blood) passed with a sandbox subscription and two simultaneous invitations.

**Requires** A04 D11 X11 X07

**Files** Extend the [membership example](../examples/memberships/README.md). Add `framework/test/membership_service_tests.blood`.

1. Enroll a member in two workspaces of a subscription service. Give one workspace a paid plan and the other a trial. Switch between them in one session and show current usage and plan limits.
2. Race two invitations for the paid workspace's last seat and replay the winner. Expire the trial, then remove the teammate while their session is active.

**Verify** Run `blood test --engine native test/membership_service_tests.blood`. Expect one seat claim and one audited removal. Trial expiry affects only that workspace. Removed members lose access on their next read, including after restart.

**Stop** Keep entitlement checks separate from account activation. Use sandbox billing only.

## E06 Buy a product from a mixed storefront

- [x] A [fresh storefront](../examples/storefront/README.md) served its exported landing page and cached public editions. The [packaged trial](../framework/test/storefront_tests.blood) rejected a stale price, confirmed the revised basket in Chromium, then settled exactly once after the buyer closed the browser.

**Requires** X12 V10

**Files** New `examples/storefront/` and `framework/test/storefront_tests.blood`.

1. Export a public shop landing page. Render product variants on demand and keep baskets and orders private. Put the same item into two shoppers' baskets, then change its price.
2. Require confirmation of the revised quote. Complete sandbox checkout for one shopper, close the browser before the return redirect and deliver the payment callback twice. Reopen the order through account history.

**Verify** Run `blood test --engine native test/storefront_tests.blood`. Expect one order and one stock deduction at the confirmed price. The second shopper cannot read the receipt. Inspect cached product HTML for basket and customer data.

**Stop** Leave taxes, shipping integrations and real charges outside this shop.

## E07 Book a class through a provider marketplace

- [x] A [fresh marketplace](../examples/classes/README.md) and its [native test](../framework/test/marketplace_tests.blood) verified identical map and list links, retained filters, a booking race, calendar updates and isolated provider rosters.

**Requires** D11 X16 X23

**Files** New `examples/classes/` and `framework/test/marketplace_tests.blood`.

1. List two providers offering classes in different time zones. Filter by date and neighborhood. Offer a keyboard-accessible list with the same public venues and links as the map.
2. Choose a recurring class across a clock change. Race two visitors for its last seat. Let the winner cancel, then let the other visitor book and download the updated calendar entry.

**Verify** Run `blood test --engine native test/marketplace_tests.blood`. Compare map and list IDs. Expect the correct local start, one active booking and one cancellation. Each provider can read only its own roster.

**Stop** Use fixture coordinates. Defer payouts and marketplace fees.

## E08 Integrate a partner through an API-only service

- [x] The [Dispatch recipe](../examples/dispatch/README.md) and [partner trial](../framework/test/partner_service_tests.blood) passed against a moved API-only release and two isolated SQLite databases on loopback.

**Requires** X09 X10

**Files** New `examples/dispatch/` and `framework/test/partner_service_tests.blood`.

1. Generate an API-only shipment service. Give a separate Blood client its published contract. Submit an invalid address, correct it, create a shipment and follow the returned resource URL with an authorized partner identity.
2. Accept a carrier update, queue a status notification and repeat the update after a lost acknowledgement. Have the partner receiver deduplicate deliveries by event ID.

**Verify** Run `blood test --engine native test/partner_service_tests.blood`. Match validation errors to the contract. Expect one status transition and one partner effect across retries. A second partner cannot read the shipment or receive its updates.

**Stop** Ship no HTML application or browser assets. Keep both partners on loopback.

## E09 Collaborate in a single-page project workspace

- [x] The [project board](../examples/project_board/README.md) and [Chromium trial](../framework/test/browser/project_board_tests.blood) verified streaming, collaborator presence, draft recovery, explicit reapplication, revocation on reconnect and a script-free deep link.

**Requires** I09 V12 X18

**Files** New `examples/project_board/` and `framework/test/browser/project_board_tests.blood`.

1. Open the same board in two browser profiles. Stream the task list while a summary panel waits. Follow a card into its detail view, show active collaborators and edit the same title in both sessions.
2. Commit the first edit. Preserve the second writer's rejected draft beside the new revision. Reapply it explicitly, disconnect one reader and revoke its access before reconnect.

**Verify** Run `VAMP_TEST_BROWSER=1 blood test --engine native test/browser/project_board_tests.blood`. Expect one conflict, convergence after review and no further data or presence for the revoked reader. Reload the authorized deep link with scripts disabled.

**Stop** Keep writes server-authoritative. Defer simultaneous character-level editing.

## E10 Resolve a help desk ticket by mail and web

- [x] The [help desk](../examples/help_desk/README.md) passed a [packaged mail, HTTP and worker trial](../framework/test/help_desk_tests.blood) with a reviewed image, private staff notes and deduplicated replies.

**Requires** X13 X14 X15

**Files** New `examples/help_desk/` and `framework/test/help_desk_tests.blood`.

1. Receive a fictional customer's email and image. Open a ticket, show the approved attachment to its assigned team and let a staff member add a private note before replying publicly.
2. Deliver the reply through the customer's selected channel. Thread a follow-up into the same ticket, replay it and close the case through the staff view.

**Verify** Run `blood test --engine native test/help_desk_tests.blood`. Expect one ticket, one follow-up and one recorded reply. The customer sees no staff note. An unrelated customer cannot open the attachment, even with its URL.

**Stop** Keep outbound delivery recorded locally. Sender text alone cannot authorize a ticket read.

## E11 Carry an installable field guide offline

- [x] [Pine walks](../examples/field_guide/README.md) passed three installed offline launches in the [fresh-project browser trial](../framework/test/browser/field_guide_tests.blood) on Linux Chromium 159.

**Requires** I10 X03

**Files** New `examples/field_guide/` and `framework/test/browser/field_guide_tests.blood`.

1. Build a trail guide from Markdown, species records and captioned photographs. Install the guide, disconnect and reopen it from the installed entry. Follow a trail link to a species card and back.
2. Reconnect to an edition that renames a trail and replaces its photograph. Interrupt the download, reopen offline, then finish the update and repeat the journey.

**Verify** Run `VAMP_TEST_BROWSER=1 blood test --engine native test/browser/field_guide_tests.blood`. Each restart shows a complete edition with matching captions, links and images. A missing page explains how to reconnect.

**Stop** Use public reading material only. Record installed results separately for each browser and platform.

## E12 Ground an AI assistant in an authorized knowledge base

- [x] [Knowledge desk](../examples/knowledge_desk/README.md) and its [fresh-app trial](../framework/test/knowledge_desk_tests.blood) passed using a moved release with developer tools off the path.

**Requires** X22

**Files** New `examples/knowledge_desk/` and `framework/test/knowledge_desk_tests.blood`.

1. Give two teams different procedures with the same title. Ask the same question as each team. Show a short answer with links to the permitted source revisions and an explicit fallback when evidence is missing.
2. Hold a model response, revoke access to its source and resume. Reopen conversation history and follow an earlier citation after the revocation.

**Verify** Run `blood test --engine native test/knowledge_desk_tests.blood`. Inspect recorded model inputs for cross-team text. Expect separate citations, suppression of the delayed answer, inaccessible withdrawn evidence and an unanswered question when no permitted source remains.

**Stop** Use a deterministic local model stub. The assistant cannot change records or grant access.
