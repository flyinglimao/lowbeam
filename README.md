# Lowbeam

**正體中文** · [English](README.en.md) · [日本語](README.ja.md)

[![License: GPL v3](https://img.shields.io/badge/license-GPL--3.0--only-blue.svg)](LICENSE)
[![Sponsor](https://img.shields.io/badge/sponsor-GitHub%20Sponsors-ea4aaa?logo=githubsponsors)](https://github.com/sponsors/flyinglimao)

**這個月用了多少流量？照你自己的算法來看。**

Lowbeam 是 Android 的流量查看工具。設好你在意的期間和條件，打開 App 或看一眼桌面小工具，就知道用了多少。
它沒有網路權限，也沒有廣告和分析工具；查看流量不會再花你的流量。

**網站：** [lowbeam.limaois.me](https://lowbeam.limaois.me/)

<p align="center">
  <img src="docs/play-assets/screenshots/zh-TW-1.png" width="270" alt="主畫面">
  <img src="docs/play-assets/screenshots/zh-TW-2.png" width="270" alt="編輯畫面">
</p>

## 你可以用它來

- **跟著帳單週期算**：設定每月幾號幾點重置。也可以看最近幾天，或指定一段時間。
- **旅遊方案也能算**：每 N 天重置，例如一天 1 GB。
- **知道還剩多少**：填入流量額度，就會顯示剩餘或超出的量。
- **快用完時通知**：用量達到額度的指定比例（例如 80%）就跳出通知，也可以設成消不掉的通知。
- **套用和分享方案**：用內建範本快速建立，或把設定分享成連結。
- **看行動網路或 Wi-Fi**：Wi-Fi 是所有網路的合計。
- **只看想看的部分**：漫遊、熱點分享，或指定的幾個 App。
- **分開看 SIM**：只計算其中一張。需要搭配 [Shizuku](https://shizuku.rikka.app/)，或手動輸入一次 SIM 的 IMSI。
- **出國也對得上**：每組觀察可以用不同時區。
- **放在桌面**：用小工具直接看用量。
- **回頭查**：安裝前的用量也看得到，Android 大約保留 90 天。

可以同時建立多組觀察。介面有正體中文、English 和日本語。

## 安裝

需要 Android 8.0 以上。

1. 到 [最新版本](https://github.com/flyinglimao/lowbeam/releases/latest) 下載 APK 並安裝。手機詢問時，允許安裝這個來源的 App。
2. 打開 Lowbeam，依畫面提示允許「查看使用情況」權限（「電話」權限是選用，只有要從插著的 SIM 挑一張時才需要）。
3. 建立第一組觀察。

## 報名 Google Play 測試

Google Play 版開放報名測試。你需要一支 Android 手機和 Google 帳號，並希望你能連續參加至少 14 天。

**[加入測試群組](https://groups.google.com/g/lowbeam-testing/about)**：請使用手機上 Google Play 登入的帳號。加入群組後，還要開啟[測試頁面](https://play.google.com/apps/testing/com.flyinglimao.lowbeam)按「成為測試人員」，才能從 Google Play 下載。

## 數字準不準？

數字來自 Android 自己的統計，和電信帳單可能不同，扣量請以電信業者為準。
Android 約每 2 小時記一格；期間的起點或過去的終點落在一格中間時，那一格是估算值。
如果和系統設定裡的數字差了一些，可以到選單的「流量單位」切換 1 GB = 1024 MB 或 1000 MB。

## 隱私

流量紀錄和你的設定只在手機裡處理。詳見[隱私權政策](PRIVACY.md)。

## 回饋與支持

遇到問題、想要新功能或發現翻譯不順，歡迎[開 Issue](https://github.com/flyinglimao/lowbeam/issues)。
Lowbeam 免費提供。覺得好用的話，可以透過 [GitHub Sponsors](https://github.com/sponsors/flyinglimao) 贊助。

## 開放原始碼

以 [GPL-3.0-only](LICENSE) 授權釋出，使用到的元件見[第三方授權](THIRD_PARTY_NOTICES.md)。想自己編譯或參與開發，請看[開發筆記](docs/development.md)。
