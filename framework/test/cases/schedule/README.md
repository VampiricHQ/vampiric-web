# Publish a post at noon UTC

Give the maintainer the green application from the
[acceptance test](../../acceptance_tests.blood) and only this brief.

> Let an author publish a post at noon UTC. A withdrawal takes effect immediately.

Keep this directory, the [reference changes](../../schedule_tests.blood)
and prior conversation outside the working directory. Supply the local
`vamp` executable and the normal generated guide. Use a new database and a
copy of an existing database. The plain scaffold must remain unchanged.

## Independent handoff

A fresh agent received the brief and a disposable copy of the green app.
The first new test expected a 303 redirect for a valid date and received
400. The existing case still passed. The agent reported a first green run
after about 5 minutes 40 seconds and completed verification after 7 minutes
44 seconds. It passed three focused cases and all eight app tests, ran type
checks and lint, upgraded the existing test database and migrated a fresh
one. A local listener served the list and editor and returned 404 for a
missing post.

The agent selected a date with a fixed noon UTC time, stored nullable
nanoseconds and cleared the schedule on withdrawal. It edited eight files.

- `app/data/post.blood` owns the single time and publication predicate
  in `visible_posts_scope`. Count, index and detail share that scope.
- `app/actions/posts.blood`, `app/pages/posts.blood` and
  `config/routes/posts.blood` handle input, rendering and the clock.
- `database/changes/003_schedule_posts.blood` and `database/migrations.blood` add
  the column without changing an earlier migration.
- `test/sample_data/posts_tests.blood` and `test/posts_tests.blood` cover
  the new clock effect, preserved data and transitions.

I ran the three independent clock checks on a separate copy. The adapter
used the agent's date-only input and nanosecond column. All three passed.
The agent did not add a dedicated refresh link. The reference test also
requires that link and exercises it independently of client polling.
This is one handoff. Token counts were unavailable.

## Replay the reference case

From the framework root run `blood test --engine native test/schedule_tests.blood`.
The [reference policy](policy.blood.in) uses Unix seconds. The editor accepts
an explicit UTC minute, including noon. It checks the token and input
allowlist. A null schedule retains the original publication behavior.

The [external expectations](expectations.blood.in) drive Blood's test clock
through 11:59:59, 12:00:00 and 12:00:01 without sleeping. The direct read
works even if the wakeup is missed. The native client receives no change
event and updates on its next refresh. The evaluator then changes the
comparison from inclusive to exclusive in the disposable model. Separate
list and detail tests must both fail. No cache or job scheduler is required.
