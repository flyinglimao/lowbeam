# 開發筆記

使用說明見 [README](../README.md)。

> ⚠️ **applicationId 固定為 `com.flyinglimao.lowbeam`，之後不能再改。**
> Android 用 applicationId 認定「同一個 App」。改了它，已安裝的版本無法被更新，
> 使用者會得到另一個全新的 App，原本的設定也會一併消失。
> 它出現在 `android/app/build.gradle.kts`（`applicationId` / `namespace`）與 Kotlin 原始碼的 package 路徑。

## 開發

需要 Flutter（stable）、JDK 17+、Android SDK（platform 37）。

```bash
flutter pub get
flutter analyze
flutter gen-l10n                                      # 改了 lib/l10n/*.arb 之後
flutter test                                          # Dart 單元測試 + widget 測試
(cd android && ./gradlew :app:testDebugUnitTest)      # Kotlin 單元測試
flutter run                                           # 接上手機（debug build）
```

Release build（沒有 `android/key.properties` 時本機會退回 debug key 並印出警告；在 CI 上則直接失敗）：

```bash
flutter build apk --release --build-name 0.1.0 --build-number 100
```

## 簽章

`android/app/build.gradle.kts` 的 release 簽章從 `android/key.properties` 讀取：

```properties
storeFile=upload-keystore.jks      # 相對於 android/app/
storePassword=...
keyAlias=...
keyPassword=...
```

- 檔案**不存在**：本機 release build 退回 debug key 並輸出警告；環境變數 `CI=true` 時 release build 直接失敗。
- `*.jks`、`*.keystore`、`android/key.properties` 都在 `.gitignore` 裡，**不要 commit**。

### 產生 keystore

```bash
keytool -genkeypair -v \
  -keystore lowbeam-release.jks \
  -alias lowbeam \
  -keyalg RSA -keysize 4096 -validity 36500
```

**keystore 與密碼請備份在安全的地方。** 弄丟的話，已安裝的版本就再也無法更新（簽章不同）。

### 設定 GitHub secrets

到 repository 的 Settings → Secrets and variables → Actions，新增四個 repository secret：

| Secret | 內容 |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | keystore 檔案的 base64（單行） |
| `ANDROID_KEYSTORE_PASSWORD` | keystore 密碼 |
| `ANDROID_KEY_ALIAS` | key alias（上面例子是 `lowbeam`） |
| `ANDROID_KEY_PASSWORD` | key 密碼 |

