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
  String get homeMenuLanguage => '語言';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get editAdvanced => '進階設定';

  @override
  String get homeMenuUnit => '流量單位';

  @override
  String get unit1024Title => '1 GB = 1024 MB（預設）';

  @override
  String get unit1024Subtitle => '部分業者採用（例如 Verizon、mineo）';

  @override
  String get unit1000Title => '1 GB = 1000 MB';

  @override
  String get unit1000Subtitle => '與 Android 系統設定一致';

  @override
  String get homeMenuPermissions => '權限與 Shizuku';

  @override
  String get homeMenuAbout => '關於 Lowbeam';

  @override
  String get homeAddConfig => '新增設定';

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
  String get homeEmptyBody => '例如：每月 1 日重置的行動網路用量';

  @override
  String get permTitleGate => '開始之前';

  @override
  String get permTitle => '權限與 Shizuku';

  @override
  String get permIntro => 'Lowbeam 不會連上網路。';

  @override
  String get permUsageTitle => '查看使用情況';

  @override
  String get permUsageDesc => '用來讀取各應用的流量。在清單中找到 Lowbeam 並開啟。';

  @override
  String get permPhoneTitle => '電話';

  @override
  String get permPhoneDesc => '選用。只有要從插著的 SIM 挑一張時才需要，不會撥打或讀取通話。';

  @override
  String get permBadgeGranted => '已允許';

  @override
  String get permBadgeRequiredMissing => '必要・未允許';

  @override
  String get permBadgeMissing => '未允許';

  @override
  String get permShizukuTitle => 'Shizuku（選用）';

  @override
  String get permShizukuIntro => '分開計算單一 SIM 時才需要，也可以改為手動輸入 IMSI。';

  @override
  String get permShizukuReadyBadge => '可以使用';

  @override
  String get permShizukuNoPermBadge => '尚未允許';

  @override
  String get permShizukuNotRunningBadge => '沒有執行';

  @override
  String get permShizukuNotRunningDetail => '請打開 Shizuku，依畫面指示啟動。';

  @override
  String get permShizukuNotInstalledBadge => '未安裝';

  @override
  String get permShizukuLearnMore => '了解 Shizuku';

  @override
  String get permShizukuOpen => '打開 Shizuku';

  @override
  String get permNoticePhoneDenied => '請在 App 設定頁的「權限」允許「電話」。';

  @override
  String get permNoticeShizukuDenied => '請在 Shizuku 的授權管理中允許 Lowbeam。';

  @override
  String get permNoticeShizukuOpenFailed => '開不起來，請手動打開 Shizuku。';

  @override
  String get permStart => '開始使用';

  @override
  String get permFinishRequired => '請先允許必要權限';

  @override
  String get aboutTitle => '關於 Lowbeam';

  @override
  String aboutVersion(String version) {
    return '版本 $version';
  }

  @override
  String get aboutPrivacy => '沒有網路權限，資料不會傳出手機。';

  @override
  String get aboutSectionLinks => '連結';

  @override
  String get aboutPrivacyPolicy => '隱私權政策';

  @override
  String get aboutSourceCode => '原始碼';

  @override
  String get aboutReportIssue => '回報問題或提出建議';

  @override
  String get aboutSponsor => '贊助作者';

  @override
  String get aboutSectionLicense => '授權';

  @override
  String get aboutLicenseName => 'GNU GPL v3（僅此版本）';

  @override
  String get aboutOssLicenses => '開放原始碼授權';

  @override
  String aboutOpenFailed(String url) {
    return '開不起來，請手動前往：$url';
  }

  @override
  String get editTitleNew => '新增設定';

  @override
  String get editTitleEdit => '編輯設定';

  @override
  String get editNameLabel => '名稱（選填）';

  @override
  String get editNameHint => '例如：本月帳單、旅遊漫遊';

  @override
  String get editSectionPeriod => '期間';

  @override
  String get editSectionNetwork => '網路';

  @override
  String get networkMobile => '行動網路';

  @override
  String get networkWifi => 'Wi-Fi（全部）';

  @override
  String get editSectionRoaming => '漫遊';

  @override
  String get editSectionSource => '流量來源';

  @override
  String get editSectionSim => 'SIM';

  @override
  String get editSave => '儲存';

  @override
  String get editPeriodInvalid => '期間設定有誤';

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
  String get zoneHelp => '不含夏令時間，請依目前的時差選擇。';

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
  String get editBillingTime => '重置時間';

  @override
  String get editBillingNote => '超過當月天數時以月底計。';

  @override
  String get editRecentSuffix => '天';

  @override
  String editWillQuery(String range) {
    return '查詢範圍：$range';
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
  String get simLoading => '讀取中…';

  @override
  String get simNotDetected => '目前沒有偵測到這張卡';

  @override
  String get simEditTooltip => '修改或刪除這張 SIM';

  @override
  String simDeletedTitle(String name) {
    return '$name（已刪除）';
  }

  @override
  String get simDeletedSubtitle => '請改選其他 SIM';

  @override
  String get simAddTitle => '新增 SIM（手動輸入 IMSI）';

  @override
  String get simLoadFailed => '讀取 SIM 清單失敗。';

  @override
  String get simNoPhonePermission => '還沒有允許「電話」權限，看不到目前插著的 SIM。';

  @override
  String simShizukuNote(String hint) {
    return '指定單一 SIM 需要 Shizuku，或手動輸入 IMSI。$hint';
  }

  @override
  String get simShizukuHintNotInstalled => '目前未安裝 Shizuku。';

  @override
  String get simShizukuHintNotRunning => 'Shizuku 目前沒有執行。';

  @override
  String get simShizukuHintNoPermission => 'Shizuku 尚未允許 Lowbeam。';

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
  String get pickerNoMatch => '沒有符合的應用';

  @override
  String get pickerNoApps => '沒有找到已安裝的應用';

  @override
  String pickerSharedUid(String names) {
    return '共用同一個 UID：$names';
  }

  @override
  String pickerUsageHint(String range) {
    return '依 $range 的用量排序';
  }

  @override
  String get simDialogTitleNew => '新增 SIM';

  @override
  String get simDialogTitleEdit => '修改 SIM';

  @override
  String get simDialogIntro => 'IMSI 只會存在這支手機裡。';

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
      '依機型而定，可以試試：\n1. 撥號畫面輸入 *#*#4636#*#*（可能要按撥號鍵），在「手機資訊」找 IMSI 或「訂閱者 ID」。\n2. 設定 → 關於手機 →「SIM 卡狀態」。\n3. 電信業者的 App 或客服。\n\n都找不到時，請改用 Shizuku。\n\nIMSI 開頭是國碼（台灣 466、日本 440／441）。';

  @override
  String get simDialogVerify => '驗證（查近 90 天）';

  @override
  String simVerifyOk(String total) {
    return '查到近 90 天共 $total，看起來正確。';
  }

  @override
  String get simVerifyZero => '查到 0 B。IMSI 可能有誤，或這張卡近 90 天沒用過行動數據。';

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
  String get simDialogDeleteUnused => '刪除後無法復原。';

  @override
  String simDialogDeleteUsed(int count) {
    return '有 $count 組設定正在使用這張 SIM，刪除後需重新選擇。';
  }

  @override
  String get statsInfoTitle => '關於這些數字';

  @override
  String get statsInfoGranularity =>
      '系統約每 2 小時記一格。期間的起點或過去的終點落在一格中間時，那一格按時間比例估算。';

  @override
  String statsInfoRetention(int days) {
    return '系統只保留約 $days 天的統計。';
  }

  @override
  String get statsInfoRoaming => '漫遊依系統判定。';

  @override
  String get statsInfoUnits => '業者的計算方式不同，數字可能與帳單不一致。';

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
  String get cardCarrierMismatch => '插著的 SIM 與這個 IMSI 不是同一家電信，可能已換卡。';

  @override
  String cardIncomplete(int days) {
    return '資料可能不完整（系統只保留約 $days 天）';
  }

  @override
  String get failUsageAccessTitle => '尚未允許存取使用情況';

  @override
  String get failUsageAccessBody => '請到系統設定開啟權限。';

  @override
  String get failPhoneTitle => '尚未允許電話權限';

  @override
  String get failPhoneBody => '辨識 SIM 需要這個權限。';

  @override
  String get failShizukuTitle => '需要 Shizuku';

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
  String get failSimDeletedBody => '請編輯設定，重新選擇 SIM。';

  @override
  String get failSimMissingTitle => '找不到這張 SIM';

  @override
  String failSimMissingBody(String label) {
    return '目前沒有插著「$label」。';
  }

  @override
  String get failSimIdTitle => '讀不到這張 SIM 的資料';

  @override
  String failSimIdBody(String reason) {
    return '請確認 Shizuku 正常運作後重新整理。$reason';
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

  @override
  String get periodMonthly => '每月';

  @override
  String get periodEveryDays => '每 N 天';

  @override
  String get editCycleStart => '起算時間';

  @override
  String periodCycleDesc(int days, String end, String start, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '每 $days 天 $time 重置 · $start – $end',
      one: '每天 $time 重置 · $start – $end',
    );
    return '$_temp0';
  }

  @override
  String get editQuota => '流量額度（選填）';

  @override
  String get editQuotaInvalid => '請輸入大於 0 的數字';

  @override
  String get editAlert => '用量提醒';

  @override
  String get editAlertHint =>
      '用量達到下面的比例時通知，可以設多個，每個比例每一期只通知一次。約每 15 分鐘檢查一次，省電時系統可能延後。';

  @override
  String get editAlertPercent => '通知門檻';

  @override
  String get editAlertPercentHelper => '每個比例每一期只通知一次，最多 5 個。';

  @override
  String get editAlertPersistent => '消不掉的通知';

  @override
  String get editAlertPersistentHint =>
      '一直顯示，直到用量低於門檻（例如新的一期開始）。Android 14 以上的系統允許滑掉它，滑掉後會再顯示。';

  @override
  String get editAlertNoPermission => '尚未允許通知，提醒不會顯示。';

  @override
  String cardQuotaLeft(String left, String quota) {
    return '剩 $left／$quota';
  }

  @override
  String cardQuotaOver(String over, String quota) {
    return '超出 $over／$quota';
  }

  @override
  String get templateDaily => '每天 1 GB';

  @override
  String get templateWeekly => '每 7 天';

  @override
  String get templateMonthly => '每月';

  @override
  String get editFromLink => '來自分享連結，確認內容後再儲存。';

  @override
  String get linkInvalid => '連結無法使用。請確認連結完整，並更新 Lowbeam。';

  @override
  String get homeShare => '複製分享連結';

  @override
  String get shareCopied => '已複製連結';

  @override
  String get shareCopiedPartial => '已複製連結，不含 SIM 和指定應用';

  @override
  String get editModeWizard => '精靈';

  @override
  String get editModeManual => '手動';

  @override
  String get editModeLabel => '設定方式';

  @override
  String get wizardNext => '下一步';

  @override
  String get wizardBack => '上一步';

  @override
  String wizardStepOf(int step, int total) {
    return '$step／$total';
  }

  @override
  String get wizardTemplateTitle => '從哪種方案開始？';

  @override
  String get wizardTemplateHint => '選最接近的一個，之後每一項都能再調整。';

  @override
  String get wizardTemplateCustom => '自己設定';

  @override
  String get wizardPeriodTitle => '什麼時候重置？';

  @override
  String get wizardPeriodHint => '用量會從這個時間點重新計算。';

  @override
  String get wizardNetworkTitle => '統計哪種網路？額度多少？';

  @override
  String get wizardNetworkHint => '沒有額度也可以略過，只看用量。';

  @override
  String get wizardConfirmTitle => '確認設定';

  @override
  String get wizardConfirmHint => '點任一項可以回去修改。';

  @override
  String get wizardSumName => '名稱';

  @override
  String get wizardSumQuota => '額度';

  @override
  String get wizardSumAlert => '提醒';

  @override
  String get wizardNoQuota => '不設上限';

  @override
  String get wizardAlertOff => '未開啟';

  @override
  String get wizardMoreDefault => '皆為預設';

  @override
  String get editAlertAdd => '新增';

  @override
  String get editAlertAddTitle => '新增門檻';

  @override
  String get editAlertAddInvalid => '請輸入 1 到 100 的整數';

  @override
  String editAlertRemove(int percent) {
    return '移除 $percent%';
  }

  @override
  String get editBillingDay => '每月幾號重置';

  @override
  String get editDaySuffix => '日';

  @override
  String get editCycleEvery => '每幾天重置';

  @override
  String get editRecentDays => '往前推幾天';

  @override
  String get editSectionBasic => '基本';

  @override
  String get editSectionQuota => '流量與額度';
}
