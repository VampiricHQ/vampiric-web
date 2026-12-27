# Selecting and rendering a locale

An application calls `vamp_web.request_locale(explicit, accepted, fallback)`
at the start of a localized request. Pass `Vamp-Locale` as the explicit
language and `Accept-Language` as the negotiation list. The supported
languages are English (`en`) and French (`fr`). An unknown explicit override
is invalid. The highest supported positive quality wins among language
ranges, with the first range breaking ties. Regional ranges such as
`fr-CA` use their base language. Unsupported and malformed ranges are
ignored. With no match, the configured fallback defaults to English.

Scope the result with `provide { vamp_web.CurrentLocale.From(locale) }`.
A fragment and the complete page must share the same language. Include
the selected tag in any application cache key with `locale.cache_key(key)`. Send `Content-Language`
and include both request headers in `Vary` along with any frame selector.
The provider carries no global mutable state.

## Maintaining catalogs

Declare each lookup as a `LocaleUse` with a stable key, source view and
expected placeholders. Give each `LocaleCatalog` one row per key.
Call `check_locales` before publishing. Inspect `issues` for the source
view, language, key and category of every mismatch.

Translation results are plain text. Interpolate them into a Blood HTML
text slot. Supported substitutions are `Name` with `{name}`, `Count` with
`{count}`, and `Date` with `{year}`, `{month}` and `{day}`. Date tokens
are numeric and use Blood's civil calendar. Count lookups choose between
the `.one` and `.other` keys for nonnegative integers. Keep stable key
names and HTTP parameters independent of the display language.

## Interpreting civil time

Store a UTC `std.time.Timestamp` and keep the user's chosen zone separate.
Call `vamp_server.presentation_zone("America/Toronto")` using a filesystem
provider at configuration time. The server package uses Blood's `time`
package to load system zoneinfo. `UTC` is always available. Missing or
invalid zone names return `UnknownZone`.

Use `zone.civil(instant)` for presentation. Call `zone.resolve(civil)`
before saving a date and time supplied in that zone. A skipped wall time
returns `Nonexistent`. A repeated wall time returns `Ambiguous`. Ask for
a different or explicitly offset instant in either case. No host timezone
or offset is inferred from the selected language.
