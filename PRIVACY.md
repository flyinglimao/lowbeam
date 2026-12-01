# 隱私權政策 · Privacy Policy · プライバシーポリシー

Lowbeam (`com.flyinglimao.lowbeam`) · 開發者 / Developer / 開発者：flyinglimao

生效日期 / Effective / 施行日：2026-12-01

[正體中文](#正體中文) · [English](#english) · [日本語](#日本語)

## 正體中文

Lowbeam 沒有網路權限。開發者不會收到你的任何資料，App 內沒有廣告或分析工具。

### 存取的資料與用途

| 資料 | 用途 |
| --- | --- |
| 系統的流量統計（各應用、行動網路或 Wi-Fi、是否漫遊） | 依你的設定計算用量 |
| 已安裝應用的名稱、套件名稱與圖示 | 讓你選擇要計算哪些應用，並對應流量 |
| SIM 資訊（卡槽、名稱、電信商與其代碼） | 選擇 SIM，提醒可能已換卡 |
| IMSI（用戶識別碼），只在指定單一 SIM 時使用 | 查詢該 SIM 的流量 |

IMSI 有兩種取得方式：

- **透過 Shizuku：** App 讀取後暫存在記憶體（一分鐘內重複使用），設定裡只儲存由它計算出的雜湊值。
- **手動輸入：** 原樣儲存在 App 的私有儲存空間，App 沒有另外加密。

### 通知

你為某組設定開啟「用量提醒」後，Lowbeam 會約每 15 分鐘在背景讀取一次該設定的用量，達到你設定的比例時在你的裝置上顯示通知。通知需要你允許（Android 13 起）；不允許時不會顯示，其他功能不受影響。為了讓排程在重開機後繼續，App 會申請開機完成的權限。檢查與通知都只在裝置上進行，不傳送任何資料。

### 儲存

下列資料只存在你的裝置上：觀察設定（名稱、期間、時區、條件、所選應用、SIM 名稱與識別值）、你儲存的 SIM（名稱與 IMSI）、顯示偏好（流量單位、語言）以及桌面 widget 的對應關係、額度提醒的紀錄（每組設定上次提醒的期間與門檻）。資料放在 Android 為每個 App 隔離的私有空間，不納入雲端備份或裝置轉移。

### 分享

不分享、不販售、不傳送任何資料。桌面 widget 會在你的桌面顯示設定名稱與用量。App 內的連結由瀏覽器開啟，適用該網站的政策。

分享連結只在你按「複製分享連結」時產生，內容是觀察名稱、期間、額度、時區和篩選條件，不含 SIM、IMSI 或指定的應用。網站（`lowbeam.limaois.me`，包含首頁和分享連結的網頁）沒有分析工具，架在 GitHub Pages；GitHub 可能記錄訪客的 IP 位址等連線資料。`#` 後面的方案內容不會由瀏覽器送給網站伺服器；你把連結傳給別人時，收到的人和傳送用的服務看得到它。

### 保留與刪除

資料保留到你刪除為止。你可以在 App 內刪除個別設定或已儲存的 SIM；清除 App 資料或解除安裝會刪除 Lowbeam 儲存的全部資料。流量統計由 Android 保存，不受上述操作影響。權限可隨時在系統設定中撤銷。

### 聯絡與變更

問題請透過 [GitHub Issues](https://github.com/flyinglimao/lowbeam/issues) 提出（內容公開，請勿填寫 IMSI 或其他個人資料）。政策變更會更新在本頁。

## English

Lowbeam has no internet permission. The developer receives none of your data. The app contains no ads or analytics.

### Data accessed and why

| Data | Purpose |
| --- | --- |
| The system’s data usage statistics (per app, mobile or Wi-Fi, roaming) | Calculate usage for your watches |
| Names, package names and icons of installed apps | Let you choose which apps to count and match traffic to them |
| SIM information (slot, name, carrier and carrier codes) | Choose a SIM and warn that it may have been swapped |
| IMSI (subscriber identity), only when you pick a single SIM | Query that SIM’s usage |

The IMSI is obtained in one of two ways:

- **Through Shizuku:** it is read and kept in memory (reused for up to a minute). Only a hash derived from it is saved in your settings.
- **Entered manually:** it is saved as entered in the app’s private storage. The app does not add its own encryption.

### Notifications

If you turn on a usage alert for a watch, Lowbeam reads that watch’s usage in the background about every 15 minutes and shows a notification on your device when it reaches the percentage you chose. Notifications need your permission (Android 13 and later); without it nothing is shown and everything else works as before. The app also requests the boot-completed permission so the schedule continues after a restart. The checks and notifications happen on your device only and send no data anywhere.

### Storage

The following stays on your device: watches (name, period, time zone, filters, selected apps, SIM name and identifier), your saved SIMs (name and IMSI), display preferences (data unit, language) and home-screen widget assignments and alert records (the period and threshold last alerted for each watch). It is kept in the private storage Android isolates for each app and is excluded from cloud backup and device transfer.

### Sharing

No data is shared, sold or transmitted. Home-screen widgets show watch names and usage on your home screen. Links in the app open in your browser and are covered by those sites’ policies.

A share link is created only when you tap “Copy share link”. It contains the watch’s name, period, allowance, time zone and filters, but no SIM, IMSI or selected apps. The website (`lowbeam.limaois.me`, including the home page and the share-link page) has no analytics and is hosted on GitHub Pages; GitHub may log visitors’ IP addresses and similar connection data. Your browser doesn’t send the plan after `#` to the web server; people and services you send the link through can see it.

### Retention and deletion

Data is kept until you delete it. You can delete individual watches and saved SIMs in the app. Clearing the app’s data or uninstalling it removes everything Lowbeam has stored. Usage statistics are kept by Android and are not affected. You can revoke permissions in system settings at any time.

### Contact and changes

Contact us through [GitHub Issues](https://github.com/flyinglimao/lowbeam/issues). Issues are public, so don’t include your IMSI or other personal data. Changes to this policy are published on this page.

## 日本語

Lowbeam にはインターネット権限がありません。開発者がデータを受け取ることはありません。広告や分析ツールは含まれていません。

### アクセスするデータと目的

| データ | 目的 |
| --- | --- |
| システムの通信量統計（アプリ別、モバイルまたは Wi-Fi、ローミング） | 観察設定に応じた通信量の計算 |
| インストール済みアプリの名前、パッケージ名、アイコン | 集計するアプリの選択と通信量の対応付け |
| SIM の情報（スロット、名前、事業者と事業者コード） | SIM の選択、SIM 交換の可能性の通知 |
| IMSI（加入者識別番号）。特定の SIM を指定する場合のみ | その SIM の通信量の照会 |

IMSI の取得方法は2つあります。

- **Shizuku 経由：** 読み取ってメモリに保持します（最大1分間再利用）。設定には IMSI から計算したハッシュ値のみを保存します。
- **手動入力：** 入力した値のままアプリの専用領域に保存します。アプリ独自の暗号化は行いません。

### 通知

観察設定で「使用量のお知らせ」をオンにすると、Lowbeam は約 15 分ごとにバックグラウンドでその設定の使用量を読み取り、選んだ割合に達したら端末に通知を表示します。通知には許可が必要です（Android 13 以降）。許可しない場合は表示されませんが、ほかの機能には影響しません。再起動後もスケジュールを続けるため、起動完了の権限を申請します。確認と通知は端末内だけで行われ、データは送信されません。

### 保存

次のデータは端末内にのみ保存します：観察設定（名前、期間、タイムゾーン、条件、選択したアプリ、SIM の名前と識別値）、保存した SIM（名前と IMSI）、表示設定（単位、言語）、ウィジェットの割り当て、お知らせの記録（観察設定ごとに最後に通知した期間としきい値）。Android がアプリごとに分離する専用領域に保存され、クラウドバックアップや端末間の移行の対象外です。

### 共有

データの共有、販売、送信は行いません。ホーム画面のウィジェットには設定名と通信量が表示されます。アプリ内のリンクはブラウザで開き、各サイトのポリシーが適用されます。

共有リンクは「共有リンクをコピー」を押したときだけ作成されます。観察設定の名前、期間、容量、タイムゾーン、条件が含まれ、SIM、IMSI、指定したアプリは含まれません。ウェブサイト（`lowbeam.limaois.me`、トップページと共有リンクのページ）に分析ツールはなく、GitHub Pages で公開しています。GitHub が訪問者の IP アドレスなどの接続情報を記録する場合があります。`#` より後のプラン内容は、ブラウザからウェブサーバーに送信されません。リンクを送った相手や送信に使うサービスは内容を確認できます。

### 保持と削除

データは削除するまで保持されます。観察設定や保存した SIM はアプリ内で個別に削除できます。アプリのデータ消去またはアンインストールで、Lowbeam が保存したデータはすべて削除されます。通信量の統計は Android が保持するもので、影響を受けません。権限はいつでもシステム設定で取り消せます。

### お問い合わせと変更

お問い合わせは [GitHub Issues](https://github.com/flyinglimao/lowbeam/issues) へお願いします。内容は公開されるため、IMSI などの個人情報は記載しないでください。本ポリシーの変更はこのページで公開します。
