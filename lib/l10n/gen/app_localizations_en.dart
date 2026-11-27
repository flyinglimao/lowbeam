// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonDone => 'Done';

  @override
  String get commonOk => 'OK';

  @override
  String get commonAllow => 'Allow';

  @override
  String get commonOpenSettings => 'Open settings';

  @override
  String get commonUnnamed => 'Untitled';

  @override
  String get commonListSeparator => ', ';

  @override
  String get homeNotUpdated => 'Not updated yet';

  @override
  String homeLastUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get homeRefresh => 'Refresh';

  @override
  String get homeMenuStatsInfo => 'About these numbers';

  @override
  String get homeMenuUnit => 'Data units';

  @override
  String get unit1024Title => '1 GB = 1024 MB (default)';

  @override
  String get unit1024Subtitle =>
      'Used by some carriers (e.g. Verizon, mineo); closer to the usage their apps show';

  @override
  String get unit1000Title => '1 GB = 1000 MB';

  @override
  String get unit1000Subtitle =>
      'Matches the figures in Android’s system settings';

  @override
  String get homeMenuPermissions => 'Permissions & Shizuku';

  @override
  String get homeMenuAbout => 'About Lowbeam';

  @override
  String get homeAddConfig => 'New watch';

  @override
  String get homeActionsPrompt => 'What would you like to do with this watch?';

  @override
  String get homeDuplicate => 'Duplicate';

  @override
  String get homeDuplicated => 'Duplicated';

  @override
  String homeCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get homeDeleteTitle => 'Delete this watch?';

  @override
  String homeDeleteBody(String name) {
    return '“$name” will be deleted. This can’t be undone.';
  }

  @override
  String get homeEmptyTitle => 'No watches yet';

  @override
  String get homeEmptyBody =>
      'A watch is a period plus some conditions, for example “all traffic since the 1st of each month”.';

  @override
  String get homeFootnote =>
      'Each watch counts either mobile data or Wi-Fi. Android records usage in time blocks, so figures at the edges of a period are pro-rated estimates.';

  @override
  String get permTitleGate => 'Before you start';

  @override
  String get permTitle => 'Permissions & Shizuku';

  @override
  String get permIntro =>
      'Lowbeam only reads the data usage that your phone’s system already records. It never connects to the internet and never sends your data anywhere. The two items below are required.';

  @override
  String get permUsageTitle => 'Usage access';

  @override
  String get permUsageDesc =>
      'Lets Lowbeam read the per-app traffic your phone records. Find Lowbeam in the system settings list and turn it on.';

  @override
  String get permPhoneTitle => 'Phone';

  @override
  String get permPhoneDesc =>
      'Used to tell which SIM cards are currently inserted. It never makes calls or reads call history.';

  @override
  String get permBadgeGranted => 'Allowed';

  @override
  String get permBadgeRequiredMissing => 'Required · Not allowed';

  @override
  String get permBadgeMissing => 'Not allowed';

  @override
  String get permShizukuTitle => 'Shizuku (optional)';

  @override
  String get permShizukuIntro =>
      'Only needed if you want to count a single SIM separately. If you only look at all SIMs combined, you can ignore it. If you want per-SIM numbers without Shizuku, you can enter the IMSI manually in a watch’s settings.';

  @override
  String get permShizukuReadyBadge => 'Ready';

  @override
  String get permShizukuReadyDetail =>
      'Shizuku is running and Lowbeam is allowed.';

  @override
  String get permShizukuNoPermBadge => 'Not allowed yet';

  @override
  String get permShizukuNoPermDetail =>
      'Shizuku is running, but Lowbeam isn’t allowed yet.';

  @override
  String get permShizukuNotRunningBadge => 'Not running';

  @override
  String get permShizukuNotRunningDetail =>
      'Shizuku is installed but not running. Open it and follow its instructions to start it.';

  @override
  String get permShizukuNotInstalledBadge => 'Not installed';

  @override
  String get permShizukuNotInstalledDetail =>
      'Shizuku isn’t installed on this phone.';

  @override
  String get permShizukuLearnMore => 'About Shizuku';

  @override
  String get permShizukuOpen => 'Open Shizuku';

  @override
  String get permNoticePhoneDenied =>
      'Android won’t ask again. Open the app’s settings page, go to “Permissions” and allow “Phone” manually.';

  @override
  String get permNoticeShizukuDenied =>
      'You previously chose “Deny and don’t ask again”. Open Shizuku and allow this app in its authorization management.';

  @override
  String get permNoticeShizukuOpenFailed =>
      'Couldn’t open it. Please open Shizuku manually.';

  @override
  String get permStart => 'Get started';

  @override
  String get permFinishRequired =>
      'Complete the two required items above first';

  @override
  String get aboutTitle => 'About Lowbeam';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutTagline =>
      'A personal data usage watcher. Free and open source.';

  @override
  String get aboutPrivacy =>
      'This app doesn’t request the INTERNET permission. It only reads the usage statistics your system records and never sends any data out.';

  @override
  String get aboutSectionLinks => 'Links';

  @override
  String get aboutSourceCode => 'Source code';

  @override
  String get aboutReportIssue => 'Report an issue or suggest a feature';

  @override
  String get aboutSponsor => 'Sponsor the author';

  @override
  String get aboutSponsorSubtitle =>
      'Through GitHub Sponsors — entirely optional';

  @override
  String get aboutSectionLicense => 'License';

  @override
  String get aboutLicenseName => 'GNU GPL v3 or later';

  @override
  String get aboutLicenseSummary =>
      'You are free to use, study, modify and share this app. If you distribute a modified version, you must release its source code under the same license.';

  @override
  String get aboutOssLicenses => 'Open-source licenses';

  @override
  String get aboutOssLicensesSubtitle =>
      'Flutter, Shizuku and other components used';

  @override
  String aboutOpenFailed(String url) {
    return 'Couldn’t open the link. Please visit: $url';
  }

  @override
  String get editTitleNew => 'New watch';

  @override
  String get editTitleEdit => 'Edit watch';

  @override
  String get editNameLabel => 'Name';

  @override
  String get editNameHint => 'e.g. This month’s bill, Travel roaming';

  @override
  String get editNameRequired => 'Please enter a name';

  @override
  String get editSectionPeriod => 'Period';

  @override
  String get editSectionNetwork => 'Network';

  @override
  String get networkMobile => 'Mobile data';

  @override
  String get networkWifi => 'Wi-Fi (all)';

  @override
  String get networkWifiNote =>
      'Counts all Wi-Fi networks combined. Android doesn’t let apps pick out a single Wi-Fi network.';

  @override
  String get editSectionRoaming => 'Roaming';

  @override
  String get editSectionSource => 'Traffic source';

  @override
  String get editSectionSim => 'SIM';

  @override
  String get editSave => 'Save';

  @override
  String get editPeriodInvalid =>
      'The period settings are invalid. Please check them.';

  @override
  String get editPickAtLeastOne => 'Select at least one app or special item';

  @override
  String get roamingAll => 'All';

  @override
  String get roamingOnly => 'Roaming only';

  @override
  String get roamingNone => 'Non-roaming only';

  @override
  String get sourceAll => 'All';

  @override
  String get sourceExcludeTethering => 'Exclude tethering';

  @override
  String get sourceOnlyTethering => 'Tethering only';

  @override
  String get sourceApps => 'Selected apps';

  @override
  String get sourceNoAppsChip => 'No apps selected';

  @override
  String sourceAppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps',
      one: '1 app',
    );
    return '$_temp0';
  }

  @override
  String get specialTethering => 'Tethering';

  @override
  String get specialRemoved => 'Uninstalled apps';

  @override
  String get periodTypeFixed => 'Fixed range';

  @override
  String get periodTypeBilling => 'Billing cycle';

  @override
  String get periodTypeRecent => 'Last N days';

  @override
  String periodFixedDesc(String end, String start) {
    return 'Fixed range · $start – $end';
  }

  @override
  String periodBillingDesc(int day, String end, String start, String time) {
    return 'Resets on day $day at $time · $start – $end';
  }

  @override
  String periodRecentDesc(int days, String end, String start) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Last $_temp0 · $start – $end';
  }

  @override
  String periodZoneSuffix(String zone) {
    return ' ($zone)';
  }

  @override
  String get zoneLabel => 'Time zone';

  @override
  String zoneDevice(String offset) {
    return 'Device time zone (currently $offset)';
  }

  @override
  String get zoneHelp =>
      'Billing-cycle reset times and fixed-range times are calculated in this time zone. Daylight saving time isn’t handled; in regions that use it, choose the offset currently in effect.';

  @override
  String zoneChoice(String example, String offset) {
    return '$offset ($example)';
  }

  @override
  String get zoneExampleIndia => 'India';

  @override
  String get zoneExampleThaiVietnam => 'Thailand, Vietnam';

  @override
  String get zoneExampleEastAsia => 'Taiwan, China, Hong Kong, Singapore';

  @override
  String get zoneExampleJapanKorea => 'Japan, South Korea';

  @override
  String get editStart => 'Start';

  @override
  String get editEnd => 'End';

  @override
  String get editEndBeforeStart => 'The end must be after the start';

  @override
  String get editBillingPrefix => 'Resets on day';

  @override
  String get editBillingSuffix => 'of each month';

  @override
  String get editBillingTime => 'Reset time';

  @override
  String get editBillingNote =>
      'If the day is past the end of the month, the last day is used (for example, day 31 resets on the 28th or 29th in February).';

  @override
  String get editRecentPrefix => 'Last';

  @override
  String get editRecentSuffix => 'days (counting back from now)';

  @override
  String editWillQuery(String range) {
    return 'Will query: $range';
  }

  @override
  String editPossiblyIncomplete(int days) {
    return 'The start is more than $days days ago, so the data may be incomplete.';
  }

  @override
  String get editAppsNone => 'No apps selected';

  @override
  String editAppsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps selected',
      one: '1 app selected',
    );
    return '$_temp0';
  }

  @override
  String editAlsoIncludes(String items) {
    return 'Also includes: $items';
  }

  @override
  String get simAll => 'All SIMs';

  @override
  String get simNeedsShizuku => 'Shizuku required';

  @override
  String simKeyError(String reason) {
    return 'Couldn’t read this SIM’s identifier: $reason';
  }

  @override
  String get simUnknownReason => 'unknown reason';

  @override
  String get simOnlyThisCard => 'Counts traffic from this SIM only';

  @override
  String get simLoading => 'Loading…';

  @override
  String get simNotDetected => 'This SIM isn’t currently detected';

  @override
  String simSavedSubtitle(String label) {
    return '$label · No Shizuku needed';
  }

  @override
  String get simEditTooltip => 'Edit or delete this SIM';

  @override
  String simDeletedTitle(String name) {
    return '$name (deleted)';
  }

  @override
  String get simDeletedSubtitle =>
      'This SIM was removed from the list. Please pick another one.';

  @override
  String get simAddTitle => 'Add a SIM (enter IMSI manually)';

  @override
  String get simAddSubtitle => 'Enter it once, then pick it in any watch';

  @override
  String get simLoadFailed => 'Couldn’t load the SIM list.';

  @override
  String get simNoPhonePermission =>
      'The “Phone” permission isn’t allowed yet, so the inserted SIMs can’t be listed.';

  @override
  String simShizukuNote(String hint) {
    return 'Picking a single SIM needs Shizuku: Android doesn’t let regular apps read a SIM’s identifiers, so they have to be read through Shizuku. ${hint}You can also use “Add a SIM (enter IMSI manually)” instead — you only enter it once.';
  }

  @override
  String get simShizukuHintNotInstalled =>
      'It isn’t installed on this phone right now. ';

  @override
  String get simShizukuHintNotRunning =>
      'It’s installed but not running right now. ';

  @override
  String get simShizukuHintNoPermission => 'It hasn’t allowed this app yet. ';

  @override
  String get simViewShizuku => 'View Shizuku status';

  @override
  String get pickerTitle => 'Select apps';

  @override
  String pickerTitleCount(int count) {
    return 'Select apps ($count selected)';
  }

  @override
  String get pickerSearchHint => 'Search by app name or package';

  @override
  String pickerLoadFailed(String error) {
    return 'Couldn’t load the app list: $error';
  }

  @override
  String get pickerTetheringSubtitle =>
      'Traffic shared with other devices (tethering)';

  @override
  String get pickerRemovedSubtitle =>
      'Traffic left behind by apps that have since been uninstalled';

  @override
  String get pickerNoMatch => 'No matching apps';

  @override
  String get pickerNoApps => 'No installed apps found';

  @override
  String pickerSharedUid(String names) {
    return 'Shared UID: $names';
  }

  @override
  String pickerUsageHint(String range) {
    return 'Usage for $range (source filter not applied), sorted by usage.';
  }

  @override
  String get simDialogTitleNew => 'Add SIM';

  @override
  String get simDialogTitleEdit => 'Edit SIM';

  @override
  String get simDialogIntro =>
      'Enter the SIM’s IMSI (subscriber identity). Android’s traffic statistics use it to tell cards apart. Enter it once, and every watch can pick it afterwards — no Shizuku needed. It is stored only on this phone.';

  @override
  String get simDialogNameLabel => 'Name (optional)';

  @override
  String get simDialogNameHint => 'e.g. Japan main SIM, Travel SIM';

  @override
  String get simDialogImsiLabel => 'IMSI (14–15 digits)';

  @override
  String get simDialogImsiError => 'Must be 14–15 digits';

  @override
  String get simDialogHowTitle => 'How do I find my IMSI?';

  @override
  String get simDialogHowBody =>
      'There is no location that works on every phone. These are common ones, and not every model has them:\n1. Open the dialer and enter *#*#4636#*#* (some phones open it right away, others need you to press the call button), then go to “Phone information” and look for IMSI or “Subscriber ID”.\n2. Settings → About phone → “SIM status” (or “SIM card info”). Some brands list the IMSI there.\n3. Your carrier’s app or customer support.\n\nIf you can’t find it in any of these, use Shizuku so the app can read it itself.\n\nAn IMSI starts with a 3-digit country code (Taiwan 466, Japan 440 / 441) followed by a 2–3 digit carrier code, 15 digits in total.';

  @override
  String get simDialogVerify => 'Verify (check last 90 days)';

  @override
  String simVerifyOk(String total) {
    return 'Found $total over the last 90 days — looks correct.';
  }

  @override
  String get simVerifyZero =>
      'Found 0 B. The IMSI may be wrong, or this SIM may not have used mobile data in the last 90 days.';

  @override
  String get simVerifyMismatch =>
      '\nNote: the SIMs currently inserted belong to a different carrier than this IMSI.';

  @override
  String simVerifyError(String error) {
    return 'Verification failed: $error';
  }

  @override
  String simDialogDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get simDialogDeleteUnused =>
      'It will be removed from your saved SIMs. This can’t be undone.';

  @override
  String simDialogDeleteUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count watches are',
      one: '1 watch is',
    );
    return '$_temp0 using this SIM. After deleting it, they will show “This SIM was deleted” and you’ll need to pick another one.';
  }

  @override
  String get statsInfoTitle => 'About these numbers';

  @override
  String get statsInfoGranularity =>
      'Android records traffic in time blocks (about 2 hours each). When a period starts or ends partway through a block, only a share of that block proportional to the time is counted, so figures at the edges are estimates and may be higher or lower than the real amount.';

  @override
  String statsInfoRetention(int days) {
    return 'Android keeps statistics for only about $days days, so older traffic can’t be queried. Watches that start earlier than that are marked “Data may be incomplete”.';
  }

  @override
  String get statsInfoRoaming =>
      'Whether traffic counts as roaming is decided by Android at the time it happened. Tethering and uninstalled apps are counted separately.';

  @override
  String get statsInfoUnits =>
      'Carriers don’t all convert to GB the same way: some use 1 GB = 1024 MB, while Android’s system settings use 1 GB = 1000 MB. You can switch under “Data units” in the menu; the default is 1024.';

  @override
  String get statsInfoBilling =>
      'Carriers may differ from your phone in whether they count packet headers, how they round and when the billing day starts, so even with the right unit the numbers won’t exactly match your bill.';

  @override
  String get statsInfoGotIt => 'Got it';

  @override
  String cardDownload(String bytes) {
    return 'Down $bytes';
  }

  @override
  String cardUpload(String bytes) {
    return 'Up $bytes';
  }

  @override
  String get cardCarrierMismatch =>
      'The inserted SIM belongs to a different carrier than this IMSI — the card may have been swapped.';

  @override
  String cardIncomplete(int days) {
    return 'Data may be incomplete (Android keeps only about $days days)';
  }

  @override
  String get failUsageAccessTitle => 'Usage access isn’t allowed yet';

  @override
  String get failUsageAccessBody =>
      'Allow this app to access usage data in the system settings first, otherwise traffic can’t be read.';

  @override
  String get failPhoneTitle => 'Phone permission isn’t allowed yet';

  @override
  String get failPhoneBody =>
      'The “Phone” permission is needed to identify the SIMs that are inserted.';

  @override
  String get failShizukuTitle => 'Shizuku required';

  @override
  String failShizukuBody(String detail) {
    return 'Counting a single SIM’s traffic separately requires Shizuku. $detail';
  }

  @override
  String get failShizukuNotInstalled =>
      'Shizuku isn’t installed on this phone.';

  @override
  String get failShizukuNotRunning =>
      'Shizuku isn’t running. Please start it first.';

  @override
  String get failShizukuNoPermission => 'Please allow this app in Shizuku.';

  @override
  String get failShizukuGeneric =>
      'Please make sure Shizuku is running and has authorized this app.';

  @override
  String get failSimDeletedTitle => 'This SIM was deleted';

  @override
  String get failSimDeletedBody =>
      'The SIM used by this watch was deleted from your saved SIMs. Edit the watch and pick another one.';

  @override
  String get failSimMissingTitle => 'Can’t find this SIM';

  @override
  String failSimMissingBody(String label) {
    return '“$label” isn’t inserted right now. It may have been removed or swapped. You can edit this watch to pick a different SIM.';
  }

  @override
  String get failSimIdTitle => 'Can’t read this SIM’s data';

  @override
  String failSimIdBody(String reason) {
    return 'Make sure Shizuku is working, then refresh.$reason';
  }

  @override
  String failSimIdReason(String detail) {
    return '\nReason: $detail';
  }

  @override
  String get failQueryTitle => 'Query failed';

  @override
  String get failQueryEmpty => 'The system returned no traffic data.';

  @override
  String failTitleBody(String body, String title) {
    return '$title: $body';
  }
}
