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
  String get homeMenuUnit => '通信量の単位';

  @override
  String get unit1024Title => '1 GB = 1024 MB（既定）';

  @override
  String get unit1024Subtitle =>
      '一部の通信事業者（Verizon、mineo など）の計算方法で、事業者アプリの表示に近くなります';

  @override
  String get unit1000Title => '1 GB = 1000 MB';

  @override
  String get unit1000Subtitle => 'Android のシステム設定の通信量と一致します';

  @override
  String get homeMenuPermissions => '権限と Shizuku';

  @override
  String get homeMenuAbout => 'Lowbeam について';

  @override
  String get homeAddConfig => '観察設定を追加';

  @override
  String get homeActionsPrompt => 'この観察設定をどうしますか？';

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
  String get homeEmptyBody => '観察設定は「期間 + 条件」の組み合わせです。例：「毎月1日にリセットされる全通信」。';

  @override
  String get homeFootnote =>
      '各観察設定はモバイルデータか Wi-Fi のどちらかを集計します。システムは時間ブロックごとに記録するため、期間の端の数値は時間の割合による推定値です。';

  @override
  String get permTitleGate => 'はじめに';

  @override
  String get permTitle => '権限と Shizuku';

  @override
  String get permIntro =>
      'Lowbeam は、端末のシステムが記録している通信量を読み取るだけです。インターネットには接続せず、データをどこにも送信しません。下の2項目は必須です。';

  @override
  String get permUsageTitle => '使用状況へのアクセス';

  @override
  String get permUsageDesc =>
      '端末が記録しているアプリごとの通信量を Lowbeam が読み取れるようにします。システム設定の一覧で Lowbeam を探し、オンにしてください。';

  @override
  String get permPhoneTitle => '電話';

  @override
  String get permPhoneDesc =>
      '現在挿入されている SIM を識別するために使います。通話の発信や通話履歴の読み取りは行いません。';

  @override
  String get permBadgeGranted => '許可済み';

  @override
  String get permBadgeRequiredMissing => '必須・未許可';

  @override
  String get permBadgeMissing => '未許可';

  @override
  String get permShizukuTitle => 'Shizuku（任意）';

  @override
  String get permShizukuIntro =>
      '「特定の SIM だけを集計したい」場合にのみ必要です。すべての SIM の合計だけを見るなら無視して構いません。Shizuku を使わずに SIM ごとに集計したい場合は、観察設定で IMSI を手動入力することもできます。';

  @override
  String get permShizukuReadyBadge => '利用可能';

  @override
  String get permShizukuReadyDetail => 'Shizuku は動作中で、Lowbeam が許可されています。';

  @override
  String get permShizukuNoPermBadge => '未許可';

  @override
  String get permShizukuNoPermDetail => 'Shizuku は動作中ですが、Lowbeam はまだ許可されていません。';

  @override
  String get permShizukuNotRunningBadge => '停止中';

  @override
  String get permShizukuNotRunningDetail =>
      'Shizuku はインストールされていますが、起動していません。Shizuku を開き、画面の案内に従って起動してください。';

  @override
  String get permShizukuNotInstalledBadge => '未インストール';

  @override
  String get permShizukuNotInstalledDetail => 'この端末に Shizuku が見つかりません。';

  @override
  String get permShizukuLearnMore => 'Shizuku について';

  @override
  String get permShizukuOpen => 'Shizuku を開く';

  @override
  String get permNoticePhoneDenied =>
      'システムはこれ以上確認ダイアログを表示しません。アプリの設定画面の「権限」から「電話」を手動で許可してください。';

  @override
  String get permNoticeShizukuDenied =>
      '以前に「拒否して今後表示しない」を選択しています。Shizuku を開き、認可の管理でこのアプリを許可してください。';

  @override
  String get permNoticeShizukuOpenFailed => '開けませんでした。Shizuku を手動で開いてください。';

  @override
  String get permStart => '使い始める';

  @override
  String get permFinishRequired => '上の必須2項目を先に完了してください';

  @override
  String get aboutTitle => 'Lowbeam について';

  @override
  String aboutVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get aboutTagline => '個人向けの通信量ウォッチャー。無料・オープンソース。';

  @override
  String get aboutPrivacy =>
      'このアプリはインターネット（INTERNET）権限を要求せず、システムが記録する通信量の統計を読み取るだけで、データを外部へ送信しません。';

  @override
  String get aboutSectionLinks => 'リンク';

  @override
  String get aboutSourceCode => 'ソースコード';

  @override
  String get aboutReportIssue => '不具合の報告・ご要望';

  @override
  String get aboutSponsor => '開発者を支援する';

  @override
  String get aboutSponsorSubtitle => 'GitHub Sponsors 経由・完全に任意です';

  @override
  String get aboutSectionLicense => 'ライセンス';

  @override
  String get aboutLicenseName => 'GNU GPL v3 以降';

  @override
  String get aboutLicenseSummary =>
      'このアプリは自由に使用・研究・改変・再配布できます。改変版を配布する場合は、同じライセンスでソースコードを公開する必要があります。';

  @override
  String get aboutOssLicenses => 'オープンソースライセンス';

  @override
  String get aboutOssLicensesSubtitle => '使用している Flutter、Shizuku などのコンポーネント';

  @override
  String aboutOpenFailed(String url) {
    return 'リンクを開けませんでした。次の URL を開いてください：$url';
  }

  @override
  String get editTitleNew => '観察設定を追加';

  @override
  String get editTitleEdit => '観察設定を編集';

  @override
  String get editNameLabel => '名前';

  @override
  String get editNameHint => '例：今月の請求、旅行ローミング';

  @override
  String get editNameRequired => '名前を入力してください';

  @override
  String get editSectionPeriod => '期間';

  @override
  String get editSectionNetwork => 'ネットワーク';

  @override
  String get networkMobile => 'モバイルデータ';

  @override
  String get networkWifi => 'Wi-Fi（すべて）';

  @override
  String get networkWifiNote =>
      'すべての Wi-Fi の合計を集計します。特定の Wi-Fi だけを集計する機能は、システムがアプリに公開していません。';

  @override
  String get editSectionRoaming => 'ローミング';

  @override
  String get editSectionSource => '通信の発生元';

  @override
  String get editSectionSim => 'SIM';

  @override
  String get editSave => '保存';

  @override
  String get editPeriodInvalid => '期間の設定に誤りがあります。確認してください。';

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
  String get zoneHelp =>
      '請求サイクルのリセット時刻と固定期間の時刻は、このタイムゾーンで計算されます。夏時間には対応していないため、夏時間のある地域では現在のオフセットを選んでください。';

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
  String get editBillingPrefix => '毎月';

  @override
  String get editBillingSuffix => '日にリセット';

  @override
  String get editBillingTime => 'リセット時刻';

  @override
  String get editBillingNote =>
      'その月の日数を超える場合は月末になります（例：31日に設定すると、2月は28日または29日にリセットされます）。';

  @override
  String get editRecentPrefix => '直近';

  @override
  String get editRecentSuffix => '日間（現在から遡る）';

  @override
  String editWillQuery(String range) {
    return '現在の照会範囲：$range';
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
  String get simOnlyThisCard => 'この SIM の通信量のみ集計します';

  @override
  String get simLoading => '読み込み中…';

  @override
  String get simNotDetected => 'この SIM は現在検出されていません';

  @override
  String simSavedSubtitle(String label) {
    return '$label · Shizuku 不要';
  }

  @override
  String get simEditTooltip => 'この SIM を編集または削除';

  @override
  String simDeletedTitle(String name) {
    return '$name（削除済み）';
  }

  @override
  String get simDeletedSubtitle => 'この SIM は一覧から削除されました。別の SIM を選択してください。';

  @override
  String get simAddTitle => 'SIM を追加（IMSI を手動入力）';

  @override
  String get simAddSubtitle => '一度入力すれば、すべての観察設定で選べます';

  @override
  String get simLoadFailed => 'SIM の一覧を読み込めませんでした。';

  @override
  String get simNoPhonePermission => '「電話」権限がまだ許可されていないため、挿入中の SIM を表示できません。';

  @override
  String simShizukuNote(String hint) {
    return '特定の SIM を指定するには Shizuku が必要です。Android は一般のアプリに SIM の識別情報を読み取らせないため、Shizuku 経由で取得します。$hint代わりに「SIM を追加（IMSI を手動入力）」を使うこともできます（入力は一度だけです）。';
  }

  @override
  String get simShizukuHintNotInstalled => '現在この端末にはインストールされていません。';

  @override
  String get simShizukuHintNotRunning => 'インストールされていますが、現在起動していません。';

  @override
  String get simShizukuHintNoPermission => 'このアプリはまだ許可されていません。';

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
  String get pickerTetheringSubtitle => '他の端末に共有した通信（テザリング）';

  @override
  String get pickerRemovedSubtitle => 'アンインストール済みのアプリが残した通信';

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
    return '$range の使用量です（通信元の絞り込みは適用されません）。使用量の多い順に並べています。';
  }

  @override
  String get simDialogTitleNew => 'SIM を追加';

  @override
  String get simDialogTitleEdit => 'SIM を編集';

  @override
  String get simDialogIntro =>
      'SIM の IMSI（加入者識別番号）を入力してください。システムの通信量統計は IMSI でどの SIM かを区別しています。一度入力して保存すれば、以降はすべての観察設定から選べ、Shizuku も不要です。この端末の中にだけ保存されます。';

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
      'すべての端末で共通の場所はありません。よくある方法を挙げますが、機種によっては使えないことがあります。\n1. ダイヤル画面で *#*#4636#*#* を入力します（入力しただけで開く機種と、発信ボタンを押す必要がある機種があります）。「端末情報」で IMSI または「加入者 ID」を探します。\n2. 設定 → デバイス情報 →「SIM のステータス」（または「SIM 情報」）。メーカーによっては IMSI が表示されます。\n3. 通信事業者のアプリまたはサポート窓口。\n\nどれでも見つからない場合は、Shizuku を使ってアプリに読み取らせる方法しかありません。\n\nIMSI は 3桁の国コード（台湾 466、日本 440 / 441）+ 2〜3桁の事業者コードで始まり、全部で15桁です。';

  @override
  String get simDialogVerify => '確認（直近90日を照会）';

  @override
  String simVerifyOk(String total) {
    return '直近90日で合計 $total を確認できました。正しく入力されているようです。';
  }

  @override
  String get simVerifyZero =>
      '0 B でした。IMSI の入力ミスか、この SIM が直近90日間モバイルデータ通信を使っていない可能性があります。';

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
  String get simDialogDeleteUnused => '保存済みの SIM から削除します。この操作は元に戻せません。';

  @override
  String simDialogDeleteUsed(int count) {
    return '$count 件の観察設定がこの SIM を使用しています。削除すると「この SIM は削除されました」と表示されるため、選び直す必要があります。';
  }

  @override
  String get statsInfoTitle => 'この数値について';

  @override
  String get statsInfoGranularity =>
      'システムは通信量を時間ブロック（約2時間）ごとに記録します。期間の開始や終了がブロックの途中にある場合、そのブロックは時間の割合に応じた分だけ集計されます。そのため端の数値は推定値で、実際より多いことも少ないこともあります。';

  @override
  String statsInfoRetention(int days) {
    return 'システムが保持する統計は約 $days 日分のみで、それより古い通信は照会できません。開始日時がそれより前の観察設定には「データが不完全な可能性があります」と表示されます。';
  }

  @override
  String get statsInfoRoaming =>
      'ローミングかどうかは、通信が発生した時点のシステムの判定に従います。テザリングと削除済みのアプリは、それぞれ別に集計されます。';

  @override
  String get statsInfoUnits =>
      'GB の換算方法は通信事業者によって異なります。1 GB = 1024 MB の事業者もあれば、Android のシステム設定は 1 GB = 1000 MB です。メニューの「通信量の単位」で切り替えられます（既定は 1024）。';

  @override
  String get statsInfoBilling =>
      'パケットヘッダーを含むか、端数の扱い、締め日の区切り方は端末の記録と異なるため、単位を正しく選んでも請求額の数値とは完全には一致しません。';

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
      '現在挿入されている SIM はこの IMSI と通信事業者が異なります。SIM が入れ替わった可能性があります。';

  @override
  String cardIncomplete(int days) {
    return 'データが不完全な可能性があります（システムの保持期間は約 $days 日）';
  }

  @override
  String get failUsageAccessTitle => '使用状況へのアクセスが未許可です';

  @override
  String get failUsageAccessBody =>
      '通信量を読み取るには、先にシステム設定でこのアプリに使用状況へのアクセスを許可してください。';

  @override
  String get failPhoneTitle => '電話の権限が未許可です';

  @override
  String get failPhoneBody => '挿入中の SIM を識別するために「電話」権限が必要です。';

  @override
  String get failShizukuTitle => 'Shizuku が必要です';

  @override
  String failShizukuBody(String detail) {
    return '特定の SIM の通信量だけを集計するには Shizuku が必要です。$detail';
  }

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
  String get failSimDeletedBody =>
      'この観察設定で使っている SIM は「保存済みの SIM」から削除されました。観察設定を編集して、別の SIM を選び直してください。';

  @override
  String get failSimMissingTitle => 'この SIM が見つかりません';

  @override
  String failSimMissingBody(String label) {
    return '「$label」は現在挿入されていません。取り外された、または交換された可能性があります。観察設定を編集して別の SIM を選択できます。';
  }

  @override
  String get failSimIdTitle => 'この SIM の情報を読み取れません';

  @override
  String failSimIdBody(String reason) {
    return 'Shizuku が正常に動作していることを確認してから、再読み込みしてください。$reason';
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
}
