# Koleje Śląskie GTFS proxy

Downloads the timetable of [Koleje Śląskie](https://www.kolejeslaskie.pl) every night and
publishes it as versioned GitHub releases.

[Download the latest GTFS ZIP](https://github.com/gtfs-proxies/24-Koleje-Slaskie/releases/latest/download/24-Koleje-Slaskie.zip)
or browse [versioned releases](https://github.com/gtfs-proxies/24-Koleje-Slaskie/releases).
The original feed is unpacked in `feed/`, so that its changes can be seen in the Git history.

Trips, stops, routes and services have the same IDs as in the original feed, and only the last 7
days before a release are kept. Older releases, until December 2026, have the prefixes `0#` and
`1#` in their IDs and also contain the timetable of the year before.

### Experimental feed with shapes from OpenStreetMap

[24-Koleje-Slaskie-osm-experimental.zip](https://github.com/gtfs-proxies/24-Koleje-Slaskie/releases/latest/download/24-Koleje-Slaskie-osm-experimental.zip)
has the same trips, times and stops as the normal feed, but its shapes follow the railway tracks
of [OpenStreetMap](https://www.openstreetmap.org/copyright). The original shapes are rough in
places, and some take a wrong way.

- It is an experiment: some shapes may take the wrong track, and it may change or disappear.
- Trips that call at places without a railway in use keep their original shape. Some of them are
  probably replacement buses, but the original feed calls them trains.
- It is added to a release a few minutes after the normal feed, and is missing if it could
  not be built. Then the link above does not work until the next release.
- Its shapes are data from OpenStreetMap contributors under the
  [ODbL](https://opendatacommons.org/licenses/odbl/1-0/). The normal feed has no data from
  OpenStreetMap.

## Pipeline

`.github/workflows/download-feeds.yml` runs on pushes to `main` and daily at 03:30 UTC:

1. Calculate the next `YEAR.NUMBER` version from the remote tags.
2. Download the original feed of the current timetable, unless the cached one is still current.
   `get-release-url.sh` finds it. The feed of the timetable before stays in the cache, because
   its last days are needed around the change in December.
3. Build `24-Koleje-Slaskie.zip` with
   [gtfs-feed-builder](https://github.com/gtfs-proxies/gtfs-feed-builder) and `feed.toml`. The
   build fails, and nothing is published, if one of the next seven days has no trips or the
   original feed is broken.
4. Commit `feed/` if it has changed, and publish the release.
5. Compare the published feed with the original ones, trip by trip, with `compare-feeds.py`. The
   run fails if they differ, but the release stays.
6. Once a week, download the railway tracks with `download-tracks.sh`: extracts of all regions
   that the trains run through, from [Geofabrik](https://download.geofabrik.de/). If that fails,
   the tracks of the week before are used.
7. Build the feed again with `--osm`, compare it in the same way, and add it to the release.

The reports of both builds are artifacts of the run. The builder is pinned by version and
checksum in the workflow. To update it, change both.

If Koleje Śląskie starts to run through another region, add it to `download-tracks.sh`. The
report of the experimental build lists the stops without tracks as `stops_without_track`.
