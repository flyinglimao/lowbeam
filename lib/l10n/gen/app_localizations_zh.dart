// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get commonCancel => '取消';

  @override
  String get commonDelete => '刪除';

  @override
  String get commonDone => '完成';

  @override
  String get commonOk => '確定';

  @override
  String get commonAllow => '允許';

  @override
  String get commonOpenSettings => '前往設定';

  @override
  String get commonUnnamed => '未命名';

  @override
  String get commonListSeparator => '、';

  @override
  String get homeNotUpdated => '尚未更新';

  @override
  String homeLastUpdated(String time) {
    return '最後更新 $time';
  }

  @override
  String get homeRefresh => '重新整理';

  @override
  String get homeMenuStatsInfo => '關於這些數字';

  @override
  String get homeMenuUnit => '流量單位';

  @override
  String get unit1024Title => '1 GB = 1024 MB（預設）';

  @override
  String get unit1024Subtitle => '部分業者的算法（例如 Verizon、mineo），數字比較接近它們 App 顯示的用量';

  @override
  String get unit1000Title => '1 GB = 1000 MB';

  @override
  String get unit1000Subtitle => '和 Android 系統設定頁的流量數字一致';

  @override
  String get homeMenuPermissions => '權限與 Shizuku';

  @override
  String get homeMenuAbout => '關於 Lowbeam';

  @override
  String get homeAddConfig => '新增設定';

  @override
  String get homeActionsPrompt => '要對這組設定做什麼？';

  @override
  String get homeDuplicate => '複製';

  @override
  String get homeDuplicated => '已複製';

  @override
  String homeCopyName(String name) {
    return '$name 複本';
  }

  @override
  String get homeDeleteTitle => '刪除這組設定？';

  @override
  String homeDeleteBody(String name) {
    return '「$name」會被刪除，無法復原。';
  }

  @override
  String get homeEmptyTitle => '還沒有觀察設定';

  @override
  String get homeEmptyBody => '一組設定就是一個「期間 + 條件」，例如「每月 1 日重置的全部流量」。';

  @override
  String get homeFootnote =>
      '每組設定只統計行動網路或 Wi-Fi 其中一種。系統按時段分格記錄，期間邊緣的數字是按比例估算的。';

  @override
  String get permTitleGate => '開始之前';

  @override
  String get permTitle => '權限與 Shizuku';

  @override
  String get permIntro =>
      'Lowbeam 只會讀取手機系統記錄的流量用量，不會連上網路，也不會把資料傳到任何地方。下面兩項是必要的。';

  @override
  String get permUsageTitle => '查看使用情況';

  @override
  String get permUsageDesc =>
      '讓 Lowbeam 讀取手機記錄的各應用流量。在系統設定的清單裡找到 Lowbeam，打開開關。';

  @override
  String get permPhoneTitle => '電話';

  @override
  String get permPhoneDesc => '用來認出手機裡目前插著哪幾張 SIM。不會撥打或讀取通話。';

  @override
  String get permBadgeGranted => '已允許';

  @override
  String get permBadgeRequiredMissing => '必要・未允許';

  @override
  String get permBadgeMissing => '未允許';

  @override
  String get permShizukuTitle => 'Shizuku（選用）';

  @override
  String get permShizukuIntro =>
      '只有想「分開計算某一張 SIM」時才需要。如果你只看全部 SIM 的流量，可以不用管它；想分卡但不想用 Shizuku，也可以在設定裡手動輸入 IMSI。';

  @override
  String get permShizukuReadyBadge => '可以使用';

  @override
  String get permShizukuReadyDetail => 'Shizuku 運作中，已允許 Lowbeam。';

  @override
  String get permShizukuNoPermBadge => '尚未允許';

  @override
  String get permShizukuNoPermDetail => 'Shizuku 運作中，但還沒允許 Lowbeam。';

  @override
  String get permShizukuNotRunningBadge => '沒有執行';

  @override
  String get permShizukuNotRunningDetail => '已安裝 Shizuku，但目前沒有啟動。請打開它並依畫面指示啟動。';

  @override
  String get permShizukuNotInstalledBadge => '未安裝';

  @override
  String get permShizukuNotInstalledDetail => '手機上找不到 Shizuku。';

  @override
  String get permShizukuLearnMore => '了解 Shizuku';

  @override
  String get permShizukuOpen => '打開 Shizuku';

  @override
  String get permNoticePhoneDenied => '系統不會再跳出詢問，請到 App 設定頁的「權限」手動允許「電話」。';

  @override
  String get permNoticeShizukuDenied =>
      '你之前選了「拒絕且不再詢問」，請打開 Shizuku，到授權管理裡允許本 App。';

  @override
  String get permNoticeShizukuOpenFailed => '開不起來，請手動打開 Shizuku。';

  @override
  String get permStart => '開始使用';

  @override
  String get permFinishRequired => '請先完成上面兩個必要項目';

  @override
  String get aboutTitle => '關於 Lowbeam';

  @override
  String aboutVersion(String version) {
    return '版本 $version';
  }

  @override
  String get aboutTagline => '個人用的流量觀察 App。免費、開放原始碼。';

  @override
  String get aboutPrivacy => '本 App 不申請網路（INTERNET）權限，只讀取系統記錄的流量統計，不會傳出任何資料。';

  @override
  String get aboutSectionLinks => '連結';

  @override
  String get aboutSourceCode => '原始碼';

  @override
  String get aboutReportIssue => '回報問題或提出建議';

  @override
  String get aboutSponsor => '贊助作者';

  @override
  String get aboutSponsorSubtitle => '透過 GitHub Sponsors，完全自願';

  @override
  String get aboutSectionLicense => '授權';

  @override
  String get aboutLicenseName => 'GNU GPL v3（僅此版本）';

  @override
  String get aboutLicenseSummary =>
      '你可以自由使用、研究、修改與散布本 App；散布修改後的版本時，必須以相同授權公開原始碼。';

  @override
  String get aboutOssLicenses => '開放原始碼授權';

  @override
  String get aboutOssLicensesSubtitle => 'Flutter、Shizuku 等所使用的元件';

  @override
  String aboutOpenFailed(String url) {
    return '開不起來，請手動前往：$url';
  }

  @override
  String get editTitleNew => '新增設定';

  @override
  String get editTitleEdit => '編輯設定';

  @override
  String get editNameLabel => '名稱';

  @override
  String get editNameHint => '例如：本月帳單、旅遊漫遊';

  @override
  String get editNameRequired => '請輸入名稱';

  @override
  String get editSectionPeriod => '期間';

  @override
  String get editSectionNetwork => '網路';

  @override
  String get networkMobile => '行動網路';

  @override
  String get networkWifi => 'Wi-Fi（全部）';

  @override
  String get networkWifiNote => '計算所有 Wi-Fi 的合計。系統沒有開放只看某一個 Wi-Fi。';

  @override
  String get editSectionRoaming => '漫遊';

  @override
  String get editSectionSource => '流量來源';

  @override
  String get editSectionSim => 'SIM';

  @override
  String get editSave => '儲存';

  @override
  String get editPeriodInvalid => '期間的設定有誤，請檢查';

  @override
  String get editPickAtLeastOne => '請至少選擇一個應用或特殊項目';

  @override
  String get roamingAll => '全部';

  @override
  String get roamingOnly => '僅漫遊';

  @override
  String get roamingNone => '僅非漫遊';

  @override
  String get sourceAll => '全部';

  @override
  String get sourceExcludeTethering => '排除熱點分享';

  @override
  String get sourceOnlyTethering => '僅熱點分享';

  @override
  String get sourceApps => '指定應用';

  @override
  String get sourceNoAppsChip => '未選擇應用';

  @override
  String sourceAppCount(int count) {
    return '$count 個應用';
  }

  @override
  String get specialTethering => '熱點分享';

  @override
  String get specialRemoved => '已移除的應用';

  @override
  String get periodTypeFixed => '固定區間';

  @override
  String get periodTypeBilling => '帳單週期';

  @override
  String get periodTypeRecent => '最近 N 天';

  @override
  String periodFixedDesc(String end, String start) {
    return '固定區間 · $start – $end';
  }

  @override
  String periodBillingDesc(int day, String end, String start, String time) {
    return '每月 $day 日 $time 重置 · $start – $end';
  }

  @override
  String periodRecentDesc(int days, String end, String start) {
    return '最近 $days 天 · $start – $end';
  }

  @override
  String periodZoneSuffix(String zone) {
    return '（$zone）';
  }

  @override
  String get zoneLabel => '時區';

  @override
  String zoneDevice(String offset) {
    return '裝置時區（目前 $offset）';
  }

  @override
  String get zoneHelp =>
      '帳單週期的重置時間與固定區間的時間，都依這個時區計算。不含夏令時間，實施夏令時間的地區請依目前的偏移選擇。';

  @override
  String zoneChoice(String example, String offset) {
    return '$offset（$example）';
  }

  @override
  String get zoneExampleIndia => '印度';

  @override
  String get zoneExampleThaiVietnam => '泰國、越南';

  @override
  String get zoneExampleEastAsia => '台灣、中國、香港、新加坡';

  @override
  String get zoneExampleJapanKorea => '日本、韓國';

  @override
  String get editStart => '開始';

  @override
  String get editEnd => '結束';

  @override
  String get editEndBeforeStart => '結束時間必須晚於開始時間';

  @override
  String get editBillingPrefix => '每月第';

  @override
  String get editBillingSuffix => '日重置';

  @override
  String get editBillingTime => '重置時間';

  @override
  String get editBillingNote => '大於當月天數時用月底（例如設 31 日，2 月會在 28 或 29 日重置）。';

  @override
  String get editRecentPrefix => '最近';

  @override
  String get editRecentSuffix => '天（從現在往回推）';

  @override
  String editWillQuery(String range) {
    return '目前會查詢：$range';
  }

  @override
  String editPossiblyIncomplete(int days) {
    return '開始時間早於 $days 天前，資料可能不完整。';
  }

  @override
  String get editAppsNone => '尚未選擇應用';

  @override
  String editAppsSelected(int count) {
    return '已選 $count 個應用';
  }

  @override
  String editAlsoIncludes(String items) {
    return '另含：$items';
  }

  @override
  String get simAll => '全部 SIM';

  @override
  String get simNeedsShizuku => '需要 Shizuku';

  @override
  String simKeyError(String reason) {
    return '讀不到這張卡的識別碼：$reason';
  }

  @override
  String get simUnknownReason => '原因不明';

  @override
  String get simOnlyThisCard => '只計算這張卡的流量';

  @override
  String get simLoading => '讀取中…';

  @override
  String get simNotDetected => '目前沒有偵測到這張卡';

  @override
  String simSavedSubtitle(String label) {
    return '$label · 不需要 Shizuku';
  }

  @override
  String get simEditTooltip => '修改或刪除這張 SIM';

  @override
  String simDeletedTitle(String name) {
    return '$name（已刪除）';
  }

  @override
  String get simDeletedSubtitle => '這張 SIM 已經從清單刪除，請改選別張';

  @override
  String get simAddTitle => '新增 SIM（手動輸入 IMSI）';

  @override
  String get simAddSubtitle => '輸入一次，之後所有設定都能直接選';

  @override
  String get simLoadFailed => '讀取 SIM 清單失敗。';

  @override
  String get simNoPhonePermission => '還沒有允許「電話」權限，看不到目前插著的 SIM。';

  @override
  String simShizukuNote(String hint) {
    return '指定單一張 SIM 需要 Shizuku：Android 不讓一般 App 讀取 SIM 的識別資料，要透過 Shizuku 取得。$hint也可以改用「新增 SIM（手動輸入 IMSI）」，輸入一次就好。';
  }

  @override
  String get simShizukuHintNotInstalled => '目前手機上沒有安裝。';

  @override
  String get simShizukuHintNotRunning => '目前已安裝但沒有執行。';

  @override
  String get simShizukuHintNoPermission => '目前還沒允許本 App。';

  @override
  String get simViewShizuku => '查看 Shizuku 狀態';

  @override
  String get pickerTitle => '選擇應用';

  @override
  String pickerTitleCount(int count) {
    return '選擇應用（已選 $count 項）';
  }

  @override
  String get pickerSearchHint => '搜尋應用名稱或 package';

  @override
  String pickerLoadFailed(String error) {
    return '讀取應用清單失敗：$error';
  }

  @override
  String get pickerTetheringSubtitle => '分享給其他裝置的流量（tethering）';

  @override
  String get pickerRemovedSubtitle => '已經解除安裝的應用留下的流量（removed）';

  @override
  String get pickerNoMatch => '沒有符合的應用';

  @override
  String get pickerNoApps => '沒有找到已安裝的應用';

  @override
  String pickerSharedUid(String names) {
    return '共用同一個 UID：$names';
  }

  @override
  String pickerUsageHint(String range) {
    return '用量為 $range（不套用來源篩選），依用量排序。';
  }

  @override
  String get simDialogTitleNew => '新增 SIM';

  @override
  String get simDialogTitleEdit => '修改 SIM';

  @override
  String get simDialogIntro =>
      '輸入 SIM 的 IMSI（用戶識別碼），系統的流量統計就是靠它區分是哪一張卡。只要輸入一次，存好之後所有觀察設定都能直接選，也不需要 Shizuku。只會存在這支手機裡。';

  @override
  String get simDialogNameLabel => '名稱（選填）';

  @override
  String get simDialogNameHint => '例如：日本主卡、旅遊 SIM';

  @override
  String get simDialogImsiLabel => 'IMSI（14–15 位數字）';

  @override
  String get simDialogImsiError => '應為 14–15 位數字';

  @override
  String get simDialogHowTitle => '怎麼找到 IMSI？';

  @override
  String get simDialogHowBody =>
      '沒有一個所有手機都通用的位置，下面是常見的幾種，依機型不一定有：\n1. 打開撥號畫面，輸入 *#*#4636#*#*（有些機型打完就會跳出，有些要再按撥號鍵），進入「手機資訊」，看有沒有 IMSI 或「訂閱者 ID」。\n2. 設定 → 關於手機 →「SIM 卡狀態」（或「SIM 卡資訊」），有些廠牌會列出 IMSI。\n3. 電信業者的 App 或客服。\n\n如果以上都找不到，就只能改用 Shizuku 讓 App 自己讀取。\n\nIMSI 開頭是 3 碼國碼（台灣 466、日本 440 / 441）加 2–3 碼電信代碼，共 15 碼。';

  @override
  String get simDialogVerify => '驗證（查近 90 天）';

  @override
  String simVerifyOk(String total) {
    return '查到近 90 天共 $total，看起來正確。';
  }

  @override
  String get simVerifyZero => '查到 0 B。可能是 IMSI 輸入錯誤，也可能這張卡近 90 天沒有用過行動數據。';

  @override
  String get simVerifyMismatch => '\n注意：目前插著的 SIM 和這個 IMSI 不是同一家電信。';

  @override
  String simVerifyError(String error) {
    return '驗證失敗：$error';
  }

  @override
  String simDialogDeleteTitle(String name) {
    return '刪除「$name」？';
  }

  @override
  String get simDialogDeleteUnused => '會從已儲存的 SIM 刪除，無法復原。';

  @override
  String simDialogDeleteUsed(int count) {
    return '有 $count 組觀察設定正在使用這張 SIM，刪除後它們會顯示「這張 SIM 已被刪除」，需要重新選擇。';
  }

  @override
  String get statsInfoTitle => '關於這些數字';

  @override
  String get statsInfoGranularity =>
      '系統把流量按時段分格記錄（一格大約 2 小時）。期間的開頭或結尾落在某一格中間時，那一格只按時間比例計入，所以邊緣的數字是估算值，可能比實際多，也可能比實際少。';

  @override
  String statsInfoRetention(int days) {
    return '系統只保留約 $days 天的統計，更早的流量查不到，開始時間早於這個範圍的設定會標示「資料可能不完整」。';
  }

  @override
  String get statsInfoRoaming => '是否為漫遊，是依系統當時的判定。熱點分享與已移除的應用會各自獨立計算。';

  @override
  String get statsInfoUnits =>
      '各家電信業者換算 GB 的方式不盡相同：有些用 1 GB = 1024 MB，手機的系統設定頁則用 1 GB = 1000 MB。可以在選單的「流量單位」切換，預設 1024。';

  @override
  String get statsInfoBilling =>
      '業者計費時是否算入封包標頭、怎麼進位、怎麼切計費日，都和手機端的記錄不同，所以即使進位方式選對了，數字也不會和帳單完全一致。';

  @override
  String get statsInfoGotIt => '知道了';

  @override
  String cardDownload(String bytes) {
    return '下載 $bytes';
  }

  @override
  String cardUpload(String bytes) {
    return '上傳 $bytes';
  }

  @override
  String get cardCarrierMismatch => '目前插著的 SIM 和這個 IMSI 不是同一家電信，可能已經換卡。';

  @override
  String cardIncomplete(int days) {
    return '資料可能不完整（系統只保留約 $days 天）';
  }

  @override
  String get failUsageAccessTitle => '尚未允許存取使用情況';

  @override
  String get failUsageAccessBody => '需要先在系統設定中允許本 App 查看使用情況，才讀得到流量。';

  @override
  String get failPhoneTitle => '尚未允許電話權限';

  @override
  String get failPhoneBody => '需要「電話」權限才能辨識目前插著的 SIM。';

  @override
  String get failShizukuTitle => '需要 Shizuku';

  @override
  String failShizukuBody(String detail) {
    return '要分開計算單一張 SIM 的流量，需要 Shizuku。$detail';
  }

  @override
  String get failShizukuNotInstalled => '手機上還沒有安裝 Shizuku。';

  @override
  String get failShizukuNotRunning => 'Shizuku 目前沒有在執行，請先啟動它。';

  @override
  String get failShizukuNoPermission => '請在 Shizuku 裡允許本 App。';

  @override
  String get failShizukuGeneric => '請確認 Shizuku 已啟動並授權本 App。';

  @override
  String get failSimDeletedTitle => '這張 SIM 已被刪除';

  @override
  String get failSimDeletedBody => '這組設定使用的 SIM 已經從「已儲存的 SIM」刪掉了。編輯這組設定，重新選一張。';

  @override
  String get failSimMissingTitle => '找不到這張 SIM';

  @override
  String failSimMissingBody(String label) {
    return '目前沒有插著「$label」。可能已經拔出或更換，可以編輯這組設定改選別張卡。';
  }

  @override
  String get failSimIdTitle => '讀不到這張 SIM 的資料';

  @override
  String failSimIdBody(String reason) {
    return '請確認 Shizuku 運作正常後再重新整理。$reason';
  }

  @override
  String failSimIdReason(String detail) {
    return '\n原因：$detail';
  }

  @override
  String get failQueryTitle => '查詢失敗';

  @override
  String get failQueryEmpty => '系統沒有回傳流量資料。';

  @override
  String failTitleBody(String body, String title) {
    return '$title：$body';
  }
}
