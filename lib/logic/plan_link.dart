import '../models/watch_config.dart';
import 'time_zone.dart';

/// 方案分享連結。方案內容放在 `#` 後面：瀏覽器開網頁時不會把它送給伺服器。
/// App 也接受 `lowbeam://add#…`（網頁上的「用 Lowbeam 開啟」按鈕用）。
const String kPlanLinkBase = 'https://lowbeam.limaois.me/add';

const int _maxLinkLength = 1000;
const int _maxNameLength = 40;

/// 把連結換成一組「還沒儲存」的設定；看不懂或有任何欄位不合法就回傳 null。
///
/// 連結是任何人都能做的外部輸入：寧可整個拒絕，也不要默默套用成別的條件。
/// SIM 與指定應用永遠不從連結帶入。
WatchConfig? parsePlanLink(String link, DateTime now) {
  if (link.length > _maxLinkLength) return null;
  final uri = Uri.tryParse(link);
  if (uri == null || !_isPlanUri(uri)) return null;
  final Map<String, String> q;
  try {
    q = Uri.splitQueryString(uri.fragment);
  } catch (_) {
    return null;
  }
  if (q['v'] != '1') return null;

  int? number(String key, int min, int max) {
    final n = int.tryParse(q[key] ?? '');
    return n != null && n >= min && n <= max ? n : null;
  }

  final time = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$')
      .firstMatch(q['time'] ?? '00:00');
  if (time == null) return null;
  final hour = int.parse(time[1]!);
  final minute = int.parse(time[2]!);

  int? offsetMinutes;
  if (q.containsKey('tz')) {
    final tz = RegExp(r'^([+-])(\d{2}):(\d{2})$').firstMatch(q['tz']!);
    if (tz == null) return null;
    offsetMinutes =
        (tz[1] == '-' ? -1 : 1) * (int.parse(tz[2]!) * 60 + int.parse(tz[3]!));
    // 編輯畫面的時區選單只有這些值。
    if (!kOffsetChoicesMinutes.contains(offsetMinutes)) return null;
  }

  // 期間三選一，而且只能出現一個。
  if (['every', 'monthly', 'recent'].where(q.containsKey).length != 1) {
    return null;
  }
  final PeriodSpec period;
  if (q.containsKey('every')) {
    final days = number('every', 1, 3650);
    if (days == null) return null;
    // 起算時間預設是「最近一次的這個時刻」；啟用後才起算的方案，使用者自己改。
    final offset = offsetMinutes == null
        ? null
        : Duration(minutes: offsetMinutes);
    final wall = toZoneWall(now, offset);
    DateTime at(int day) => fromZoneWall(
      DateTime(wall.year, wall.month, day, hour, minute),
      offset,
    );
    final today = at(wall.day);
    period = CyclePeriod(
      days: days,
      start: today.isAfter(now) ? at(wall.day - 1) : today,
    );
  } else if (q.containsKey('monthly')) {
    final day = number('monthly', 1, 31);
    if (day == null) return null;
    period = BillingPeriod(day: day, hour: hour, minute: minute);
  } else {
    final days = number('recent', 1, 3650);
    if (days == null) return null;
    period = RecentPeriod(days: days);
  }

  final quota = q['quota'];
  if (quota != null && parseQuota(quota) == null) return null;

  T? choice<T extends Enum>(
    String key,
    List<T> values,
    String Function(T) wire,
    T fallback,
  ) => q.containsKey(key)
      ? values.where((v) => wire(v) == q[key]).firstOrNull
      : fallback;

  final network = choice(
    'network',
    NetworkKind.values,
    (v) => v.wire,
    NetworkKind.mobile,
  );
  final roaming = choice(
    'roaming',
    RoamingMode.values,
    (v) => v.wire,
    RoamingMode.all,
  );
  final source = choice(
    'source',
    SourceMode.values,
    (v) => v.wire,
    SourceMode.all,
  );
  if (network == null ||
      roaming == null ||
      source == null ||
      source == SourceMode.apps) {
    return null;
  }

  final name = (q['name'] ?? '')
      .replaceAll(
        RegExp(r'[\x00-\x1F\x7F\u200B-\u200F\u202A-\u202E\u2066-\u2069]'),
        '',
      )
      .trim();

  return WatchConfig(
    id: WatchConfig.newId(),
    name: String.fromCharCodes(name.runes.take(_maxNameLength)),
    period: period,
    network: network,
    roaming: roaming,
    source: SourceSpec(mode: source),
    utcOffsetMinutes: offsetMinutes,
    quota: quota,
  );
}

bool _isPlanUri(Uri uri) {
  if (uri.scheme == 'lowbeam') return uri.host == 'add';
  final base = Uri.parse(kPlanLinkBase);
  return uri.scheme == 'https' &&
      uri.host == base.host &&
      (uri.path == base.path || uri.path == '${base.path}/');
}

/// 把一組設定做成分享連結。固定區間是個人行程，不能分享（回傳 null）。
/// 不帶 SIM、指定應用，也不帶「每 N 天」的起算日。
String? buildPlanLink(WatchConfig config, DateTime now) {
  String two(int n) => n.toString().padLeft(2, '0');
  final q = <String, String>{
    'v': '1',
    if (config.name.isNotEmpty)
      'name': String.fromCharCodes(config.name.runes.take(_maxNameLength)),
  };
  switch (config.period) {
    case FixedPeriod():
      return null;
    case BillingPeriod(:final day, :final hour, :final minute):
      q['monthly'] = '$day';
      q['time'] = '${two(hour)}:${two(minute)}';
    case CyclePeriod(:final days, :final start):
      final wall = toZoneWall(start, config.zoneOffset);
      q['every'] = '$days';
      q['time'] = '${two(wall.hour)}:${two(wall.minute)}';
    case RecentPeriod(:final days):
      q['recent'] = '$days';
  }
  if (config.quota != null) q['quota'] = config.quota!;
  if (config.network != NetworkKind.mobile) q['network'] = config.network.wire;
  if (config.roaming != RoamingMode.all) q['roaming'] = config.roaming.wire;
  if (config.source.mode != SourceMode.all &&
      config.source.mode != SourceMode.apps) {
    q['source'] = config.source.mode.wire;
  }
  final minutes = config.utcOffsetMinutes;
  if (minutes != null) {
    final abs = minutes.abs();
    q['tz'] = '${minutes < 0 ? '-' : '+'}${two(abs ~/ 60)}:${two(abs % 60)}';
  }
  return '$kPlanLinkBase#${Uri(queryParameters: q).query}';
}

/// 分享時有沒有東西被拿掉（要告訴使用者）。
bool planLinkDropsConditions(WatchConfig config) =>
    config.sim.specific || config.source.mode == SourceMode.apps;