用 [GitHub CLI](https://cli.github.com/) 設定：

```bash
base64 -w0 lowbeam-release.jks | gh secret set ANDROID_KEYSTORE_BASE64      # macOS 用 base64 -i lowbeam-release.jks | tr -d '\n'
gh secret set ANDROID_KEYSTORE_PASSWORD
gh secret set ANDROID_KEY_ALIAS
gh secret set ANDROID_KEY_PASSWORD
```

任何一個缺少，workflow 會在**第一步**就失敗，並指出缺了哪一個。

## 發版

版本號由 tag 決定。`vX.Y.Z` 對應：

- build-name：`X.Y.Z`
- versionCode：`X*10000 + Y*100 + Z`（例如 `v1.2.3` → `10203`）

所以只要版號往上走，versionCode 就一定遞增。Y、Z 必須在 0–99（超過會讓不同版號算出相同的 versionCode，腳本會直接拒絕）。

```bash
git tag v0.1.0
git push origin v0.1.0
```

`.github/workflows/release.yml` 會依序：檢查 secrets → checkout → JDK 17 → Flutter stable → `pub get` →
`flutter analyze` → `flutter test` → 還原 keystore 並產生 `key.properties` →
build universal APK → Kotlin 單元測試 → 用 `apksigner verify --print-certs` 印出簽章指紋 →
檢查 APK 版本與權限（沒有 `INTERNET`、不是 debug key）→
命名為 `lowbeam-vX.Y.Z.apk` 並產生 `.sha256` → build Play 用的 AAB（`--dart-define=PLAY_STORE=true`，不顯示贊助連結），
只上傳成 Actions artifact → 建立 GitHub Release（自動產生 release notes）。上架資料見 [play-store.md](play-store.md)。

**每次發版後，看一下 log 裡的 `SHA-256 digest`：只要和上次一樣，就表示用的是同一把 key。**
指紋不同的 APK 無法覆蓋安裝舊版。

在 Actions 頁面手動執行（`workflow_dispatch`）時，只會建置並上傳 artifact，不會發 Release。
手動執行用 `pubspec.yaml` 的版號。

## 多語系（i18n）

- 語言：正體中文（`zh`，範本）、English（`en`）、日本語（`ja`）。字串在 `lib/l10n/app_*.arb`，用 Flutter 的 `gen-l10n` 產生程式碼到 `lib/l10n/gen/`（已 commit）。
- 跟隨系統時，任何中文（含簡體、香港）都會顯示正體中文；日文顯示日文；其他語言顯示英文。
- 在畫面中使用：`context.l10n.xxx`；不是 Widget 的邏輯函式（例如 `describePeriod`）由呼叫端傳入 `AppLocalizations`。
- 新增或修改字串：先改 `app_zh.arb`（範本，要有 `@key` 的 placeholder 定義），再同步 `app_en.arb`、`app_ja.arb`，最後執行 `flutter gen-l10n`。
- 新增語言：加一個 `app_<語言代碼>.arb`、widget 的 `values-<語言代碼>/strings.xml`、在 `resolveAppLocale`（`lib/l10n/l10n.dart`）與 `android/app/src/main/res/xml/locales_config.xml` 補上該語言。
- 桌面 widget 不經過 Dart，字串在 `android/app/src/main/res/values*/strings.xml`：`values` 是英文（預設）、`values-ja` 是日文，`values-zh` 與 `values-zh-rTW` 是內容相同的兩份正體中文（有單元測試檢查）。換語言後，widget 在下一次更新時套用。
- 原生（Kotlin）端回傳的診斷訊息（例如 Shizuku 的錯誤原因）是英文技術訊息；固定的說明句子都在 Dart 端翻譯。

## 技術選擇

| 項目 | 選擇 | 理由 |
| --- | --- | --- |
| 流量 / SIM / 應用清單 | Kotlin 原生 + `MethodChannel` | 不使用第三方 Flutter 流量套件 |
| 狀態管理 | `ChangeNotifier` + `ListenableBuilder` | 只有一個全域狀態，不需要額外套件 |
| 本地儲存 | `shared_preferences` + 一份 JSON | 資料只有幾組小設定，整份讀寫、不需要查詢或關聯；比 drift（程式碼產生、schema migration）簡單，也沒有原生函式庫的風險。JSON 帶有 `version` 欄位，格式要改時可以遷移。壞掉的資料會被當成空清單，不會讓 App 打不開 |
| UI 套件 | `material_ui`（Flutter 3.50 起 Material 已拆成獨立套件） | `package:flutter/material.dart` 已被標為 deprecated |

### 流量查詢邏輯

- 每組設定可選「行動網路」或「Wi-Fi（全部）」。Wi-Fi 沒有漫遊與 SIM 條件，而且只能看所有 Wi-Fi 合計：
  依個別 Wi-Fi 篩選的 `NetworkTemplate` 是系統元件專用的 API。
- 用 `NetworkStatsManager.querySummary(TYPE_MOBILE 或 TYPE_WIFI, subscriberId, start, end)`，逐一讀取每個 bucket，
  依 `uid` 與 `roaming` 在本地篩選後加總，分別得到下載（rx）、上傳（tx）與合計。
- 刻意**不使用** `queryDetails*` 與 `querySummaryForDevice`：它們回傳的漫遊欄位一律是 `ROAMING_ALL`，無法篩選漫遊。
- 熱點分享 = `UID_TETHERING`、已移除的應用 = `UID_REMOVED`；其他 UID 都當成一般應用，系統 UID（小於 10000）底下的 package 也一樣，在選擇應用畫面裡照一般方式列出、勾選。
- `subscriberId`：全部 SIM 傳 `null`；指定 SIM 用 Shizuku 取得該卡的 IMSI。
- package → UID 用已安裝清單解析；共用同一個 UID 的 package 在選擇畫面合併成一列，勾選任何一個等於勾選整個 UID。

核心（篩選、加總、UID 分組、查詢前置條件判斷）是不依賴 Android 的純 Kotlin（`android/app/src/main/kotlin/.../core/`），有 JVM 單元測試。
Dart 端的期間計算（帳單週期、最近 N 天）在 `lib/logic/period_calculator.dart`，也有單元測試。

## 桌面 widget

可以把觀察設定放到桌面：長按桌面 → 小工具 → Lowbeam，放下去時選要顯示哪一組設定。
一個 widget 顯示一組設定，內容和主畫面的卡片一致但更精簡：名稱、期間說明、合計用量、SIM / 漫遊 / 來源標籤
（不分開寫上傳與下載）。查不到時會用一行字說明原因（需要 Shizuku、找不到這張 SIM…）。

- 最小可縮到寬 3 × 高 1（預設 3 × 2），內容依桌面回報的高度（目前方向）分四級（`core/WidgetLayout.kt`）：
  過矮（< 56dp）只有名稱與大字；一列（< 130dp）加一行說明，優先順序是失敗原因、額度、期間，重置時間與標籤省略，重新整理鈕移到上方（寬度夠才放）；
  兩列是完整內容；三列以上（≥ 260dp）字放大，內容垂直置中。調整大小時 `onAppWidgetOptionsChanged` 會重畫。
- 放到桌面時可選大字顯示「已用量」或「剩餘量」（剩餘量需要設額度，沒設就顯示已用量；超出額度時顯示負值與警示色）。
  大字以外的另一半放在說明那一行，所以兩者不會重複。Android 12 以上長按可重新設定。

- 點 widget 開啟 App；點右下角的圖示只重新整理這一個。
- 系統約每 30 分鐘更新一次（這是 Android 允許的最短間隔），App 重新整理或刪除設定時也會一起通知 widget 更新。
- widget 有三種版面，依桌面回報的大小切換（`WidgetLayout.shape`／`tier`）：橫式（兩列以上，左邊用量、右邊額度進度環）、精簡（一到兩列高，底下一條進度條）、直式（窄而高，環在中間）。每個版面都有「最後更新」時間和重新整理鈕。
- 進度環與進度條是用 Bitmap 畫的（RemoteViews 不能畫圓弧），顏色寫死在 `widget_ring_*`，要在深淺兩種背景上都看得清楚；系統切換深淺色時不會通知 widget，所以不能在更新時才決定顏色。同樣原因，文字的一般色與警示色各用一個 TextView（`w_total` / `w_total_warn`…），不用 `setTextColor`。
- 小工具選單有兩個項目：橫式（預設 3 × 2）與直式（預設 2 × 3，`UsageWidgetTallProvider`），差別只在預設大小和預覽圖；版面一律依實際大小決定，所以拉大小後會自動換版。預覽圖是在模擬器截下來的（`res/drawable-nodpi/widget_preview_*.png`，圓角外透明）；改了外觀要重截，否則選單裡的預覽會和實際不同。
- 每個 widget 有自己的顯示設定（`core/WidgetOptions.kt`，存在 `lowbeam_widget_bindings` 的 `o<id>`）：預設 Auto（依大小省略放不下的）、Full（一律全部顯示）、Compact（只留用量、額度與更新時間），進階可自選期間、額度行、標籤、最後更新時間（= Custom）。Auto 以外的設定不會因為太小而省略項目；失敗訊息一律顯示。設定在 `WidgetConfigActivity`（放到桌面或重新設定時）。
- RemoteViews 只能用 layout 白名單裡的 view，純 `View` 不行（會整個顯示「無法載入 widget」），要撐開空間用 `LinearLayout`。
- widget 的更新：App 重新整理、每 15 分鐘的定期工作（`AlertScheduler`，有提醒或桌面上有 widget 就會排程）、系統的 30 分鐘 `updatePeriodMillis`（備援）、點 widget 的重新整理。Android 不允許沒有前景服務就即時更新，所以不會比 15 分鐘更頻繁。
- widget 在 App 沒開的時候自己讀取同一份設定與 SIM 清單，並自己計算期間，所以期間計算（帳單週期、最近 N 天、時區）在 Kotlin 端有一份和 Dart 端相同規則的實作，各有單元測試。
- 指定 SIM 的設定在 widget 上的規則和 App 相同：用手動輸入的 IMSI 不需要 Shizuku；用 Shizuku 讀的 SIM 則需要 Shizuku 正在執行。
- 設定被刪掉的 widget 會顯示「這組設定已被刪除」，不會顯示別組的數字。
- 進度環與進度條表示「還剩多少」：剛開始是滿的，越用越短，超出額度時整圈變警示色。
- 外觀（`WidgetLook`）可選深淺色（跟隨系統／淺色／深色）與主色（色盤或色相滑桿）。預設外觀不做任何事，沿用 layout 裡由桌面解析的顏色；自訂時由 `WidgetRenderer.skin` 用 `setColorStateList` 同時給淺色與深色兩組。固定深淺色需要 Android 12 以上（更舊的版本背景無法改色，只套用主色）。
- 沒有網路權限、不傳出任何資料；深色模式有對應配色。

## 發布到 Google Play

`.github/workflows/play.yml`，只能手動觸發。它把某個 tag 的 release run 建好的 AAB 上傳到測試軌道；**不能發正式版**。

一次性設定：

1. `gcloud auth login`
2. `bash scripts/setup-play-wif.sh <GCP 專案 ID>`：啟用 API、建立服務帳號與 Workload Identity Federation，並寫入 repository variable `GCP_WIF_PROVIDER`、`PLAY_SERVICE_ACCOUNT`。不會產生 JSON 金鑰。
3. Play Console →「使用者和權限」邀請該服務帳號，只加 Lowbeam，只給查看應用程式資訊和發布到測試軌道的權限。

GitHub 上的 `play` environment 只允許從 `main` 執行，Google 端也只接受這個 repo 的 `play` environment。

每次發版：

1. 打 tag 前更新 `distribution/whatsnew/whatsnew-<語言>`（每個最多 500 字）。上傳用的是該 tag 裡的內容。
2. release run 成功後，到 Actions → play → Run workflow，填 tag 與軌道（預設是封閉測試 `Public Testing`；名稱雖有 Public，它是封閉測試）。只想確認登入和軌道名稱時勾 `check_only`。

AAB 是 Actions artifact，過期後要重跑 release run。

App 在 Play 上還沒發布過任何版本時（草稿 App），`status` 只能選 `draft`，選 `completed` 會失敗（`Only releases with status draft may be created on draft app.`）。上傳後到 Console 送出該版本。

## 方案分享連結

格式：`https://lowbeam.limaois.me/add#v=1&…`（`lowbeam://add#…` 也接受）。解析與產生都在 `lib/logic/plan_link.dart`。

| 參數 | 內容 |
| --- | --- |
| `v` | 固定 `1` |
| `every` / `monthly` / `recent` | 三選一：每 N 天（1–3650）、每月第 N 日（1–31）、最近 N 天 |
| `time` | 重置時刻 `HH:mm`，預設 `00:00` |
| `quota` | 例如 `1GB`、`500MB` |
| `tz` | 例如 `%2B09:00`，必須是時區選單裡有的值 |
| `name` | 最多 40 字 |
| `network` / `roaming` / `source` | 和設定檔相同的值；`source` 不接受 `apps` |

例：`https://lowbeam.limaois.me/add#v=1&name=Japan&every=1&quota=1GB&tz=%2B09:00`

- 連結是外部輸入：任何欄位不合法就整個拒絕；只預先填好編輯畫面，按儲存才新增。
- 不帶 SIM 和指定應用，也沒有「每 N 天」的起算日（預設是最近一次的重置時刻）。固定區間不能分享。
- 網站在 `site/`：首頁（`index.html`、`en/`、`ja/` 三份靜態頁面，共用 `style.css`，改文案要三份一起改）和分享連結頁 `add/`。本機預覽用 `python3 -m http.server -d site`。`privacy/` 是部署時由 `scripts/build-privacy.py` 從 `PRIVACY.md` 產生的（不進版控；本機要看就先跑一次，需要登入過的 `gh`）。推到 `main` 時由 `.github/workflows/pages.yml` 部署。需要：repo 的 Pages 來源設為 GitHub Actions、自訂網域 `lowbeam.limaois.me`、DNS CNAME 指向 `<帳號>.github.io`。
- Android 只有在 `site/.well-known/assetlinks.json` 的指紋和已安裝 App 的簽章相同時，才會直接用 App 開啟 https 連結。換簽署金鑰（含 Play App Signing）要一起更新。

## 編輯畫面：手動與精靈

`lib/ui/config_edit_page.dart` 有兩種排版，共用同一份狀態和欄位，切換時已填的內容不會丟：

- 手動：一頁四張卡片（基本、期間、流量與額度、進階設定）。
- 精靈：四步（範本與名稱、期間、網路與額度、確認）；每一步按「下一步」才驗證該步的欄位。

只有「新增」會採用上次的選擇（`AppController.wizardMode`，預設手動）；編輯既有設定和分享連結一律先用手動。
欄位外觀統一放在 `lib/ui/widgets/form_kit.dart`（標籤在上、說明在下、單位放欄位裡當後綴；選項少用分段按鈕，多或需要說明用 `OptionTile`），新增欄位請用這些元件。
提醒門檻是一顆顆可移除的晶片（至少留一個、最多 `kAlertMaxThresholds` 個），不是逗號分隔的文字欄。

## 時區

每組設定可以指定時區（編輯畫面的「進階設定」區塊），預設是「裝置時區」。
例如手機在台灣、用日本門號，把時區設成 UTC+09:00，帳單週期的「每月 1 日 00:00 重置」就是日本時間的 00:00；
固定區間輸入的時間、卡片與選擇應用畫面上顯示的日期，也都用這個時區。卡片上會標示 `（UTC+09:00）`。

- 用**固定的 UTC 偏移**，不含夏令時間：日本、台灣、韓國、中國等沒有夏令時間的地區沒有問題；
  實施夏令時間的地區，請依目前的偏移選擇（換季時要自己改）。
- 查詢本身用的是絕對時間，時區只影響「週期從哪一刻開始」與畫面顯示。

## 已知限制
- **短週期的誤差比較明顯**：Android 17 模擬器上 2 小時的格子對齊 UTC 偶數整點（實機未驗證）。重置時刻落在格子中間時（例如 UTC+9 的 00:00），那一格會按比例分給前後兩天。
- **數字不會和電信業者的帳單完全一致**：業者是否算入封包標頭、每段連線怎麼進位、怎麼切計費日，都和手機端記錄不同；即使進位方式選對了也會有出入。

- **2 小時粒度**：系統按時段分格記錄流量（一格大約 2 小時）。`querySummary` 對只重疊一部分的格子**按時間比例分攤**
  （整格計入的是 `queryDetails*`，本 App 沒有用）。進行中的那一格以「現在」為格尾（`if (curEnd > now) curEnd = now`），
  所以查到現在時最新用量不會被打折；只有起點或過去的終點落在格子中間時才是估算值。起點落在格子交界時不需要估算。
  依據是 AOSP 的 [`NetworkStatsHistory.getValues`](https://android.googlesource.com/platform/packages/modules/Connectivity/+/refs/heads/main/framework-t/src/android/net/NetworkStatsHistory.java)；舊版系統與廠商版本沒有另外確認。
  在 Android 17 模擬器上，分 App（UID）統計的 `bucketDuration` 是 7200 秒；新流量不用等滿一格，下一次查詢就看得到。
- **資料保留期間**：系統只保留約 90 天。開始時間早於 90 天前的設定會標示「資料可能不完整」。
- **漫遊依系統判定**：App 只是照系統當時記錄的標記來篩選，不做任何推測。標記不明（`ROAMING_ALL`）的區塊在篩選漫遊時不計入。
- **指定 SIM 需要 Shizuku**，而且（非 root 的情況下）Shizuku 在手機重新開機後需要重新啟動。
- 沒有任何已安裝 package 對應的系統 UID（例如 root、DNS 解析等）不會出現在選擇應用畫面，它們的流量只會算在「全部」裡。
- 與其他 package 共用 UID 的應用，用量是整個 UID 的總和，無法再細分。
- SIM 識別來自 IMSI；eSIM 換 profile 後 IMSI 會變，等同換了一張卡。
- **流量進位可以切換**（選單 →「流量單位」）：預設 1 GB = 1024 MB；也可以改成 1 GB = 1000 MB（Android 系統設定頁的算法）。各家業者的換算方式不盡相同，有些用 1024（例如 Verizon、mineo 的說明），多數日本業者的方案說明沒有寫明；要以業者 App 顯示的數字對照。
- 只處理主要使用者（user 0）的應用；工作資料夾等其他使用者的 UID 會被視為其他來源，不會出現在應用清單。

## 指定 SIM 與 Shizuku

Android 10 以後，一般 App 讀不到 SIM 的訂閱者識別碼（`subscriberId`），而用單一 SIM 查詢流量需要它。
所以「指定一張 SIM」要靠 [Shizuku](https://shizuku.rikka.app/)：App 透過 Shizuku 以 shell 身分向系統讀取 SIM 的識別資料。

- 選「全部 SIM」不需要 Shizuku。
- Shizuku 沒安裝 / 沒執行 / 沒授權時：
  - 編輯畫面裡指定 SIM 的選項會停用，並說明原因；
  - 已經指定 SIM 的卡片會顯示「需要 Shizuku」。**不會偷偷改成全部 SIM 的數字**（這個行為有單元測試）。
### 不想用 Shizuku：新增 SIM（手動輸入 IMSI，只要輸入一次）

編輯畫面的 SIM 區有「新增 SIM（手動輸入 IMSI）」。IMSI 是 SIM 的用戶識別碼，系統的流量統計就是靠它區分是哪一張卡；
被限制的是「App 取得 IMSI」，而不是「用 IMSI 查統計」，所以自己輸入一次，之後就不需要 Shizuku。

- **存在 App 內的「已儲存的 SIM」清單**（名稱 + IMSI，只存一份）。觀察設定只記「用哪一張」，所以每組設定都能直接選，不用重複輸入；
  之後改名或改 IMSI，所有參照它的設定一起生效。清單裡的 SIM 旁邊有編輯鈕，可以修改或刪除；
  刪除時如果有設定在用，會先提醒有幾組。被刪掉的 SIM，設定的卡片會顯示「這張 SIM 已被刪除」，**不會**退回全部 SIM。
- 找 IMSI：沒有所有手機通用的位置。可以試撥號輸入 `*#*#4636#*#*` →「手機資訊」、「設定 → 關於手機 → SIM 卡狀態」，或問電信業者；依廠牌不一定有。找不到就只能用 Shizuku。
- 輸入後可以按「驗證」：用這個 IMSI 查近 90 天，查到流量就代表輸入正確、系統也接受。查到 0 B 可能是輸入錯誤，也可能那張卡近 90 天沒用過數據。
- IMSI 原值只存在本機（App 資料夾，不參與備份），不會傳出去（App 沒有網路權限）。
- 限制：沒有 Shizuku 就沒辦法知道 IMSI 對應哪個插槽，所以只能做簡化的換卡偵測：
  IMSI 開頭的國碼 + 電信代碼，和目前插著的所有 SIM 都對不上時，卡片會提醒「可能已經換卡」。
  同一家電信的兩張卡無法用這個方式區分。
- 此方式是否在所有機型上都能查到資料，需要實機驗證（用「驗證」按鈕確認）。

- 指定 SIM 的設定存的是由 IMSI 算出的**雜湊識別**（不存 IMSI 原值），外加儲存當下的顯示名稱。那張卡不在了，卡片會顯示「找不到這張 SIM」。
- 讀不到識別碼時，畫面會顯示具體原因（例如 Shizuku 服務逾時、系統回傳空值）。

## Shizuku 設定與實作

只有要「指定單一張 SIM」才需要，其他功能都用不到。

1. 安裝 Shizuku（[官網](https://shizuku.rikka.app/) 有 Google Play 與 GitHub 的下載連結）。
2. 啟動 Shizuku。Android 11 以上可以用「無線偵錯」直接在手機上啟動；也可以用 adb 或 root。
   步驟請看 Shizuku 的 App 內說明。
3. 打開 Lowbeam →「權限與 Shizuku」→ 按 Shizuku 那一欄的「允許」，在跳出的對話框按允許。
4. 回到編輯畫面，SIM 清單裡的選項就會啟用。

如果之前選了「拒絕且不再詢問」，要打開 Shizuku，到授權管理裡手動允許 Lowbeam。

實作上，Lowbeam 透過 Shizuku 的 UserService 在 shell 身分的程序裡，直接對 `iphonesubinfo` 做 binder transaction
（`getSubscriberIdForSubscriber`）；transaction code 在執行時從
`IPhoneSubInfo$Stub` 讀取，所以不綁定 Android 版本。做法參考開源專案
[leekleak/traffic-light](https://github.com/leekleak/traffic-light)（**GPL-3.0**）。
`SubscriberIdService.kt` 裡查找 transaction code 的那段寫法和它非常接近，視為改寫自該專案，所以 Lowbeam 整體以 GPL-3.0-only 釋出（見 [LICENSE](../LICENSE)）。

## 專案結構

```
lib/
  models/watch_config.dart      資料模型與 JSON
  logic/period_calculator.dart  期間計算（帳單週期、最近 N 天…）
  logic/format.dart             流量與日期的顯示格式
  data/native_api.dart          與 Kotlin 溝通的介面（MethodChannel）
  data/config_store.dart        shared_preferences 儲存
  state/app_controller.dart     重新整理、增刪改
  l10n/                         多語系字串（arb）與產生的程式碼
  ui/                           主畫面、編輯、選擇應用、權限引導、關於
android/app/src/main/kotlin/com/flyinglimao/lowbeam/
  core/                         純 Kotlin：篩選加總、UID 分組、查詢前置條件、widget 的期間計算與內容
  widget/                       桌面 widget（provider、設定 Activity、畫面）
  platform/                     Android 與 Shizuku 的實作
  NativeChannel.kt              MethodChannel 入口
scripts/version-from-tag.sh     tag → build-name / versionCode
```
