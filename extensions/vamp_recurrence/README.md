# Weekly appointments in a venue time zone

[Install `vamp_recurrence` v0.0.1](https://vampiric.dev/ecosystem/recurrence/) with `vamp add recurrence` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

This local companion to [vamp_calendar](https://github.com/VampiricHQ/vamp_calendar) expands weekly local appointments into standalone calendar events and UTC reminder slots. Use Blood 0.0.30 and a system with current IANA time-zone data, including `America/Toronto` for the tests. The application must authorize the series before export.

## Supported rules

Use exactly `FREQ=WEEKLY`, one local start and 1–104 occurrences. The first local date supplies the weekday. Only whole seconds on or after the Unix epoch are accepted. Duration is 1–86,400 elapsed seconds. Reminder lead time is 0–604,800 seconds. The start and reminder must fit the timestamp range. Monthly patterns, arbitrary recurrence text and open-ended rules fail validation.

Use a globally unique series ID of up to 48 ASCII letters, digits, hyphens or underscores. Keep the original series anchor. Each occurrence UID contains the series ID and its zero-based index. A change with no replacement cancels the occurrence. A replacement supplies a new local date and time at the same index. Each index can be changed once per edition. Increment the series revision for every edit.

```blood
let class = vamp_recurrence.Series {
    id: "orchard-art", title: "Painting", zone: "America/Toronto",
    first: local_start, count: 8, revision: 2, duration: 3600, lead: 1800,
    gap: .Skip, fold: .Later,
    changes: [.{ index: 1 }, .{ index: 3, replacement: .Some(new_start) }]
}
let slots = class.expand()?
let calendar = class.calendar(updated_at)?
```

Weeks advance on the venue calendar. For a skipped time choose `Reject`, `Skip` or `ShiftForward` by the size of the gap. For a repeated time choose `Reject`, `Earlier` or `Later`. Both default to rejection. Skipped times leave holes in the sequence of keys. Explicit cancellations with a resolvable time emit a cancelled event and no reminder. The underlying calendar exporter rejects an empty calendar.

## Deliver a reminder

The [application example](../../examples/memberships/calendar/reminders.blood) updates a complete SQLite reminder plan in one transaction. A newer edition retires obsolete pending work, fences leased workers with the current job ID and preserves already delivered UIDs. Replaying the same edition is harmless. A late edition or conflicting reminder schedule at the same revision fails. The app records one local notification. Real mail still requires recipient checks and a delivery adapter.

Run `blood check --frozen`, `blood lint --frozen`, `blood test --frozen` and `blood test --frozen --engine native` here. Run `blood test --frozen --engine native test/recurrence_tests.blood` in `framework/` for the queue, calendar and locale checks. The integration builds a disposable workspace with cached dependencies.
