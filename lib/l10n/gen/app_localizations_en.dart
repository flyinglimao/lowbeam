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
  String get homeMenuLanguage => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get editAdvanced => 'Advanced';

  @override
  String get homeMenuUnit => 'Data units';

  @override
  String get unit1024Title => '1 GB = 1024 MB (default)';

  @override
  String get unit1024Subtitle => 'Used by some carriers (e.g. Verizon, mineo)';

  @override
  String get unit1000Title => '1 GB = 1000 MB';

  @override
  String get unit1000Subtitle => 'Matches Android’s system settings';

  @override
  String get homeMenuPermissions => 'Permissions & Shizuku';

  @override
  String get homeMenuAbout => 'About Lowbeam';

  @override
  String get homeAddConfig => 'New watch';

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
      'For example: mobile data that resets on the 1st of each month';

  @override
  String get permTitleGate => 'Before you start';

  @override
  String get permTitle => 'Permissions & Shizuku';

  @override
  String get permIntro => 'Lowbeam never connects to the internet.';

  @override
  String get permUsageTitle => 'Usage access';

  @override
  String get permUsageDesc =>
      'Used to read each app’s data usage. Find Lowbeam in the list and turn it on.';

  @override
  String get permPhoneTitle => 'Phone';

  @override
  String get permPhoneDesc =>
      'Optional. Only needed to pick an inserted SIM by name. It never makes calls or reads call history.';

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
      'Only needed to count a single SIM. You can enter its IMSI manually instead.';

  @override
  String get permShizukuReadyBadge => 'Ready';

  @override
  String get permShizukuNoPermBadge => 'Not allowed yet';

  @override
  String get permShizukuNotRunningBadge => 'Not running';

  @override
  String get permShizukuNotRunningDetail =>
      'Open Shizuku and follow its instructions to start it.';

  @override
  String get permShizukuNotInstalledBadge => 'Not installed';

  @override
  String get permShizukuLearnMore => 'About Shizuku';

  @override
  String get permShizukuOpen => 'Open Shizuku';

  @override
  String get permNoticePhoneDenied =>
      'Allow “Phone” under “Permissions” in the app’s settings.';

  @override
  String get permNoticeShizukuDenied =>
      'Allow Lowbeam in Shizuku’s authorization management.';

  @override
  String get permNoticeShizukuOpenFailed =>
      'Couldn’t open it. Please open Shizuku manually.';

  @override
  String get permStart => 'Get started';

  @override
  String get permFinishRequired => 'Allow the required permissions first';

  @override
  String get aboutTitle => 'About Lowbeam';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutPrivacy =>
      'No internet permission. Your data stays on your phone.';

  @override
  String get aboutSectionLinks => 'Links';

  @override
  String get aboutPrivacyPolicy => 'Privacy policy';

  @override
  String get aboutSourceCode => 'Source code';

  @override
  String get aboutReportIssue => 'Report an issue or suggest a feature';

  @override
  String get aboutSponsor => 'Sponsor the author';

  @override
  String get aboutSectionLicense => 'License';

  @override
  String get aboutLicenseName => 'GNU GPL v3 only';

  @override
  String get aboutOssLicenses => 'Open-source licenses';

  @override
  String aboutOpenFailed(String url) {
    return 'Couldn’t open the link. Please visit: $url';
  }

  @override
  String get editTitleNew => 'New watch';

  @override
  String get editTitleEdit => 'Edit watch';

  @override
  String get editNameLabel => 'Name (optional)';

  @override
  String get editNameHint => 'e.g. This month’s bill, Travel roaming';

  @override
  String get editSectionPeriod => 'Period';

  @override
  String get editSectionNetwork => 'Network';

  @override
  String get networkMobile => 'Mobile data';

  @override
  String get networkWifi => 'Wi-Fi (all)';

  @override
  String get editSectionRoaming => 'Roaming';

  @override
  String get editSectionSource => 'Traffic source';

  @override
  String get editSectionSim => 'SIM';

  @override
  String get editSave => 'Save';

  @override
  String get editPeriodInvalid => 'Invalid period';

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
  String get zoneHelp => 'No daylight saving time. Choose the current offset.';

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
  String get editBillingTime => 'Reset time';

  @override
  String get editBillingNote => 'Shorter months use their last day.';

  @override
  String get editRecentSuffix => 'days';

  @override
  String editWillQuery(String range) {
    return 'Range: $range';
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
  String get simLoading => 'Loading…';

  @override
  String get simNotDetected => 'This SIM isn’t currently detected';

  @override
  String get simEditTooltip => 'Edit or delete this SIM';

  @override
  String simDeletedTitle(String name) {
    return '$name (deleted)';
  }

  @override
  String get simDeletedSubtitle => 'Pick another SIM';

  @override
  String get simAddTitle => 'Add a SIM (enter IMSI manually)';

  @override
  String get simLoadFailed => 'Couldn’t load the SIM list.';

  @override
  String get simNoPhonePermission =>
      'The “Phone” permission isn’t allowed yet, so the inserted SIMs can’t be listed.';

  @override
  String simShizukuNote(String hint) {
    return 'Picking a single SIM needs Shizuku or a manually entered IMSI. $hint';
  }

  @override
  String get simShizukuHintNotInstalled => 'Shizuku isn’t installed.';

  @override
  String get simShizukuHintNotRunning => 'Shizuku isn’t running.';

  @override
  String get simShizukuHintNoPermission =>
      'Shizuku hasn’t allowed Lowbeam yet.';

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
  String get pickerNoMatch => 'No matching apps';

  @override
  String get pickerNoApps => 'No installed apps found';

  @override
  String pickerSharedUid(String names) {
    return 'Shared UID: $names';
  }

  @override
  String pickerUsageHint(String range) {
    return 'Sorted by usage for $range';
  }

  @override
  String get simDialogTitleNew => 'Add SIM';

  @override
  String get simDialogTitleEdit => 'Edit SIM';

  @override
  String get simDialogIntro => 'The IMSI is stored only on this phone.';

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
      'It depends on the phone. Try:\n1. Dial *#*#4636#*#* (you may need to press call) and look for IMSI or “Subscriber ID” under “Phone information”.\n2. Settings → About phone → “SIM status”.\n3. Your carrier’s app or support.\n\nIf you can’t find it, use Shizuku.\n\nAn IMSI starts with the country code (Taiwan 466, Japan 440 / 441).';

  @override
  String get simDialogVerify => 'Verify (check last 90 days)';

  @override
  String simVerifyOk(String total) {
    return 'Found $total over the last 90 days — looks correct.';
  }

  @override
  String get simVerifyZero =>
      'Found 0 B. The IMSI may be wrong, or this SIM hasn’t used mobile data in 90 days.';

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
  String get simDialogDeleteUnused => 'This can’t be undone.';

  @override
  String simDialogDeleteUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count watches use',
      one: '1 watch uses',
    );
    return '$_temp0 this SIM. You’ll need to pick another one.';
  }

  @override
  String get statsInfoTitle => 'About these numbers';

  @override
  String get statsInfoGranularity =>
      'Android records usage in blocks of about 2 hours. If a period starts, or ended in the past, partway through a block, that block is split in proportion to time.';

  @override
  String statsInfoRetention(int days) {
    return 'Android keeps only about $days days of statistics.';
  }

  @override
  String get statsInfoRoaming => 'Roaming is determined by Android.';

  @override
  String get statsInfoUnits =>
      'Carriers count differently, so numbers may not match your bill.';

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
      'The inserted SIM’s carrier doesn’t match this IMSI. The card may have been swapped.';

  @override
  String cardIncomplete(int days) {
    return 'Data may be incomplete (Android keeps only about $days days)';
  }

  @override
  String get failUsageAccessTitle => 'Usage access isn’t allowed yet';

  @override
  String get failUsageAccessBody => 'Turn it on in system settings.';

  @override
  String get failPhoneTitle => 'Phone permission isn’t allowed yet';

  @override
  String get failPhoneBody => 'It’s needed to identify SIMs.';

  @override
  String get failShizukuTitle => 'Shizuku required';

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
  String get failSimDeletedBody => 'Edit the watch and pick another SIM.';

  @override
  String get failSimMissingTitle => 'Can’t find this SIM';

  @override
  String failSimMissingBody(String label) {
    return '“$label” isn’t inserted.';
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

  @override
  String get periodMonthly => 'Monthly';

  @override
  String get periodEveryDays => 'Every N days';

  @override
  String get editCycleStart => 'Starts at';

  @override
  String periodCycleDesc(int days, String end, String start, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Resets every $days days at $time · $start – $end',
      one: 'Resets daily at $time · $start – $end',
    );
    return '$_temp0';
  }

  @override
  String get editQuota => 'Data allowance (optional)';

  @override
  String get editQuotaInvalid => 'Enter a number above 0';

  @override
  String get editAlert => 'Usage alert';

  @override
  String get editAlertHint =>
      'Notify when usage reaches each percentage below, once per period for each. You can set several. Usage is checked about every 15 minutes, and the system may delay it to save battery.';

  @override
  String get editAlertPercent => 'Alert at';

  @override
  String get editAlertPercentHelper =>
      'Each level notifies once per period. Up to 5.';

  @override
  String get editAlertPersistent => 'Keep the notification on screen';

  @override
  String get editAlertPersistentHint =>
      'It stays until usage drops below the threshold, such as when a new period starts. Android 14 and later let you swipe it away, and it comes back.';

  @override
  String get editAlertNoPermission =>
      'Notifications aren’t allowed, so the alert won’t show.';

  @override
  String cardQuotaLeft(String left, String quota) {
    return '$left left of $quota';
  }

  @override
  String cardQuotaOver(String over, String quota) {
    return '$over over $quota';
  }

  @override
  String get templateDaily => '1 GB a day';

  @override
  String get templateWeekly => 'Every 7 days';

  @override
  String get templateMonthly => 'Monthly';

  @override
  String get editFromLink => 'From a shared link. Check it before saving.';

  @override
  String get linkInvalid =>
      'This link can’t be used. Check that it’s complete and update Lowbeam.';

  @override
  String get homeShare => 'Copy share link';

  @override
  String get shareCopied => 'Link copied';

  @override
  String get shareCopiedPartial =>
      'Link copied without the SIM and selected apps';

  @override
  String get editModeWizard => 'Guided';

  @override
  String get editModeManual => 'Manual';

  @override
  String get editModeLabel => 'Setup mode';

  @override
  String get wizardNext => 'Next';

  @override
  String get wizardBack => 'Back';

  @override
  String wizardStepOf(int step, int total) {
    return '$step/$total';
  }

  @override
  String get wizardTemplateTitle => 'Which plan is closest?';

  @override
  String get wizardTemplateHint =>
      'Pick the closest one. You can change everything later.';

  @override
  String get wizardTemplateCustom => 'Start from scratch';

  @override
  String get wizardPeriodTitle => 'When does it reset?';

  @override
  String get wizardPeriodHint => 'Usage is counted again from that point.';

  @override
  String get wizardNetworkTitle => 'Which network, and how much data?';

  @override
  String get wizardNetworkHint =>
      'No allowance? Leave it blank and just see usage.';

  @override
  String get wizardConfirmTitle => 'Review';

  @override
  String get wizardConfirmHint => 'Tap any item to change it.';

  @override
  String get wizardSumName => 'Name';

  @override
  String get wizardSumQuota => 'Allowance';

  @override
  String get wizardSumAlert => 'Alerts';

  @override
  String get wizardNoQuota => 'No limit';

  @override
  String get wizardAlertOff => 'Off';

  @override
  String get wizardMoreDefault => 'All default';

  @override
  String get editAlertAdd => 'Add';

  @override
  String get editAlertAddTitle => 'Add alert level';

  @override
  String get editAlertAddInvalid => 'Enter a whole number from 1 to 100';

  @override
  String editAlertRemove(int percent) {
    return 'Remove $percent%';
  }

  @override
  String get editBillingDay => 'Reset day of month';

  @override
  String get editDaySuffix => '';

  @override
  String get editCycleEvery => 'Reset every';

  @override
  String get editRecentDays => 'Look back';

  @override
  String get editSectionBasic => 'Basics';

  @override
  String get editSectionQuota => 'Data and allowance';
}
