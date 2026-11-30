# Third-party notices / 第三方元件授權

Lowbeam itself is licensed under **GPL-3.0-only** (see [LICENSE](LICENSE)).
本專案本身以 GPL-3.0-only 釋出（見 [LICENSE](LICENSE)）。

This file lists the components that are bundled into the app or whose code the app adapts.
Licenses of Dart/Flutter packages are collected automatically by Flutter at build time and are shown in the app under
**About → Open-source licenses**.

## Android (native) side

| Component | License | Notes |
| --- | --- | --- |
| [Shizuku API / provider](https://github.com/RikkaApps/Shizuku-API) `dev.rikka.shizuku:api`, `:provider` (Copyright (c) 2021 RikkaW) | MIT | Full text: [assets/licenses/shizuku-api-MIT.txt](assets/licenses/shizuku-api-MIT.txt) |
| [AndroidX](https://developer.android.com/jetpack/androidx), Kotlin standard library (transitive, pulled in by Flutter / Shizuku) | Apache-2.0 | |

## Adapted work

| Source | License | Notes |
| --- | --- | --- |
| [leekleak/traffic-light](https://github.com/leekleak/traffic-light) | GPL-3.0 | The way `SubscriberIdService.kt` looks up the `TRANSACTION_<method>` binder code (reflection on `IPhoneSubInfo$Stub`, including the `_<digits>` suffix fallback) closely follows `getTransactionCode` in that project, so it is treated as adapted from it. This is the reason Lowbeam as a whole is released under GPL-3.0. The upstream files checked do not say that later GPL versions may be used, so Lowbeam is licensed as version 3 only. Upstream author: [leekleak](https://github.com/leekleak) and contributors. Source: [`TrafficLightShizukuService.kt` at `3037a90`](https://github.com/leekleak/traffic-light/blob/3037a905c1e2debd96335670313c17557c640994/shizukuIntegration/src/main/java/com/leekleak/shizukuintegration/TrafficLightShizukuService.kt). Adapted for Lowbeam (modified) in 2026. No project-specific copyright line was found in that file or in the upstream LICENSE and README. |

## Dart / Flutter packages

Direct dependencies (see `pubspec.yaml`): `flutter`, `flutter_localizations`, `intl`, `material_ui`, `shared_preferences`
(all BSD-3-Clause or similar permissive licenses). Their license texts, and those of their transitive dependencies and the
Flutter engine, are reproduced in the in-app license page.

## Assets

The launcher icon (low-beam headlight) is original artwork of this project and is covered by the project license.
