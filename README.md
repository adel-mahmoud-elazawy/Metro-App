# Cairo Metro App

A Flutter app for getting around the Cairo Metro: plan a trip between two stations, see the route with any transfers, check the ticket price, and find the station closest to an area you know instead of a station name you don't.

The network data is a hardcoded snapshot of the Cairo Metro (4 lines, 2 of them sharing a common trunk), so the app works fully offline. Nothing is fetched from a server for the route, fare or station data.

## Features

- **Trip planning** — pick a start and destination; the app returns the shortest route, the number of stops, an estimated travel time (2 minutes per stop) and the ticket price.
- **Transfers** — the route is split into legs per line, so you see where to change and which direction to take on each line.
- **Nearest station** — type an area, district or landmark ("Nasr City", "المعادي", "City Stars", "Khan el-Khalili") and the app resolves it to the closest metro station, lists the lines it serves, and can use it as your starting station.
- **Fare calculation** — Egyptian pound fare by number of stops: 9 EGP for 1–9 stops, 12 EGP for 10–16, 15 EGP for 17–23, 20 EGP for 24 or more.
- **Forgiving station search** — matching ignores case, punctuation and Arabic diacritics, normalises alef/ya/ta-marbuta forms, accepts Arabic aliases for areas, and tolerates small typos (Levenshtein distance). When nothing matches, it suggests the closest station names.
- **Google Maps handoff** — open your current position in Google Maps (falls back to central Cairo if location is unavailable), or open the nearest station's location.
- **Route details screen** — step-by-step directions per leg, the full station list with transfer stations marked, and the fare table with the active tier highlighted.
- **Onboarding** — splash screen, three onboarding pages, and email/password login and register screens.

## Tech stack

- **Flutter / Dart** — Dart SDK `^3.12.2`, built with Flutter `>=3.44.0` (see `pubspec.lock`).
- **Material 3** with a seeded colour scheme (`ColorScheme.fromSeed`, blue seed) and a shared card/input/button theme in `lib/main.dart`.
- **Packages**
  - [`geolocator`](https://pub.dev/packages/geolocator) `^14.1.2` — device position for the map button.
  - [`url_launcher`](https://pub.dev/packages/url_launcher) `^6.3.3` — opens `geo:` / Google Maps links.
  - [`http`](https://pub.dev/packages/http) `^1.2.0` — the login and register requests.
  - `cupertino_icons` `^1.0.8`.
- **Dev**: `flutter_test`, `flutter_lints` `^6.0.0`.

## Getting started

Requirements: Flutter 3.44 or newer with Dart 3.12 (check with `flutter --version`), and an Android or iOS device/emulator.

```bash
git clone https://github.com/adel-mahmoud-elazawy/Metro-App.git
cd Metro-App
flutter pub get
flutter run
```

No API keys or `.env` file are needed, and the app ships no image or font assets — the metro data, station lists and fare tiers are plain Dart constants in `lib/data/metro_data.dart`.

Platform notes:

- **Android**: location permissions are already declared in `android/app/src/main/AndroidManifest.xml`, along with the `<queries>` entries for `geo:` and `https` links.
- **iOS**: `NSLocationWhenInUseUsageDescription` is set in `ios/Runner/Info.plist`.
- If you deny location permission (or run on an emulator without GPS), the map button still works and opens central Cairo with a message saying so.

## Project structure

```
lib/
  main.dart                     app entry point, Material 3 theme, starts at SplashScreen
  data/
    metro_data.dart             lines, station lists, area aliases, fare tiers
  services/
    metro_service.dart          route planning (BFS), fare calculation, station matching
    location_service.dart       geolocation and Google Maps handoff
  screens/
    splash_screen.dart          animated splash, moves to onboarding after 2s
    onboarding_screen.dart      three onboarding pages
    login_screen.dart           email/password login
    register_screen.dart        account creation
    home_page.dart              trip planner, summary stats, route timeline
    nearest_station_page.dart   area → nearest station search
    route_details_page.dart     directions per leg, all stations, fare table
  widgets/
    line_badge.dart             coloured line chips (L1–L4)
    route_timeline.dart         vertical route with station dots
    stat_card.dart              stops / time / price tiles
    station_field.dart          station text field with icon
test/
  metro_service_test.dart       routing, fares and station matching
  widget_test.dart              home screen smoke test
```

`lib/metro.dart` and `lib/metro_simple.dart` are standalone command-line prototypes of the routing logic (they read two stations from stdin and print the route in Arabic). The app does not import them; they are kept as scratch work.

## How it works

- **Routing** — `MetroService` builds an adjacency graph from the line station lists and runs a breadth-first search for the shortest path between the two resolved stations. The path is then cut into legs: consecutive station pairs are matched to the line(s) that serve them, and where several lines share a section it prefers the line that covers the longest upcoming stretch of the path, so a trip doesn't switch lines needlessly.
- **Fares** — `calculateTicket(stops)` walks the `fareTiers` list and returns the first tier whose `maxStops` covers the trip.
- **Station matching** — `resolveStation` tries, in order: an exact station name, an exact area/landmark alias, a station name contained in the query (or vice versa), an area alias contained in the query, then a typo-tolerant match within an edit distance of 1–2.
- **Maps** — `LocationService` asks geolocator for the current position with a 20-second limit and falls back to the last known position, then opens a `geo:` URI where available or a Google Maps URL otherwise.

## Tests

```bash
flutter test
```

`test/metro_service_test.dart` covers direct trips, trips with a transfer, area-name resolution, the shared trunk between Line 3 and Line 4, end-to-end trips, same-station trips, unknown stations, every fare tier boundary, and nearest-station matching (English, Arabic, exact and typo'd). `test/widget_test.dart` checks that the home screen renders its planner.

## Screenshots

_Screenshots go here._ Drop images into a `docs/screenshots/` folder and reference them like this:

```markdown
| Home | Nearest station | Route details |
| --- | --- | --- |
| ![Home](docs/screenshots/home.png) | ![Nearest station](docs/screenshots/nearest.png) | ![Route details](docs/screenshots/details.png) |
```

## Notes and limitations

- The metro data is a static snapshot: station lists, area aliases and fare tiers are edited by hand in `lib/data/metro_data.dart`. There is no live feed, so new stations or fare changes need a code change.
- The network model is simplified: Line 3 and Line 4 are modelled as sharing one trunk of 23 stations from Adly Mansour to Kit-Kat, each with its own branch at the end. It is enough for routing, but it is not a complete map of the network.
- UI strings are hardcoded and currently mixed — onboarding and the auth screens are in Arabic, the planner and route screens are in English. There is no `intl` / localisation setup yet and no language switch.
- Login and register post to an external auth API that is not part of this repository, and no token is stored afterwards; the screens are UI-complete but the app does not yet have a real session or user data behind them.
- Estimated travel time is a flat 2 minutes per stop and does not account for waiting, interchanges or line-specific timings.

