# Lowbeam

[正體中文](README.md) · **English** · [日本語](README.ja.md)

[![License: GPL v3](https://img.shields.io/badge/license-GPL--3.0--only-blue.svg)](LICENSE)
[![Sponsor](https://img.shields.io/badge/sponsor-GitHub%20Sponsors-ea4aaa?logo=githubsponsors)](https://github.com/sponsors/flyinglimao)

A personal **data usage watcher** for Android (Flutter + Kotlin), mainly for mobile data.

Create any number of "watches" (a period + conditions) and the home screen shows one card per watch with the **mobile-data** or **Wi-Fi** usage under those conditions. Wi-Fi is counted as all networks combined.
No live speed meter and no notifications. A compact home-screen widget is included.

- Android only. `minSdk 26`, `targetSdk 37`. Material 3.
- UI languages: 正體中文, English, 日本語 (follows the system by default; change it under “Language” in the menu. On Android 13+ this stays in sync with the system’s per-app language).
- **No `INTERNET` permission** (checked in CI for release APKs). The app never connects to the network and never sends anything out.
- Sideload only (not on Google Play), hence the `QUERY_ALL_PACKAGES` permission used to list installed apps.

## Features

- **Watches** — add, edit, duplicate, delete
  - Name
  - Period (pick one): fixed range · billing cycle (resets on day N at HH:mm; the last day of the month is used if N is larger) · last N days
  - Time zone per watch (fixed UTC offset), handy when using a foreign SIM abroad
  - Roaming: all / roaming only / non-roaming only
  - Traffic source: all / exclude tethering / tethering only / selected apps (stored by package name)
  - SIM: all SIMs / a specific SIM (read via Shizuku, or enter the IMSI manually once)
- **Home screen** — one card per watch; refreshed on open, on resume, by pull-to-refresh or the refresh button, and every 30 seconds while the app is on screen (queries read on-device statistics and use no network data). If a number can't be read (SIM missing, Shizuku not running, permission missing), the card says why.
- **App picker** — search, special items (tethering, uninstalled apps), usage per app for the watch's period.
- **Permission guide** — shown on first launch or when a required permission is missing.

### Specific SIMs: Shizuku or manual IMSI

Since Android 10, regular apps can't read a SIM's subscriber ID, which per-SIM queries need.

- **Shizuku** (optional): Lowbeam reads the identifier through Shizuku as the shell user.
- **Manual IMSI** (no Shizuku): enter the IMSI once under "Add a SIM"; it is saved in the app and every watch can pick it. The "Verify" button queries the last 90 days to confirm it works. The raw IMSI is stored only on the phone (excluded from backups).
- "All SIMs" needs neither.

## Known limitations

- Android records usage in ~2-hour blocks. A block only partly inside a period is pro-rated by time, so numbers at the very start/end of a period are estimates.
- Android keeps only ~90 days of statistics; watches that start earlier are marked "Data may be incomplete".
- Whether traffic counts as roaming is Android's own flag; Lowbeam doesn't guess.
- Data units are switchable (menu → “Data units”): 1 GB = 1024 MB by default, or 1000 MB like Android’s system settings. Carriers differ, so numbers won’t exactly match your bill.
- Only the primary user (user 0) is handled.

## Development

Requires Flutter (stable), JDK 17+, Android SDK (platform 37).

```bash
flutter pub get
flutter gen-l10n                                      # after editing lib/l10n/*.arb
flutter analyze
flutter test
(cd android && ./gradlew :app:testDebugUnitTest)      # Kotlin unit tests
flutter run
```

Releases are built by `.github/workflows/release.yml` when a `vX.Y.Z` tag is pushed (signing secrets are required; see the signing and release sections of the [Chinese README](README.md)).

### Translations

Strings live in `lib/l10n/app_zh.arb` (template, Traditional Chinese), `app_en.arb` and `app_ja.arb`. Edit all three, then run `flutter gen-l10n`. To add a language, add an ARB file and register it in `resolveAppLocale` (`lib/l10n/l10n.dart`) and `android/app/src/main/res/xml/locales_config.xml`. Translation fixes are very welcome — open a PR or an issue.

## Privacy

See the [privacy policy](PRIVACY.md#english).

## License

Lowbeam is released under the **GNU General Public License v3.0 only (GPL-3.0-only)** — see [LICENSE](LICENSE). Third-party components and their licenses are listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and in the app under **About → Open-source licenses**.

The way `SubscriberIdService.kt` looks up the binder transaction code closely follows [leekleak/traffic-light](https://github.com/leekleak/traffic-light) (GPL-3.0), so it is treated as adapted from it.

## Sponsor

Lowbeam is a free, personally developed app. If it is useful to you, you can support it through [GitHub Sponsors](https://github.com/sponsors/flyinglimao) — entirely optional.
Bug reports and suggestions: [Issues](https://github.com/flyinglimao/lowbeam/issues).
