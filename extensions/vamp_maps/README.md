# Nearby listings

[Install `vamp_maps` v0.0.1](https://vampiric.dev/ecosystem/maps/) with `vamp add maps` in a matching Vamp CLI 0.0.22 project. The Web trials use the copy in this directory.

`vamp_maps` builds a server-rendered directory and optional SVG map from one authorized page of venues. It works with Blood 0.0.30, ordinary links and an application-supplied gazetteer. A search needs no device position, map service, JavaScript, runtime capability grants or setup actions.

## Run the checks

From this package directory, with the locked HTML, Filters and Pagination packages available, run

```sh
export BLOOD_TOOLCHAIN=0.0.30 BLOOD_TOOLCHAIN_AUTO=0
blood check --frozen
blood lint --frozen
blood test --frozen
blood test --frozen --engine native
```

The [Web integration test](../../framework/test/map_directory_tests.blood) exercises a localized, tenant-scoped SQLite directory in a disposable copy. Its public query selects approximate coordinates and leaves exact addresses in the database.

## Show a local directory

Use an application model to bound and authorize a complete set of candidates. Return `.None` for denied records before filtering, counting and sorting. The following Blood example uses two permitted points and needs no Web runtime.

```blood
test "find both banks of the date line" {
    let service = vamp_maps.Location { name: "Bay", center: .{ lat: 0, lon: 180000 },
        bounds: .{ south: -1000, north: 1000, west: 179000, east: -179000 } }
    let rows: Vec<vamp_maps.Venue> = [
        .{ id: 9, label: "West", point: .{ lat: 0, lon: 179900 } },
        .{ id: 2, label: "East", point: .{ lat: 0, lon: -179900 } },
    ]
    let page = vamp_maps.nearby(rows, |row| .Some(row.clone()), [service],
        [("q[place_eq]", "Bay"), ("q[radius_lteq]", "25"), ("q[unit_eq]", "km")])?
    assert page.total == 2 && page.rows[0].venue.id == 2
    assert page.list("/venues/")?.as_str().contains("/venues/2?page=1")
    assert page.map()?.is_empty()
}
```

- Pass decoded query pairs to `nearby`. Each place name must identify exactly one recorded location. Bounds include their edges and may cross the date line. Supply latitude and longitude as signed integer thousandths of a degree, between ±90,000 and ±180,000 respectively.
- The radius defaults to 25 km. Select `km` or `mi` and an integer from 1 to 20,000. The [haversine calculation](https://www.movable-type.co.uk/scripts/latlong.html) uses a spherical radius of 6,371 km. Distances are approximate straight-line estimates, rounded to metres before filtering and sorting. Ties use ascending positive venue IDs.
- Limit matches to 10,000 per snapshot and 1–100 per page. The page number and selected filters travel with links to local details at `<directory>/<id>`. Keep the underlying snapshot stable while paging and authorize each direct request again.
- Always render `page.list` and supply translated labels from the current request. The optional `Location.tile` is a local image of the whole bounding box with longitude increasing to the right and latitude increasing upward. Omit the image path if the asset is unavailable. The list stays usable even if the browser fails to load it.

## Make the markers links

`page.map()?` keeps the SVG decorative and numbers the markers in list order. For a map with keyboard access, pass the same local path to `list` and `linked_map`. The [classes example](../../examples/classes/app/pages/classes.blood) uses this option.

```blood
let path = "/venues/"
let list = page.list(path)?
let map = page.linked_map(path, "Workshop locations")?
```

Each marker is an SVG link with the venue label as its accessible name. Tab follows list order and Enter opens the same detail page, including the page number and encoded filters. The second argument names the map group for assistive technology. Both map modes omit the SVG when there are no matches or no tile.
