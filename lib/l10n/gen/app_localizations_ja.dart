// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonDelete => '削除';

  @override
  String get commonDone => '完了';

  @override
  String get commonOk => 'OK';

  @override
  String get commonAllow => '許可';

  @override
  String get commonOpenSettings => '設定を開く';

  @override
  String get commonUnnamed => '名称未設定';

  @override
  String get commonListSeparator => '、';

  @override
  String get homeNotUpdated => 'まだ更新されていません';

  @override
  String homeLastUpdated(String time) {
    return '最終更新 $time';
  }

  @override
  String get homeRefresh => '再読み込み';

  @override
  String get homeMenuStatsInfo => 'この数値について';

  @override
  String get homeMenuLanguage => '言語';

  @override
  String get languageSystem => 'システムの設定に従う';

  @override
  String get editAdvanced => '詳細設定';

  @override
  String get homeMenuUnit => '通信量の単位';

  @override
  String get unit1024Title => '1 GB = 1024 MB（既定）';

  @override
  String get unit1024Subtitle => '一部の事業者で採用（Verizon、mineo など）';

  @override
  String get unit1000Title => '1 GB = 1000 MB';

  @override
  String get unit1000Subtitle => 'Android のシステム設定と同じ';

  @override
  String get homeMenuPermissions => '権限と Shizuku';

  @override
  String get homeMenuAbout => 'Lowbeam について';

  @override
  String get homeAddConfig => '観察設定を追加';

  @override
  String get homeDuplicate => '複製';

  @override
  String get homeDuplicated => '複製しました';

  @override
  String homeCopyName(String name) {
    return '$name のコピー';
  }

  @override
  String get homeDeleteTitle => 'この観察設定を削除しますか？';

  @override
  String homeDeleteBody(String name) {
    return '「$name」を削除します。この操作は元に戻せません。';
  }

  @override
  String get homeEmptyTitle => '観察設定がまだありません';

  @override
  String get homeEmptyBody => '例：毎月1日にリセットするモバイルデータ通信量';

  @override
  String get permTitleGate => 'はじめに';

  @override
  String get permTitle => '権限と Shizuku';

  @override
  String get permIntro => 'Lowbeam はインターネットに接続しません。';

  @override
  String get permUsageTitle => '使用状況へのアクセス';

  @override
  String get permUsageDesc => 'アプリごとの通信量を読み取ります。一覧の Lowbeam をオンにしてください。';

  @override
  String get permPhoneTitle => '電話';

  @override
  String get permPhoneDesc => '任意。挿入中の SIM を一覧から選ぶときだけ必要です。発信や通話履歴の読み取りはしません。';

  @override
  String get permBadgeGranted => '許可済み';

  @override
  String get permBadgeRequiredMissing => '必須・未許可';

  @override
  String get permBadgeMissing => '未許可';

  @override
  String get permShizukuTitle => 'Shizuku（任意）';

  @override
  String get permShizukuIntro => '特定の SIM を集計する場合のみ必要です。IMSI の手動入力でも代用できます。';

  @override
  String get permShizukuReadyBadge => '利用可能';

  @override
  String get permShizukuNoPermBadge => '未許可';

  @override
  String get permShizukuNotRunningBadge => '停止中';

  @override
  String get permShizukuNotRunningDetail => 'Shizuku を開き、画面の案内に従って起動してください。';

  @override
  String get permShizukuNotInstalledBadge => '未インストール';

  @override
  String get permShizukuLearnMore => 'Shizuku について';

  @override
  String get permShizukuOpen => 'Shizuku を開く';

  @override
  String get permNoticePhoneDenied => 'アプリの設定の「権限」で「電話」を許可してください。';

  @override
  String get permNoticeShizukuDenied => 'Shizuku の認可管理で Lowbeam を許可してください。';

  @override
  String get permNoticeShizukuOpenFailed => '開けませんでした。Shizuku を手動で開いてください。';

  @override
  String get permStart => '使い始める';

  @override
  String get permFinishRequired => '必須の権限を許可してください';

  @override
  String get aboutTitle => 'Lowbeam について';

  @override
  String aboutVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get aboutPrivacy => 'インターネット権限はありません。データは端末の外に送信されません。';

  @override
  String get aboutSectionLinks => 'リンク';

  @override
  String get aboutPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get aboutSourceCode => 'ソースコード';

  @override
  String get aboutReportIssue => '不具合の報告・ご要望';

  @override
  String get aboutSponsor => '開発者を支援する';

  @override
  String get aboutSectionLicense => 'ライセンス';

  @override
  String get aboutLicenseName => 'GNU GPL v3 のみ';

  @override
  String get aboutOssLicenses => 'オープンソースライセンス';

  @override
  String aboutOpenFailed(String url) {
    return 'リンクを開けませんでした。次の URL を開いてください：$url';
  }

  @override
  String get editTitleNew => '観察設定を追加';

  @override
  String get editTitleEdit => '観察設定を編集';

  @override
  String get editNameLabel => '名前（任意）';

  @override
  String get editNameHint => '例：今月の請求、旅行ローミング';

  @override
  String get editSectionPeriod => '期間';

  @override
  String get editSectionNetwork => 'ネットワーク';

  @override
  String get networkMobile => 'モバイルデータ';

  @override
  String get networkWifi => 'Wi-Fi（すべて）';

  @override
  String get editSectionRoaming => 'ローミング';

  @override
  String get editSectionSource => '通信の発生元';

  @override
  String get editSectionSim => 'SIM';

  @override
  String get editSave => '保存';

  @override
  String get editPeriodInvalid => '期間の設定に誤りがあります';

  @override
  String get editPickAtLeastOne => 'アプリまたは特別項目を1つ以上選択してください';

  @override
  String get roamingAll => 'すべて';

  @override
  String get roamingOnly => 'ローミングのみ';

  @override
  String get roamingNone => 'ローミング以外のみ';

  @override
  String get sourceAll => 'すべて';

  @override
  String get sourceExcludeTethering => 'テザリングを除く';

  @override
  String get sourceOnlyTethering => 'テザリングのみ';

  @override
  String get sourceApps => '指定したアプリ';

  @override
  String get sourceNoAppsChip => 'アプリ未選択';

  @override
  String sourceAppCount(int count) {
    return '$count 個のアプリ';
  }

  @override
  String get specialTethering => 'テザリング';

  @override
  String get specialRemoved => '削除済みのアプリ';

  @override
  String get periodTypeFixed => '固定期間';

  @override
  String get periodTypeBilling => '請求サイクル';

  @override
  String get periodTypeRecent => '直近 N 日';

  @override
  String periodFixedDesc(String end, String start) {
    return '固定期間 · $start – $end';
  }

  @override
  String periodBillingDesc(int day, String end, String start, String time) {
    return '毎月 $day 日 $time にリセット · $start – $end';
  }

  @override
  String periodRecentDesc(int days, String end, String start) {
    return '直近 $days 日間 · $start – $end';
  }

  @override
  String periodZoneSuffix(String zone) {
    return '（$zone）';
  }

  @override
  String get zoneLabel => 'タイムゾーン';

  @override
  String zoneDevice(String offset) {
    return '端末のタイムゾーン（現在 $offset）';
  }

  @override
  String get zoneHelp => '夏時間には対応していません。現在のオフセットを選んでください。';

  @override
  String zoneChoice(String example, String offset) {
    return '$offset（$example）';
  }

  @override
  String get zoneExampleIndia => 'インド';

  @override
  String get zoneExampleThaiVietnam => 'タイ、ベトナム';

  @override
  String get zoneExampleEastAsia => '台湾、中国、香港、シンガポール';

  @override
  String get zoneExampleJapanKorea => '日本、韓国';

  @override
  String get editStart => '開始';

  @override
  String get editEnd => '終了';

  @override
  String get editEndBeforeStart => '終了は開始より後にしてください';

  @override
  String get editBillingTime => 'リセット時刻';

  @override
  String get editBillingNote => '日数が足りない月は月末になります。';

  @override
  String get editRecentSuffix => '日間';

  @override
  String editWillQuery(String range) {
    return '照会範囲：$range';
  }

  @override
  String editPossiblyIncomplete(int days) {
    return '開始日時が $days 日より前のため、データが不完全な可能性があります。';
  }

  @override
  String get editAppsNone => 'アプリが未選択です';

  @override
  String editAppsSelected(int count) {
    return '$count 個のアプリを選択中';
  }

  @override
  String editAlsoIncludes(String items) {
    return '追加：$items';
  }

  @override
  String get simAll => 'すべての SIM';

  @override
  String get simNeedsShizuku => 'Shizuku が必要';

  @override
  String simKeyError(String reason) {
    return 'この SIM の識別子を読み取れません：$reason';
  }

  @override
  String get simUnknownReason => '原因不明';

  @override
  String get simLoading => '読み込み中…';

  @override
  String get simNotDetected => 'この SIM は現在検出されていません';

  @override
  String get simEditTooltip => 'この SIM を編集または削除';

  @override
  String simDeletedTitle(String name) {
    return '$name（削除済み）';
  }

  @override
  String get simDeletedSubtitle => '別の SIM を選択してください';

  @override
  String get simAddTitle => 'SIM を追加（IMSI を手動入力）';

  @override
  String get simLoadFailed => 'SIM の一覧を読み込めませんでした。';

  @override
  String get simNoPhonePermission => '「電話」権限がまだ許可されていないため、挿入中の SIM を表示できません。';

  @override
  String simShizukuNote(String hint) {
    return '特定の SIM の指定には、Shizuku か IMSI の手動入力が必要です。$hint';
  }

  @override
  String get simShizukuHintNotInstalled => 'Shizuku は未インストールです。';

  @override
  String get simShizukuHintNotRunning => 'Shizuku は停止中です。';

  @override
  String get simShizukuHintNoPermission => 'Shizuku で Lowbeam が未許可です。';

  @override
  String get simViewShizuku => 'Shizuku の状態を確認';

  @override
  String get pickerTitle => 'アプリを選択';

  @override
  String pickerTitleCount(int count) {
    return 'アプリを選択（$count 件選択中）';
  }

  @override
  String get pickerSearchHint => 'アプリ名またはパッケージ名で検索';

  @override
  String pickerLoadFailed(String error) {
    return 'アプリの一覧を読み込めませんでした：$error';
  }

  @override
  String get pickerNoMatch => '一致するアプリがありません';

  @override
  String get pickerNoApps => 'インストール済みのアプリが見つかりません';

  @override
  String pickerSharedUid(String names) {
    return 'UID を共有：$names';
  }

  @override
  String pickerUsageHint(String range) {
    return '$range の使用量順';
  }

  @override
  String get simDialogTitleNew => 'SIM を追加';

  @override
  String get simDialogTitleEdit => 'SIM を編集';

  @override
  String get simDialogIntro => 'IMSI はこの端末にのみ保存されます。';

  @override
  String get simDialogNameLabel => '名前（任意）';

  @override
  String get simDialogNameHint => '例：日本のメイン SIM、旅行用 SIM';

  @override
  String get simDialogImsiLabel => 'IMSI（14〜15桁の数字）';

  @override
  String get simDialogImsiError => '14〜15桁の数字で入力してください';

  @override
  String get simDialogHowTitle => 'IMSI の調べ方';

  @override
  String get simDialogHowBody =>
      '機種によって異なります。次の方法を試してください。\n1. ダイヤル画面で *#*#4636#*#* を入力し（発信ボタンが必要な場合あり）、「端末情報」で IMSI か「加入者 ID」を探します。\n2. 設定 → デバイス情報 →「SIM のステータス」。\n3. 通信事業者のアプリまたはサポート窓口。\n\n見つからない場合は Shizuku を使ってください。\n\nIMSI は国コード（台湾 466、日本 440 / 441）で始まります。';

  @override
  String get simDialogVerify => '確認（直近90日を照会）';

  @override
  String simVerifyOk(String total) {
    return '直近90日で合計 $total を確認できました。正しく入力されているようです。';
  }

  @override
  String get simVerifyZero =>
      '0 B でした。IMSI が誤っているか、この SIM は直近90日間データ通信をしていません。';

  @override
  String get simVerifyMismatch =>
      '\n注意：現在挿入されている SIM は、この IMSI とは別の通信事業者のものです。';

  @override
  String simVerifyError(String error) {
    return '確認に失敗しました：$error';
  }

  @override
  String simDialogDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get simDialogDeleteUnused => 'この操作は元に戻せません。';

  @override
  String simDialogDeleteUsed(int count) {
    return '$count 件の観察設定がこの SIM を使用中です。削除後は選び直してください。';
  }

  @override
  String get statsInfoTitle => 'この数値について';

  @override
  String get statsInfoGranularity =>
      'システムは約2時間単位で記録します。期間の開始や過去の終了が区切りの途中の場合、その区切りは時間の割合で按分します。';

  @override
  String statsInfoRetention(int days) {
    return 'システムの統計の保持期間は約 $days 日です。';
  }

  @override
  String get statsInfoRoaming => 'ローミングはシステムの判定に従います。';

  @override
  String get statsInfoUnits => '事業者の計算方法は異なるため、請求の数値と一致しないことがあります。';

  @override
  String get statsInfoGotIt => 'OK';

  @override
  String cardDownload(String bytes) {
    return 'ダウンロード $bytes';
  }

  @override
  String cardUpload(String bytes) {
    return 'アップロード $bytes';
  }

  @override
  String get cardCarrierMismatch =>
      '挿入中の SIM と IMSI の事業者が異なります。SIM が入れ替わった可能性があります。';

  @override
  String cardIncomplete(int days) {
    return 'データが不完全な可能性があります（システムの保持期間は約 $days 日）';
  }

  @override
  String get failUsageAccessTitle => '使用状況へのアクセスが未許可です';

  @override
  String get failUsageAccessBody => 'システム設定でオンにしてください。';

  @override
  String get failPhoneTitle => '電話の権限が未許可です';

  @override
  String get failPhoneBody => 'SIM の識別に必要です。';

  @override
  String get failShizukuTitle => 'Shizuku が必要です';

  @override
  String get failShizukuNotInstalled => 'この端末には Shizuku がインストールされていません。';

  @override
  String get failShizukuNotRunning => 'Shizuku が起動していません。先に起動してください。';

  @override
  String get failShizukuNoPermission => 'Shizuku でこのアプリを許可してください。';

  @override
  String get failShizukuGeneric => 'Shizuku が起動していて、このアプリが許可されていることを確認してください。';

  @override
  String get failSimDeletedTitle => 'この SIM は削除されました';

  @override
  String get failSimDeletedBody => '観察設定を編集して SIM を選び直してください。';

  @override
  String get failSimMissingTitle => 'この SIM が見つかりません';

  @override
  String failSimMissingBody(String label) {
    return '「$label」は挿入されていません。';
  }

  @override
  String get failSimIdTitle => 'この SIM の情報を読み取れません';

  @override
  String failSimIdBody(String reason) {
    return 'Shizuku の動作を確認して再読み込みしてください。$reason';
  }

  @override
  String failSimIdReason(String detail) {
    return '\n原因：$detail';
  }

  @override
  String get failQueryTitle => '照会に失敗しました';

  @override
  String get failQueryEmpty => 'システムから通信量のデータが返されませんでした。';

  @override
  String failTitleBody(String body, String title) {
    return '$title：$body';
  }

  @override
  String get periodMonthly => '毎月';

  @override
  String get periodEveryDays => 'N 日ごと';

  @override
  String get editCycleStart => '開始日時';

  @override
  String periodCycleDesc(int days, String end, String start, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 日ごとの $time にリセット · $start – $end',
      one: '毎日 $time にリセット · $start – $end',
    );
    return '$_temp0';
  }

  @override
  String get editQuota => 'データ容量（任意）';

  @override
  String get editQuotaInvalid => '0 より大きい数値を入力してください';

  @override
  String get editAlert => '使用量のお知らせ';

  @override
  String get editAlertHint =>
      '使用量が下の割合に達するたびに通知します（割合ごとに 1 期間 1 回）。複数設定できます。確認は約 15 分ごとで、省電力のため遅れることがあります。';

  @override
  String get editAlertPercent => '通知する割合';

  @override
  String get editAlertPercentHelper => '各しきい値は1期間に1回だけ通知します。最大5つ。';

  @override
  String get editAlertPersistent => '消えない通知にする';

  @override
  String get editAlertPersistentHint =>
      '使用量がしきい値を下回る（新しい期間が始まるなど）まで表示し続けます。Android 14 以降ではスワイプで消せますが、消しても再表示されます。';

  @override
  String get editAlertNoPermission => '通知が許可されていないため、お知らせは表示されません。';

  @override
  String cardQuotaLeft(String left, String quota) {
    return '残り $left／$quota';
  }

  @override
  String cardQuotaOver(String over, String quota) {
    return '$over 超過／$quota';
  }

  @override
  String get templateDaily => '1日 1 GB';

  @override
  String get templateWeekly => '7日ごと';

  @override
  String get templateMonthly => '毎月';

  @override
  String get editFromLink => '共有リンクの内容です。確認してから保存してください。';

  @override
  String get linkInvalid => 'このリンクは使えません。リンクが完全か確認し、Lowbeam を更新してください。';

  @override
  String get homeShare => '共有リンクをコピー';

  @override
  String get shareCopied => 'リンクをコピーしました';

  @override
  String get shareCopiedPartial => 'SIM と指定アプリを除いたリンクをコピーしました';

  @override
  String get editModeWizard => 'ガイド';

  @override
  String get editModeManual => '手動';

  @override
  String get editModeLabel => '設定方法';

  @override
  String get wizardNext => '次へ';

  @override
  String get wizardBack => '戻る';

  @override
  String wizardStepOf(int step, int total) {
    return '$step/$total';
  }

  @override
  String get wizardTemplateTitle => 'どのプランに近いですか？';

  @override
  String get wizardTemplateHint => '近いものを選んでください。あとからすべて変更できます。';

  @override
  String get wizardTemplateCustom => '一から設定';

  @override
  String get wizardPeriodTitle => 'いつリセットされますか？';

  @override
  String get wizardPeriodHint => 'その時点から使用量を数え直します。';

  @override
  String get wizardNetworkTitle => 'どのネットワーク？データ量は？';

  @override
  String get wizardNetworkHint => '上限がなければ空欄でも構いません。';

  @override
  String get wizardConfirmTitle => '設定の確認';

  @override
  String get wizardConfirmHint => '項目をタップすると戻って修正できます。';

  @override
  String get wizardSumName => '名前';

  @override
  String get wizardSumQuota => '上限';

  @override
  String get wizardSumAlert => '通知';

  @override
  String get wizardNoQuota => '上限なし';

  @override
  String get wizardAlertOff => 'オフ';

  @override
  String get wizardMoreDefault => 'すべて初期値';

  @override
  String get editAlertAdd => '追加';

  @override
  String get editAlertAddTitle => 'しきい値を追加';

  @override
  String get editAlertAddInvalid => '1〜100 の整数を入力してください';

  @override
  String editAlertRemove(int percent) {
    return '$percent% を削除';
  }

  @override
  String get editBillingDay => '毎月のリセット日';

  @override
  String get editDaySuffix => '日';

  @override
  String get editCycleEvery => 'リセット間隔';

  @override
  String get editRecentDays => 'さかのぼる日数';

  @override
  String get editSectionBasic => '基本';

  @override
  String get editSectionQuota => 'データ量と上限';
}
