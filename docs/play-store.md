# Google Play 上架資料

照填用。套件名稱：`com.flyinglimao.lowbeam`

## 商店資訊

| | 名稱（≤30） | 簡短說明（≤80） |
| --- | --- | --- |
| zh-TW | Lowbeam - 流量觀察 | 依帳單週期查看行動網路與 Wi-Fi 用量，不需要網路權限。 |
| en-US | Lowbeam - Data Usage Monitor | Track mobile and Wi-Fi data by billing cycle. No internet permission. |
| ja-JP | Lowbeam - 通信量モニター | 請求サイクルごとにモバイル通信と Wi-Fi の使用量を確認。インターネット権限なし。 |

### 完整說明（zh-TW）

```
依你的期間和條件查看流量。

• 帳單週期、每 N 天、最近幾天或固定區間
• 流量額度與剩餘量
• 行動網路或全部 Wi-Fi
• 可只算漫遊、熱點分享或指定的應用
• 指定單一 SIM（需要 Shizuku 或手動輸入 IMSI）
• 桌面 widget
• 支援安裝前的紀錄（系統保留約 90 天）

沒有網路權限、廣告或分析工具。開放原始碼。
數字來自 Android 的統計，可能與電信帳單不同。
```

### 完整說明（en-US）

```
See your data usage by the period and filters you choose.

• Billing cycle, every N days, last N days or a fixed range
• Data allowance and what’s left
• Mobile data or all Wi-Fi
• Count only roaming, tethering or selected apps
• A single SIM (needs Shizuku or a manually entered IMSI)
• Home-screen widget
• Includes usage from before installation (Android keeps about 90 days)

No internet permission, ads or analytics. Open source.
Numbers come from Android and may differ from your carrier’s bill.
```

### 完整說明（ja-JP）

```
期間と条件を指定して通信量を確認できます。

• 請求サイクル、N 日ごと、直近の日数、固定期間
• データ容量と残量
• モバイルデータまたはすべての Wi-Fi
• ローミング、テザリング、指定アプリのみの集計
• 特定の SIM（Shizuku または IMSI の手動入力が必要）
• ホーム画面ウィジェット
• インストール前の記録も表示（システムの保持期間は約90日）

インターネット権限、広告、分析ツールはありません。オープンソースです。
数値は Android の統計に基づくため、請求額と異なる場合があります。
```

## 圖片素材（在 `play-assets/`）

| 欄位 | 檔案 |
| --- | --- |
| 應用程式圖示 | `icon-512.png` |
| 主題圖片 | `feature-1024x500.png` |
| 手機螢幕截圖（各語言 2 張） | `screenshots/zh-TW-*.png`、`en-US-*.png`、`ja-JP-*.png` |

截圖用 0.4.0 開發版在 1080×1920 模擬器拍攝，用量是測試資料。

## 隱私權政策網址

`https://lowbeam.limaois.me/privacy/`（由 `PRIVACY.md` 產生）

## 資料安全表單

- 是否收集或分享任何必要的使用者資料類型：**否**。資料只在裝置上處理，不傳出裝置。
- 之後若加入網路權限、分析或當機回報工具，要重填。
- 額度提醒用到 `POST_NOTIFICATIONS`（發通知）與 `RECEIVE_BOOT_COMPLETED`（重開機後讓 JobScheduler 的定期檢查繼續）。兩者都不需要另外申報；沒有前景服務、精準鬧鐘或網路。

## QUERY_ALL_PACKAGES 申報

核心功能（Core purpose）：

```
Lowbeam is a data usage monitor. Its core feature reports how much mobile or Wi-Fi data was used, including by apps the user selects. Android’s NetworkStatsManager reports usage by UID, so Lowbeam must enumerate installed packages to show which app each UID belongs to and to let the user pick any app to include in a watch.
```

為什麼較小的查詢範圍不夠（Why less broad methods are insufficient）：

```
Any installed package can consume data, including packages without a launcher icon such as system services and background components. The set is not known in advance, so a static <queries> list cannot cover it, and querying only launcher activities would leave some data usage unnamed and impossible to select. The app list is processed on the device only. The app has no INTERNET permission.
```

## 給審查人員的測試說明（App access）

```
No account or login is needed. On first launch, grant "Usage access", then tap "Get started" and save the first watch. The "Phone" permission is optional (only for picking an inserted SIM from a list). Shizuku is optional and only needed to count a single SIM; all other features work without it.
```
