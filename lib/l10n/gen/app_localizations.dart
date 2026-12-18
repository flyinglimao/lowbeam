import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('zh'),
  ];

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In zh, this message translates to:
  /// **'刪除'**
  String get commonDelete;

  /// No description provided for @commonDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get commonDone;

  /// No description provided for @commonOk.
  ///
  /// In zh, this message translates to:
  /// **'確定'**
  String get commonOk;

  /// No description provided for @commonAllow.
  ///
  /// In zh, this message translates to:
  /// **'允許'**
  String get commonAllow;

  /// No description provided for @commonOpenSettings.
  ///
  /// In zh, this message translates to:
  /// **'前往設定'**
  String get commonOpenSettings;

  /// No description provided for @commonUnnamed.
  ///
  /// In zh, this message translates to:
  /// **'未命名'**
  String get commonUnnamed;

  /// No description provided for @commonListSeparator.
  ///
  /// In zh, this message translates to:
  /// **'、'**
  String get commonListSeparator;

  /// No description provided for @homeNotUpdated.
  ///
  /// In zh, this message translates to:
  /// **'尚未更新'**
  String get homeNotUpdated;

  /// No description provided for @homeLastUpdated.
  ///
  /// In zh, this message translates to:
  /// **'最後更新 {time}'**
  String homeLastUpdated(String time);

  /// No description provided for @homeRefresh.
  ///
  /// In zh, this message translates to:
  /// **'重新整理'**
  String get homeRefresh;

  /// No description provided for @homeMenuStatsInfo.
  ///
  /// In zh, this message translates to:
  /// **'關於這些數字'**
  String get homeMenuStatsInfo;

  /// No description provided for @homeMenuLanguage.
  ///
  /// In zh, this message translates to:
  /// **'語言'**
  String get homeMenuLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟隨系統'**
  String get languageSystem;

  /// No description provided for @editAdvanced.
  ///
  /// In zh, this message translates to:
  /// **'進階設定'**
  String get editAdvanced;

  /// No description provided for @homeMenuUnit.
  ///
  /// In zh, this message translates to:
  /// **'流量單位'**
  String get homeMenuUnit;

  /// No description provided for @unit1024Title.
  ///
  /// In zh, this message translates to:
  /// **'1 GB = 1024 MB（預設）'**
  String get unit1024Title;

  /// No description provided for @unit1024Subtitle.
  ///
  /// In zh, this message translates to:
  /// **'部分業者採用（例如 Verizon、mineo）'**
  String get unit1024Subtitle;

  /// No description provided for @unit1000Title.
  ///
  /// In zh, this message translates to:
  /// **'1 GB = 1000 MB'**
  String get unit1000Title;

  /// No description provided for @unit1000Subtitle.
  ///
  /// In zh, this message translates to:
  /// **'與 Android 系統設定一致'**
  String get unit1000Subtitle;

  /// No description provided for @homeMenuPermissions.
  ///
  /// In zh, this message translates to:
  /// **'權限與 Shizuku'**
  String get homeMenuPermissions;

  /// No description provided for @homeMenuAbout.
  ///
  /// In zh, this message translates to:
  /// **'關於 Lowbeam'**
  String get homeMenuAbout;

  /// No description provided for @homeAddConfig.
  ///
  /// In zh, this message translates to:
  /// **'新增設定'**
  String get homeAddConfig;

  /// No description provided for @homeDuplicate.
  ///
  /// In zh, this message translates to:
  /// **'複製'**
  String get homeDuplicate;

  /// No description provided for @homeDuplicated.
  ///
  /// In zh, this message translates to:
  /// **'已複製'**
  String get homeDuplicated;

  /// No description provided for @homeCopyName.
  ///
  /// In zh, this message translates to:
  /// **'{name} 複本'**
  String homeCopyName(String name);

  /// No description provided for @homeDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'刪除這組設定？'**
  String get homeDeleteTitle;

  /// No description provided for @homeDeleteBody.
  ///
  /// In zh, this message translates to:
  /// **'「{name}」會被刪除，無法復原。'**
  String homeDeleteBody(String name);

  /// No description provided for @homeEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'還沒有觀察設定'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'例如：每月 1 日重置的行動網路用量'**
  String get homeEmptyBody;

  /// No description provided for @permTitleGate.
  ///
  /// In zh, this message translates to:
  /// **'開始之前'**
  String get permTitleGate;

  /// No description provided for @permTitle.
  ///
  /// In zh, this message translates to:
  /// **'權限與 Shizuku'**
  String get permTitle;

  /// No description provided for @permIntro.
  ///
  /// In zh, this message translates to:
  /// **'Lowbeam 不會連上網路。'**
  String get permIntro;

  /// No description provided for @permUsageTitle.
  ///
  /// In zh, this message translates to:
  /// **'查看使用情況'**
  String get permUsageTitle;

  /// No description provided for @permUsageDesc.
  ///
  /// In zh, this message translates to:
  /// **'用來讀取各應用的流量。在清單中找到 Lowbeam 並開啟。'**
  String get permUsageDesc;

  /// No description provided for @permPhoneTitle.
  ///
  /// In zh, this message translates to:
  /// **'電話'**
  String get permPhoneTitle;

  /// No description provided for @permPhoneDesc.
  ///
  /// In zh, this message translates to:
  /// **'選用。只有要從插著的 SIM 挑一張時才需要，不會撥打或讀取通話。'**
  String get permPhoneDesc;

  /// No description provided for @permBadgeGranted.
  ///
  /// In zh, this message translates to:
  /// **'已允許'**
  String get permBadgeGranted;

  /// No description provided for @permBadgeRequiredMissing.
  ///
  /// In zh, this message translates to:
  /// **'必要・未允許'**
  String get permBadgeRequiredMissing;

  /// No description provided for @permBadgeMissing.
  ///
  /// In zh, this message translates to:
  /// **'未允許'**
  String get permBadgeMissing;

  /// No description provided for @permShizukuTitle.
  ///
  /// In zh, this message translates to:
  /// **'Shizuku（選用）'**
  String get permShizukuTitle;

  /// No description provided for @permShizukuIntro.
  ///
  /// In zh, this message translates to:
  /// **'分開計算單一 SIM 時才需要，也可以改為手動輸入 IMSI。'**
  String get permShizukuIntro;

  /// No description provided for @permShizukuReadyBadge.
  ///
  /// In zh, this message translates to:
  /// **'可以使用'**
  String get permShizukuReadyBadge;

  /// No description provided for @permShizukuNoPermBadge.
  ///
  /// In zh, this message translates to:
  /// **'尚未允許'**
  String get permShizukuNoPermBadge;

  /// No description provided for @permShizukuNotRunningBadge.
  ///
  /// In zh, this message translates to:
  /// **'沒有執行'**
  String get permShizukuNotRunningBadge;

  /// No description provided for @permShizukuNotRunningDetail.
  ///
  /// In zh, this message translates to:
  /// **'請打開 Shizuku，依畫面指示啟動。'**
  String get permShizukuNotRunningDetail;

  /// No description provided for @permShizukuNotInstalledBadge.
  ///
  /// In zh, this message translates to:
  /// **'未安裝'**
  String get permShizukuNotInstalledBadge;

  /// No description provided for @permShizukuLearnMore.
  ///
  /// In zh, this message translates to:
  /// **'了解 Shizuku'**
  String get permShizukuLearnMore;

  /// No description provided for @permShizukuOpen.
  ///
  /// In zh, this message translates to:
  /// **'打開 Shizuku'**
  String get permShizukuOpen;

  /// No description provided for @permNoticePhoneDenied.
  ///
  /// In zh, this message translates to:
  /// **'請在 App 設定頁的「權限」允許「電話」。'**
  String get permNoticePhoneDenied;

  /// No description provided for @permNoticeShizukuDenied.
  ///
  /// In zh, this message translates to:
  /// **'請在 Shizuku 的授權管理中允許 Lowbeam。'**
  String get permNoticeShizukuDenied;

  /// No description provided for @permNoticeShizukuOpenFailed.
  ///
  /// In zh, this message translates to:
  /// **'開不起來，請手動打開 Shizuku。'**
  String get permNoticeShizukuOpenFailed;

  /// No description provided for @permStart.
  ///
  /// In zh, this message translates to:
  /// **'開始使用'**
  String get permStart;

  /// No description provided for @permFinishRequired.
  ///
  /// In zh, this message translates to:
  /// **'請先允許必要權限'**
  String get permFinishRequired;

  /// No description provided for @aboutTitle.
  ///
  /// In zh, this message translates to:
  /// **'關於 Lowbeam'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In zh, this message translates to:
  /// **'版本 {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'沒有網路權限，資料不會傳出手機。'**
  String get aboutPrivacy;

  /// No description provided for @aboutSectionLinks.
  ///
  /// In zh, this message translates to:
  /// **'連結'**
  String get aboutSectionLinks;

  /// No description provided for @aboutPrivacyPolicy.
  ///
  /// In zh, this message translates to:
  /// **'隱私權政策'**
  String get aboutPrivacyPolicy;

  /// No description provided for @aboutSourceCode.
  ///
  /// In zh, this message translates to:
  /// **'原始碼'**
  String get aboutSourceCode;

  /// No description provided for @aboutReportIssue.
  ///
  /// In zh, this message translates to:
  /// **'回報問題或提出建議'**
  String get aboutReportIssue;

  /// No description provided for @aboutSponsor.
  ///
  /// In zh, this message translates to:
  /// **'贊助作者'**
  String get aboutSponsor;

  /// No description provided for @aboutSectionLicense.
  ///
  /// In zh, this message translates to:
  /// **'授權'**
  String get aboutSectionLicense;

  /// No description provided for @aboutLicenseName.
  ///
  /// In zh, this message translates to:
  /// **'GNU GPL v3（僅此版本）'**
  String get aboutLicenseName;

  /// No description provided for @aboutOssLicenses.
  ///
  /// In zh, this message translates to:
  /// **'開放原始碼授權'**
  String get aboutOssLicenses;

  /// No description provided for @aboutOpenFailed.
  ///
  /// In zh, this message translates to:
  /// **'開不起來，請手動前往：{url}'**
  String aboutOpenFailed(String url);

  /// No description provided for @editTitleNew.
  ///
  /// In zh, this message translates to:
  /// **'新增設定'**
  String get editTitleNew;

  /// No description provided for @editTitleEdit.
  ///
  /// In zh, this message translates to:
  /// **'編輯設定'**
  String get editTitleEdit;

  /// No description provided for @editNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'名稱（選填）'**
  String get editNameLabel;

  /// No description provided for @editNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：本月帳單、旅遊漫遊'**
  String get editNameHint;

  /// No description provided for @editSectionPeriod.
  ///
  /// In zh, this message translates to:
  /// **'期間'**
  String get editSectionPeriod;

  /// No description provided for @editSectionNetwork.
  ///
  /// In zh, this message translates to:
  /// **'網路'**
  String get editSectionNetwork;

  /// No description provided for @networkMobile.
  ///
  /// In zh, this message translates to:
  /// **'行動網路'**
  String get networkMobile;

  /// No description provided for @networkWifi.
  ///
  /// In zh, this message translates to:
  /// **'Wi-Fi（全部）'**
  String get networkWifi;

  /// No description provided for @editSectionRoaming.
  ///
  /// In zh, this message translates to:
  /// **'漫遊'**
  String get editSectionRoaming;

  /// No description provided for @editSectionSource.
  ///
  /// In zh, this message translates to:
  /// **'流量來源'**
  String get editSectionSource;

  /// No description provided for @editSectionSim.
  ///
  /// In zh, this message translates to:
  /// **'SIM'**
  String get editSectionSim;

  /// No description provided for @editSave.
  ///
  /// In zh, this message translates to:
  /// **'儲存'**
  String get editSave;

  /// No description provided for @editPeriodInvalid.
  ///
  /// In zh, this message translates to:
  /// **'期間設定有誤'**
  String get editPeriodInvalid;

  /// No description provided for @editPickAtLeastOne.
  ///
  /// In zh, this message translates to:
  /// **'請至少選擇一個應用或特殊項目'**
  String get editPickAtLeastOne;

  /// No description provided for @roamingAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get roamingAll;

  /// No description provided for @roamingOnly.
  ///
  /// In zh, this message translates to:
  /// **'僅漫遊'**
  String get roamingOnly;

  /// No description provided for @roamingNone.
  ///
  /// In zh, this message translates to:
  /// **'僅非漫遊'**
  String get roamingNone;

  /// No description provided for @sourceAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get sourceAll;

  /// No description provided for @sourceExcludeTethering.
  ///
  /// In zh, this message translates to:
  /// **'排除熱點分享'**
  String get sourceExcludeTethering;

  /// No description provided for @sourceOnlyTethering.
  ///
  /// In zh, this message translates to:
  /// **'僅熱點分享'**
  String get sourceOnlyTethering;

  /// No description provided for @sourceApps.
  ///
  /// In zh, this message translates to:
  /// **'指定應用'**
  String get sourceApps;

  /// No description provided for @sourceNoAppsChip.
  ///
  /// In zh, this message translates to:
  /// **'未選擇應用'**
  String get sourceNoAppsChip;

  /// No description provided for @sourceAppCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 個應用'**
  String sourceAppCount(int count);

  /// No description provided for @specialTethering.
  ///
  /// In zh, this message translates to:
  /// **'熱點分享'**
  String get specialTethering;

  /// No description provided for @specialRemoved.
  ///
  /// In zh, this message translates to:
  /// **'已移除的應用'**
  String get specialRemoved;

  /// No description provided for @periodTypeFixed.
  ///
  /// In zh, this message translates to:
  /// **'固定區間'**
  String get periodTypeFixed;

  /// No description provided for @periodTypeBilling.
  ///
  /// In zh, this message translates to:
  /// **'帳單週期'**
  String get periodTypeBilling;

  /// No description provided for @periodTypeRecent.
  ///
  /// In zh, this message translates to:
  /// **'最近 N 天'**
  String get periodTypeRecent;

  /// No description provided for @periodFixedDesc.
  ///
  /// In zh, this message translates to:
  /// **'固定區間 · {start} – {end}'**
  String periodFixedDesc(String end, String start);

  /// No description provided for @periodBillingDesc.
  ///
  /// In zh, this message translates to:
  /// **'每月 {day} 日 {time} 重置 · {start} – {end}'**
  String periodBillingDesc(int day, String end, String start, String time);

  /// No description provided for @periodRecentDesc.
  ///
  /// In zh, this message translates to:
  /// **'最近 {days} 天 · {start} – {end}'**
  String periodRecentDesc(int days, String end, String start);

  /// No description provided for @periodZoneSuffix.
  ///
  /// In zh, this message translates to:
  /// **'（{zone}）'**
  String periodZoneSuffix(String zone);

  /// No description provided for @zoneLabel.
  ///
  /// In zh, this message translates to:
  /// **'時區'**
  String get zoneLabel;

  /// No description provided for @zoneDevice.
  ///
  /// In zh, this message translates to:
  /// **'裝置時區（目前 {offset}）'**
  String zoneDevice(String offset);

  /// No description provided for @zoneHelp.
  ///
  /// In zh, this message translates to:
  /// **'不含夏令時間，請依目前的時差選擇。'**
  String get zoneHelp;

  /// No description provided for @zoneChoice.
  ///
  /// In zh, this message translates to:
  /// **'{offset}（{example}）'**
  String zoneChoice(String example, String offset);

  /// No description provided for @zoneExampleIndia.
  ///
  /// In zh, this message translates to:
  /// **'印度'**
  String get zoneExampleIndia;

  /// No description provided for @zoneExampleThaiVietnam.
  ///
  /// In zh, this message translates to:
  /// **'泰國、越南'**
  String get zoneExampleThaiVietnam;

  /// No description provided for @zoneExampleEastAsia.
  ///
  /// In zh, this message translates to:
  /// **'台灣、中國、香港、新加坡'**
  String get zoneExampleEastAsia;

  /// No description provided for @zoneExampleJapanKorea.
  ///
  /// In zh, this message translates to:
  /// **'日本、韓國'**
  String get zoneExampleJapanKorea;

  /// No description provided for @editStart.
  ///
  /// In zh, this message translates to:
  /// **'開始'**
  String get editStart;

  /// No description provided for @editEnd.
  ///
  /// In zh, this message translates to:
  /// **'結束'**
  String get editEnd;

  /// No description provided for @editEndBeforeStart.
  ///
  /// In zh, this message translates to:
  /// **'結束時間必須晚於開始時間'**
  String get editEndBeforeStart;

  /// No description provided for @editBillingTime.
  ///
  /// In zh, this message translates to:
  /// **'重置時間'**
  String get editBillingTime;

  /// No description provided for @editBillingNote.
  ///
  /// In zh, this message translates to:
  /// **'超過當月天數時以月底計。'**
  String get editBillingNote;

  /// No description provided for @editRecentSuffix.
  ///
  /// In zh, this message translates to:
  /// **'天'**
  String get editRecentSuffix;

  /// No description provided for @editWillQuery.
  ///
  /// In zh, this message translates to:
  /// **'查詢範圍：{range}'**
  String editWillQuery(String range);

  /// No description provided for @editPossiblyIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'開始時間早於 {days} 天前，資料可能不完整。'**
  String editPossiblyIncomplete(int days);

  /// No description provided for @editAppsNone.
  ///
  /// In zh, this message translates to:
  /// **'尚未選擇應用'**
  String get editAppsNone;

  /// No description provided for @editAppsSelected.
  ///
  /// In zh, this message translates to:
  /// **'已選 {count} 個應用'**
  String editAppsSelected(int count);

  /// No description provided for @editAlsoIncludes.
  ///
  /// In zh, this message translates to:
  /// **'另含：{items}'**
  String editAlsoIncludes(String items);

  /// No description provided for @simAll.
  ///
  /// In zh, this message translates to:
  /// **'全部 SIM'**
  String get simAll;

  /// No description provided for @simNeedsShizuku.
  ///
  /// In zh, this message translates to:
  /// **'需要 Shizuku'**
  String get simNeedsShizuku;

  /// No description provided for @simKeyError.
  ///
  /// In zh, this message translates to:
  /// **'讀不到這張卡的識別碼：{reason}'**
  String simKeyError(String reason);

  /// No description provided for @simUnknownReason.
  ///
  /// In zh, this message translates to:
  /// **'原因不明'**
  String get simUnknownReason;

  /// No description provided for @simLoading.
  ///
  /// In zh, this message translates to:
  /// **'讀取中…'**
  String get simLoading;

  /// No description provided for @simNotDetected.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有偵測到這張卡'**
  String get simNotDetected;

  /// No description provided for @simEditTooltip.
  ///
  /// In zh, this message translates to:
  /// **'修改或刪除這張 SIM'**
  String get simEditTooltip;

  /// No description provided for @simDeletedTitle.
  ///
  /// In zh, this message translates to:
  /// **'{name}（已刪除）'**
  String simDeletedTitle(String name);

  /// No description provided for @simDeletedSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'請改選其他 SIM'**
  String get simDeletedSubtitle;

  /// No description provided for @simAddTitle.
  ///
  /// In zh, this message translates to:
  /// **'新增 SIM（手動輸入 IMSI）'**
  String get simAddTitle;

  /// No description provided for @simLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'讀取 SIM 清單失敗。'**
  String get simLoadFailed;

  /// No description provided for @simNoPhonePermission.
  ///
  /// In zh, this message translates to:
  /// **'還沒有允許「電話」權限，看不到目前插著的 SIM。'**
  String get simNoPhonePermission;

  /// No description provided for @simShizukuNote.
  ///
  /// In zh, this message translates to:
  /// **'指定單一 SIM 需要 Shizuku，或手動輸入 IMSI。{hint}'**
  String simShizukuNote(String hint);

  /// No description provided for @simShizukuHintNotInstalled.
  ///
  /// In zh, this message translates to:
  /// **'目前未安裝 Shizuku。'**
  String get simShizukuHintNotInstalled;

  /// No description provided for @simShizukuHintNotRunning.
  ///
  /// In zh, this message translates to:
  /// **'Shizuku 目前沒有執行。'**
  String get simShizukuHintNotRunning;

  /// No description provided for @simShizukuHintNoPermission.
  ///
  /// In zh, this message translates to:
  /// **'Shizuku 尚未允許 Lowbeam。'**
  String get simShizukuHintNoPermission;

  /// No description provided for @simViewShizuku.
  ///
  /// In zh, this message translates to:
  /// **'查看 Shizuku 狀態'**
  String get simViewShizuku;

  /// No description provided for @pickerTitle.
  ///
  /// In zh, this message translates to:
  /// **'選擇應用'**
  String get pickerTitle;

  /// No description provided for @pickerTitleCount.
  ///
  /// In zh, this message translates to:
  /// **'選擇應用（已選 {count} 項）'**
  String pickerTitleCount(int count);

  /// No description provided for @pickerSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜尋應用名稱或 package'**
  String get pickerSearchHint;

  /// No description provided for @pickerLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'讀取應用清單失敗：{error}'**
  String pickerLoadFailed(String error);

  /// No description provided for @pickerNoMatch.
  ///
  /// In zh, this message translates to:
  /// **'沒有符合的應用'**
  String get pickerNoMatch;

  /// No description provided for @pickerNoApps.
  ///
  /// In zh, this message translates to:
  /// **'沒有找到已安裝的應用'**
  String get pickerNoApps;

  /// No description provided for @pickerSharedUid.
  ///
  /// In zh, this message translates to:
  /// **'共用同一個 UID：{names}'**
  String pickerSharedUid(String names);

  /// No description provided for @pickerUsageHint.
  ///
  /// In zh, this message translates to:
  /// **'依 {range} 的用量排序'**
  String pickerUsageHint(String range);

  /// No description provided for @simDialogTitleNew.
  ///
  /// In zh, this message translates to:
  /// **'新增 SIM'**
  String get simDialogTitleNew;

  /// No description provided for @simDialogTitleEdit.
  ///
  /// In zh, this message translates to:
  /// **'修改 SIM'**
  String get simDialogTitleEdit;

  /// No description provided for @simDialogIntro.
  ///
  /// In zh, this message translates to:
  /// **'IMSI 只會存在這支手機裡。'**
  String get simDialogIntro;

  /// No description provided for @simDialogNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'名稱（選填）'**
  String get simDialogNameLabel;

  /// No description provided for @simDialogNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：日本主卡、旅遊 SIM'**
  String get simDialogNameHint;

  /// No description provided for @simDialogImsiLabel.
  ///
  /// In zh, this message translates to:
  /// **'IMSI（14–15 位數字）'**
  String get simDialogImsiLabel;

  /// No description provided for @simDialogImsiError.
  ///
  /// In zh, this message translates to:
  /// **'應為 14–15 位數字'**
  String get simDialogImsiError;

  /// No description provided for @simDialogHowTitle.
  ///
  /// In zh, this message translates to:
  /// **'怎麼找到 IMSI？'**
  String get simDialogHowTitle;

  /// No description provided for @simDialogHowBody.
  ///
  /// In zh, this message translates to:
  /// **'依機型而定，可以試試：\n1. 撥號畫面輸入 *#*#4636#*#*（可能要按撥號鍵），在「手機資訊」找 IMSI 或「訂閱者 ID」。\n2. 設定 → 關於手機 →「SIM 卡狀態」。\n3. 電信業者的 App 或客服。\n\n都找不到時，請改用 Shizuku。\n\nIMSI 開頭是國碼（台灣 466、日本 440／441）。'**
  String get simDialogHowBody;

  /// No description provided for @simDialogVerify.
  ///
  /// In zh, this message translates to:
  /// **'驗證（查近 90 天）'**
  String get simDialogVerify;

  /// No description provided for @simVerifyOk.
  ///
  /// In zh, this message translates to:
  /// **'查到近 90 天共 {total}，看起來正確。'**
  String simVerifyOk(String total);

  /// No description provided for @simVerifyZero.
  ///
  /// In zh, this message translates to:
  /// **'查到 0 B。IMSI 可能有誤，或這張卡近 90 天沒用過行動數據。'**
  String get simVerifyZero;

  /// No description provided for @simVerifyMismatch.
  ///
  /// In zh, this message translates to:
  /// **'\n注意：目前插著的 SIM 和這個 IMSI 不是同一家電信。'**
  String get simVerifyMismatch;

  /// No description provided for @simVerifyError.
  ///
  /// In zh, this message translates to:
  /// **'驗證失敗：{error}'**
  String simVerifyError(String error);

  /// No description provided for @simDialogDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'刪除「{name}」？'**
  String simDialogDeleteTitle(String name);

  /// No description provided for @simDialogDeleteUnused.
  ///
  /// In zh, this message translates to:
  /// **'刪除後無法復原。'**
  String get simDialogDeleteUnused;

  /// No description provided for @simDialogDeleteUsed.
  ///
  /// In zh, this message translates to:
  /// **'有 {count} 組設定正在使用這張 SIM，刪除後需重新選擇。'**
  String simDialogDeleteUsed(int count);

  /// No description provided for @statsInfoTitle.
  ///
  /// In zh, this message translates to:
  /// **'關於這些數字'**
  String get statsInfoTitle;

  /// No description provided for @statsInfoGranularity.
  ///
  /// In zh, this message translates to:
  /// **'系統約每 2 小時記一格。期間的起點或過去的終點落在一格中間時，那一格按時間比例估算。'**
  String get statsInfoGranularity;

  /// No description provided for @statsInfoRetention.
  ///
  /// In zh, this message translates to:
  /// **'系統只保留約 {days} 天的統計。'**
  String statsInfoRetention(int days);

  /// No description provided for @statsInfoRoaming.
  ///
  /// In zh, this message translates to:
  /// **'漫遊依系統判定。'**
  String get statsInfoRoaming;

  /// No description provided for @statsInfoUnits.
  ///
  /// In zh, this message translates to:
  /// **'業者的計算方式不同，數字可能與帳單不一致。'**
  String get statsInfoUnits;

  /// No description provided for @statsInfoGotIt.
  ///
  /// In zh, this message translates to:
  /// **'知道了'**
  String get statsInfoGotIt;

  /// No description provided for @cardDownload.
  ///
  /// In zh, this message translates to:
  /// **'下載 {bytes}'**
  String cardDownload(String bytes);

  /// No description provided for @cardUpload.
  ///
  /// In zh, this message translates to:
  /// **'上傳 {bytes}'**
  String cardUpload(String bytes);

  /// No description provided for @cardCarrierMismatch.
  ///
  /// In zh, this message translates to:
  /// **'插著的 SIM 與這個 IMSI 不是同一家電信，可能已換卡。'**
  String get cardCarrierMismatch;

  /// No description provided for @cardIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'資料可能不完整（系統只保留約 {days} 天）'**
  String cardIncomplete(int days);

  /// No description provided for @failUsageAccessTitle.
  ///
  /// In zh, this message translates to:
  /// **'尚未允許存取使用情況'**
  String get failUsageAccessTitle;

  /// No description provided for @failUsageAccessBody.
  ///
  /// In zh, this message translates to:
  /// **'請到系統設定開啟權限。'**
  String get failUsageAccessBody;

  /// No description provided for @failPhoneTitle.
  ///
  /// In zh, this message translates to:
  /// **'尚未允許電話權限'**
  String get failPhoneTitle;

  /// No description provided for @failPhoneBody.
  ///
  /// In zh, this message translates to:
  /// **'辨識 SIM 需要這個權限。'**
  String get failPhoneBody;

  /// No description provided for @failShizukuTitle.
  ///
  /// In zh, this message translates to:
  /// **'需要 Shizuku'**
  String get failShizukuTitle;

  /// No description provided for @failShizukuNotInstalled.
  ///
  /// In zh, this message translates to:
  /// **'手機上還沒有安裝 Shizuku。'**
  String get failShizukuNotInstalled;

  /// No description provided for @failShizukuNotRunning.
  ///
  /// In zh, this message translates to:
  /// **'Shizuku 目前沒有在執行，請先啟動它。'**
  String get failShizukuNotRunning;

  /// No description provided for @failShizukuNoPermission.
  ///
  /// In zh, this message translates to:
  /// **'請在 Shizuku 裡允許本 App。'**
  String get failShizukuNoPermission;

  /// No description provided for @failShizukuGeneric.
  ///
  /// In zh, this message translates to:
  /// **'請確認 Shizuku 已啟動並授權本 App。'**
  String get failShizukuGeneric;

  /// No description provided for @failSimDeletedTitle.
  ///
  /// In zh, this message translates to:
  /// **'這張 SIM 已被刪除'**
  String get failSimDeletedTitle;

  /// No description provided for @failSimDeletedBody.
  ///
  /// In zh, this message translates to:
  /// **'請編輯設定，重新選擇 SIM。'**
  String get failSimDeletedBody;

  /// No description provided for @failSimMissingTitle.
  ///
  /// In zh, this message translates to:
  /// **'找不到這張 SIM'**
  String get failSimMissingTitle;

  /// No description provided for @failSimMissingBody.
  ///
  /// In zh, this message translates to:
  /// **'目前沒有插著「{label}」。'**
  String failSimMissingBody(String label);

  /// No description provided for @failSimIdTitle.
  ///
  /// In zh, this message translates to:
  /// **'讀不到這張 SIM 的資料'**
  String get failSimIdTitle;

  /// No description provided for @failSimIdBody.
  ///
  /// In zh, this message translates to:
  /// **'請確認 Shizuku 正常運作後重新整理。{reason}'**
  String failSimIdBody(String reason);

  /// No description provided for @failSimIdReason.
  ///
  /// In zh, this message translates to:
  /// **'\n原因：{detail}'**
  String failSimIdReason(String detail);

  /// No description provided for @failQueryTitle.
  ///
  /// In zh, this message translates to:
  /// **'查詢失敗'**
  String get failQueryTitle;

  /// No description provided for @failQueryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'系統沒有回傳流量資料。'**
  String get failQueryEmpty;

  /// No description provided for @failTitleBody.
  ///
  /// In zh, this message translates to:
  /// **'{title}：{body}'**
  String failTitleBody(String body, String title);

  /// No description provided for @periodMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每月'**
  String get periodMonthly;

  /// No description provided for @periodEveryDays.
  ///
  /// In zh, this message translates to:
  /// **'每 N 天'**
  String get periodEveryDays;

  /// No description provided for @editCycleStart.
  ///
  /// In zh, this message translates to:
  /// **'起算時間'**
  String get editCycleStart;

  /// No description provided for @periodCycleDesc.
  ///
  /// In zh, this message translates to:
  /// **'{days, plural, =1{每天 {time} 重置 · {start} – {end}} other{每 {days} 天 {time} 重置 · {start} – {end}}}'**
  String periodCycleDesc(int days, String end, String start, String time);

  /// No description provided for @editQuota.
  ///
  /// In zh, this message translates to:
  /// **'流量額度（選填）'**
  String get editQuota;

  /// No description provided for @editQuotaInvalid.
  ///
  /// In zh, this message translates to:
  /// **'請輸入大於 0 的數字'**
  String get editQuotaInvalid;

  /// No description provided for @editAlert.
  ///
  /// In zh, this message translates to:
  /// **'用量提醒'**
  String get editAlert;

  /// No description provided for @editAlertHint.
  ///
  /// In zh, this message translates to:
  /// **'用量達到下面的比例時通知，可以設多個，每個比例每一期只通知一次。約每 15 分鐘檢查一次，省電時系統可能延後。'**
  String get editAlertHint;

  /// No description provided for @editAlertPercent.
  ///
  /// In zh, this message translates to:
  /// **'通知門檻'**
  String get editAlertPercent;

  /// No description provided for @editAlertPercentHelper.
  ///
  /// In zh, this message translates to:
  /// **'每個比例每一期只通知一次，最多 5 個。'**
  String get editAlertPercentHelper;

  /// No description provided for @editAlertPersistent.
  ///
  /// In zh, this message translates to:
  /// **'消不掉的通知'**
  String get editAlertPersistent;

  /// No description provided for @editAlertPersistentHint.
  ///
  /// In zh, this message translates to:
  /// **'一直顯示，直到用量低於門檻（例如新的一期開始）。Android 14 以上的系統允許滑掉它，滑掉後會再顯示。'**
  String get editAlertPersistentHint;

  /// No description provided for @editAlertNoPermission.
  ///
  /// In zh, this message translates to:
  /// **'尚未允許通知，提醒不會顯示。'**
  String get editAlertNoPermission;

  /// No description provided for @cardQuotaLeft.
  ///
  /// In zh, this message translates to:
  /// **'剩 {left}／{quota}'**
  String cardQuotaLeft(String left, String quota);

  /// No description provided for @cardQuotaOver.
  ///
  /// In zh, this message translates to:
  /// **'超出 {over}／{quota}'**
  String cardQuotaOver(String over, String quota);

  /// No description provided for @templateDaily.
  ///
  /// In zh, this message translates to:
  /// **'每天 1 GB'**
  String get templateDaily;

  /// No description provided for @templateWeekly.
  ///
  /// In zh, this message translates to:
  /// **'每 7 天'**
  String get templateWeekly;

  /// No description provided for @templateMonthly.
  ///
  /// In zh, this message translates to:
  /// **'每月'**
  String get templateMonthly;

  /// No description provided for @editFromLink.
  ///
  /// In zh, this message translates to:
  /// **'來自分享連結，確認內容後再儲存。'**
  String get editFromLink;

  /// No description provided for @linkInvalid.
  ///
  /// In zh, this message translates to:
  /// **'連結無法使用。請確認連結完整，並更新 Lowbeam。'**
  String get linkInvalid;

  /// No description provided for @homeShare.
  ///
  /// In zh, this message translates to:
  /// **'複製分享連結'**
  String get homeShare;

  /// No description provided for @shareCopied.
  ///
  /// In zh, this message translates to:
  /// **'已複製連結'**
  String get shareCopied;

  /// No description provided for @shareCopiedPartial.
  ///
  /// In zh, this message translates to:
  /// **'已複製連結，不含 SIM 和指定應用'**
  String get shareCopiedPartial;

  /// No description provided for @editModeWizard.
  ///
  /// In zh, this message translates to:
  /// **'精靈'**
  String get editModeWizard;

  /// No description provided for @editModeManual.
  ///
  /// In zh, this message translates to:
  /// **'手動'**
  String get editModeManual;

  /// No description provided for @editModeLabel.
  ///
  /// In zh, this message translates to:
  /// **'設定方式'**
  String get editModeLabel;

  /// No description provided for @wizardNext.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get wizardNext;

  /// No description provided for @wizardBack.
  ///
  /// In zh, this message translates to:
  /// **'上一步'**
  String get wizardBack;

  /// No description provided for @wizardStepOf.
  ///
  /// In zh, this message translates to:
  /// **'{step}／{total}'**
  String wizardStepOf(int step, int total);

  /// No description provided for @wizardTemplateTitle.
  ///
  /// In zh, this message translates to:
  /// **'從哪種方案開始？'**
  String get wizardTemplateTitle;

  /// No description provided for @wizardTemplateHint.
  ///
  /// In zh, this message translates to:
  /// **'選最接近的一個，之後每一項都能再調整。'**
  String get wizardTemplateHint;

  /// No description provided for @wizardTemplateCustom.
  ///
  /// In zh, this message translates to:
  /// **'自己設定'**
  String get wizardTemplateCustom;

  /// No description provided for @wizardPeriodTitle.
  ///
  /// In zh, this message translates to:
  /// **'什麼時候重置？'**
  String get wizardPeriodTitle;

  /// No description provided for @wizardPeriodHint.
  ///
  /// In zh, this message translates to:
  /// **'用量會從這個時間點重新計算。'**
  String get wizardPeriodHint;

  /// No description provided for @wizardNetworkTitle.
  ///
  /// In zh, this message translates to:
  /// **'統計哪種網路？額度多少？'**
  String get wizardNetworkTitle;

  /// No description provided for @wizardNetworkHint.
  ///
  /// In zh, this message translates to:
  /// **'沒有額度也可以略過，只看用量。'**
  String get wizardNetworkHint;

  /// No description provided for @wizardConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'確認設定'**
  String get wizardConfirmTitle;

  /// No description provided for @wizardConfirmHint.
  ///
  /// In zh, this message translates to:
  /// **'點任一項可以回去修改。'**
  String get wizardConfirmHint;

  /// No description provided for @wizardSumName.
  ///
  /// In zh, this message translates to:
  /// **'名稱'**
  String get wizardSumName;

  /// No description provided for @wizardSumQuota.
  ///
  /// In zh, this message translates to:
  /// **'額度'**
  String get wizardSumQuota;

  /// No description provided for @wizardSumAlert.
  ///
  /// In zh, this message translates to:
  /// **'提醒'**
  String get wizardSumAlert;

  /// No description provided for @wizardNoQuota.
  ///
  /// In zh, this message translates to:
  /// **'不設上限'**
  String get wizardNoQuota;

  /// No description provided for @wizardAlertOff.
  ///
  /// In zh, this message translates to:
  /// **'未開啟'**
  String get wizardAlertOff;

  /// No description provided for @wizardMoreDefault.
  ///
  /// In zh, this message translates to:
  /// **'皆為預設'**
  String get wizardMoreDefault;

  /// No description provided for @editAlertAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增'**
  String get editAlertAdd;

  /// No description provided for @editAlertAddTitle.
  ///
  /// In zh, this message translates to:
  /// **'新增門檻'**
  String get editAlertAddTitle;

  /// No description provided for @editAlertAddInvalid.
  ///
  /// In zh, this message translates to:
  /// **'請輸入 1 到 100 的整數'**
  String get editAlertAddInvalid;

  /// No description provided for @editAlertRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除 {percent}%'**
  String editAlertRemove(int percent);

  /// No description provided for @editBillingDay.
  ///
  /// In zh, this message translates to:
  /// **'每月幾號重置'**
  String get editBillingDay;

  /// No description provided for @editDaySuffix.
  ///
  /// In zh, this message translates to:
  /// **'日'**
  String get editDaySuffix;

  /// No description provided for @editCycleEvery.
  ///
  /// In zh, this message translates to:
  /// **'每幾天重置'**
  String get editCycleEvery;

  /// No description provided for @editRecentDays.
  ///
  /// In zh, this message translates to:
  /// **'往前推幾天'**
  String get editRecentDays;

  /// No description provided for @editSectionBasic.
  ///
  /// In zh, this message translates to:
  /// **'基本'**
  String get editSectionBasic;

  /// No description provided for @editSectionQuota.
  ///
  /// In zh, this message translates to:
  /// **'流量與額度'**
  String get editSectionQuota;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
