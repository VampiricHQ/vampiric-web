# Valley classes

Alder Drawing and Elm Pottery each offer a Sunday workshop at 10 am. The fictional venues use the Toronto and Winnipeg time zones. The two event dates straddle the March 2026 clock change. All coordinates, provider accounts and visitors are fixtures.

## Repeat the booking journey

Use Blood 0.0.30, Vamp CLI 0.0.19 and system IANA time-zone data. Set `VAMP_CLI` to the absolute executable path if needed. Cache the dependencies for [maps](../../extensions/vamp_maps/README.md), [recurrence](../../extensions/vamp_recurrence/README.md) and their pinned calendar, filter and pagination packages. From `framework/` run the following command.

```text
blood test --frozen --engine native test/marketplace_tests.blood
```

The [test](../../framework/test/marketplace_tests.blood) generates a new SQLite application called `classes`, adds the two local packages and the pinned calendar dependency, and installs the [routes](config/routes/workshops.blood) and [seed](database/changes/001_classes.blood). The [release helper](../../framework/test/application_trial_tests.blood) moves the release out of the generated app. The packaged executable prepares the database, expands weekly civil times during seeding and runs the server on loopback without the CLI.

## Follow a seat

* Pick a Sunday and neighborhood at `/classes`. Both selections stay in the form so changing the neighborhood keeps the date. The [directory](app/pages/classes.blood) renders an ordered list and a [linked SVG map](../../extensions/vamp_maps/README.md#make-the-markers-links) from the same permitted rows. Tab through the list or the numbered markers and press Enter to open the corresponding class. Each detail page shows the local start and a machine-readable UTC instant.
* Race two visitor sessions for the same last spot. A [conditional write](app/data/booking.blood) changes capacity and records the visitor in one transaction. A repeated successful claim returns the existing booking. A cancelled claim cannot be revived by a delayed retry.
* Cancel the winner and let the other visitor book. Each authenticated visitor can download only their own calendar entry. The event UID stays fixed. The sequence advances on booking, cancellation and rebooking.
* Each provider reads the active roster using a separately provisioned account. There is no provider ID in the browser session value. The wrong provider, another visitor and an anonymous reader cannot open the roster.

The trial compares each marker’s destination with the link in the corresponding list entry. It checks both Sundays, both neighborhoods and the unfiltered list. The fixture offers one seat per class and one booking per visitor per date. Real sign-in, payments, fees and payouts are outside this example.
