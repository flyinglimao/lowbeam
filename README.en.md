# Lowbeam

[正體中文](README.md) · **English** · [日本語](README.ja.md)

[![License: GPL v3](https://img.shields.io/badge/license-GPL--3.0--only-blue.svg)](LICENSE)
[![Sponsor](https://img.shields.io/badge/sponsor-GitHub%20Sponsors-ea4aaa?logo=githubsponsors)](https://github.com/sponsors/flyinglimao)

**How much data have you used? Count it your way.**

Lowbeam is a data usage viewer for Android. Pick the period and conditions you care about, then check the app or its home-screen widget.
It has no internet permission, ads or analytics, so checking your usage doesn’t use up more data.

**Website:** [lowbeam.limaois.me](https://lowbeam.limaois.me/en/)

<p align="center">
  <img src="docs/play-assets/screenshots/en-US-1.png" width="270" alt="Home screen">
  <img src="docs/play-assets/screenshots/en-US-2.png" width="270" alt="Editor">
</p>

## What you can do

- **Follow your billing cycle:** choose the day and time it resets. Or view the last few days or a fixed range.
- **Count travel plans:** reset every N days, such as 1 GB a day.
- **See what’s left:** enter an allowance to see how much remains or how far over you are.
- **Get warned before it runs out:** a notification when usage reaches a percentage of the allowance, such as 80%. It can be set to stay on screen.
- **Use and share plans:** start from a template, or share a watch as a link.
- **Check mobile data or Wi-Fi:** Wi-Fi is the total across all networks.
- **Narrow it down:** roaming, tethering, or just the apps you choose.
- **Separate your SIMs:** count only one of them. This needs [Shizuku](https://shizuku.rikka.app/), or the SIM’s IMSI entered once.
- **Match time zones when abroad:** each watch can use its own.
- **Put it on your home screen:** see usage in a widget.
- **Look back:** usage from before you installed the app is there too. Android keeps about 90 days.

You can create several watches. Available in 正體中文, English and 日本語.

## Install

Requires Android 8.0 or later.

1. Download the APK from the [latest release](https://github.com/flyinglimao/lowbeam/releases/latest) and install it. When your phone asks, allow installs from that source.
2. Open Lowbeam and follow the prompts to grant “Usage access” and “Phone”.
3. Create your first watch.

## Join the Google Play test

Sign up to test the Google Play version. You need an Android phone and a Google account, and we hope you can stay in for at least 14 days in a row.

**[Join the testing group](https://groups.google.com/g/lowbeam-testing/about)** with the account you use on Google Play on your phone. The test invitation link will be posted here when it opens.

## How accurate is it?

The numbers come from Android’s own statistics and may differ from your carrier’s bill, which is what counts against your plan.
Android records usage in blocks of about 2 hours. If a period starts, or ended in the past, partway through a block, that block is estimated.
If they differ from your system settings, try “Data units” in the menu to switch between 1 GB = 1024 MB and 1000 MB.

## Privacy

Your usage records and settings are processed on your phone. See the [privacy policy](PRIVACY.md#english).

## Feedback and support

Found a problem, want a feature or spotted an awkward translation? [Open an issue](https://github.com/flyinglimao/lowbeam/issues).
Lowbeam is free. If you find it useful, you can support it through [GitHub Sponsors](https://github.com/sponsors/flyinglimao).

## Open source

Released under [GPL-3.0-only](LICENSE). See the [third-party notices](THIRD_PARTY_NOTICES.md). To build it or contribute, see the [development notes](docs/development.md) (in Chinese).
