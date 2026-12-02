import 'dart:math';

import '../logic/imsi.dart';

/// 統計哪一種網路。Wi-Fi 只能看全部合計：系統沒有開放依個別 Wi-Fi 篩選。
enum NetworkKind {
  mobile('mobile'),
  wifi('wifi');

  const NetworkKind(this.wire);
  final String wire;

  static NetworkKind parse(Object? value) => NetworkKind.values.firstWhere(
    (n) => n.wire == value,
    orElse: () => NetworkKind.mobile,
  );
}

/// 漫遊篩選。
enum RoamingMode {
  all('all'),
  only('only'),
  none('none');

  const RoamingMode(this.wire);
  final String wire;

  static RoamingMode parse(Object? value) => RoamingMode.values.firstWhere(
    (m) => m.wire == value,
    orElse: () => RoamingMode.all,
  );
}

/// 流量來源篩選。
enum SourceMode {
  all('all'),
  excludeTethering('excludeTethering'),
  onlyTethering('onlyTethering'),
  apps('apps');

  const SourceMode(this.wire);
  final String wire;

  static SourceMode parse(Object? value) => SourceMode.values.firstWhere(
    (m) => m.wire == value,
    orElse: () => SourceMode.all,
  );
}

enum PeriodType { fixed, billing, cycle, recent }

/// 觀察期間（尚未換算成實際時間；換算見 `resolvePeriod`）。
sealed class PeriodSpec {
  const PeriodSpec();

  PeriodType get type;

  Map<String, Object?> toJson();

  factory PeriodSpec.fromJson(Map<String, Object?> json) {
    switch (json['type']) {
      case 'fixed':
        final start = _readDate(json['start']);
        final end = _readDate(json['end']);
        if (start != null && end != null) {
          return FixedPeriod(start: start, end: end);
        }
      case 'cycle':
        final start = _readDate(json['start']);
        if (start != null) {
          return CyclePeriod(
            days: _readInt(json['days'], 1, min: 1, max: 3650),
            start: start,
          );
        }
      case 'recent':
        return RecentPeriod(
          days: _readInt(json['days'], 30, min: 1, max: 3650),
        );
      case 'billing':
        return BillingPeriod(
          day: _readInt(json['day'], 1, min: 1, max: 31),
          hour: _readInt(json['hour'], 0, min: 0, max: 23),
          minute: _readInt(json['minute'], 0, min: 0, max: 59),
        );
    }
    return const BillingPeriod(day: 1, hour: 0, minute: 0);
  }

  static DateTime? _readDate(Object? value) =>
      value is int ? DateTime.fromMillisecondsSinceEpoch(value) : null;
}

/// 固定區間：開始與結束的日期時間（本地時間）。
final class FixedPeriod extends PeriodSpec {
  const FixedPeriod({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  @override
  PeriodType get type => PeriodType.fixed;

  @override
  Map<String, Object?> toJson() => {
    'type': 'fixed',
    'start': start.millisecondsSinceEpoch,
    'end': end.millisecondsSinceEpoch,
  };

  @override
  bool operator ==(Object other) =>
      other is FixedPeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// 帳單週期：每月第 [day] 日的 [hour]:[minute] 重置。
/// [day] 大於當月天數時用月底。
final class BillingPeriod extends PeriodSpec {
  const BillingPeriod({
    required this.day,
    required this.hour,
    required this.minute,
  });

  final int day;
  final int hour;
  final int minute;

  @override
  PeriodType get type => PeriodType.billing;

  @override
  Map<String, Object?> toJson() => {
    'type': 'billing',
    'day': day,
    'hour': hour,
    'minute': minute,
  };

  @override
  bool operator ==(Object other) =>
      other is BillingPeriod &&
      other.day == day &&
      other.hour == hour &&
      other.minute == minute;

  @override
  int get hashCode => Object.hash(day, hour, minute);
}

/// 每 [days] 天重置一次，從 [start] 起算（旅遊方案常見的「一天 1 GB」是 days = 1）。
final class CyclePeriod extends PeriodSpec {
  const CyclePeriod({required this.days, required this.start});

  final int days;

  /// 第一期的開始時間；之後每期的重置時刻和它相同。
  final DateTime start;

  @override
  PeriodType get type => PeriodType.cycle;

  @override
  Map<String, Object?> toJson() => {
    'type': 'cycle',
    'days': days,
    'start': start.millisecondsSinceEpoch,
  };

  @override
  bool operator ==(Object other) =>
      other is CyclePeriod && other.days == days && other.start == start;

  @override
  int get hashCode => Object.hash(days, start);
}

final RegExp _quotaPattern = RegExp(r'^(\d{1,6}(?:\.\d{1,2})?)(MB|GB)$');

/// 拆開額度字串（例如 `1.5GB`）。格式不對或不大於 0 時回傳 null。
({String amount, String unit})? parseQuota(Object? value) {
  final m = value is String ? _quotaPattern.firstMatch(value) : null;
  if (m == null || double.parse(m[1]!) <= 0) return null;
  return (amount: m[1]!, unit: m[2]!);
}

/// 額度換成 byte；[base] 是使用者選的進位（1024 或 1000）。
int? quotaBytes(String? quota, int base) {
  final q = parseQuota(quota);
  if (q == null) return null;
  final unit = q.unit == 'GB' ? base * base * base : base * base;
  return (double.parse(q.amount) * unit).round();
}

/// 額度提醒門檻（%）的範圍。
const int kAlertPercentMin = 1;
const int kAlertPercentMax = 100;

/// 提醒門檻的預設值。
const int kAlertPercentDefault = 80;

/// 一組設定最多幾個門檻。
const int kAlertMaxThresholds = 5;

/// 整理提醒門檻：只留 [kAlertPercentMin]–[kAlertPercentMax] 的整數，去除重複、由小到大，
/// 最多 [kAlertMaxThresholds] 個（超過的丟掉較大的）。
List<int> normalizeAlertPercents(Iterable<Object?> values) {
  final out = <int>{};
  for (final v in values) {
    if (v is! num || v != v.toInt()) continue;
    final n = v.toInt();
    if (n >= kAlertPercentMin && n <= kAlertPercentMax) out.add(n);
  }
  return (out.toList()..sort()).take(kAlertMaxThresholds).toList();
}

/// 讀取提醒門檻。除了新的 `alertPercents` 清單，也接受早期版本的單一 `alertPercent`。
List<int> _readAlertPercents(Map<String, Object?> json) {
  final list = json['alertPercents'];
  if (list is List) return normalizeAlertPercents(list);
  final single = json['alertPercent'];
  return single == null ? const [] : normalizeAlertPercents([single]);
}

/// 最近 [days] 天：從現在往回推。
final class RecentPeriod extends PeriodSpec {
  const RecentPeriod({required this.days});

  final int days;

  @override
  PeriodType get type => PeriodType.recent;

  @override
  Map<String, Object?> toJson() => {'type': 'recent', 'days': days};

  @override
  bool operator ==(Object other) => other is RecentPeriod && other.days == days;

  @override
  int get hashCode => days.hashCode;
}

/// 流量來源。指定應用時以 package name 儲存（不存 UID，重裝後 UID 可能改變）。
final class SourceSpec {
  const SourceSpec({
    this.mode = SourceMode.all,
    this.packages = const [],
    this.tethering = false,
    this.removed = false,
  });

  final SourceMode mode;

  /// 只有 [mode] 為 [SourceMode.apps] 時有意義。
  final List<String> packages;

  /// 「熱點分享」特殊項目（tethering）。
  final bool tethering;

  /// 「已移除的應用」特殊項目（removed）。
  final bool removed;

  bool get isAppsSelectionEmpty => packages.isEmpty && !tethering && !removed;

  SourceSpec copyWith({
    SourceMode? mode,
    List<String>? packages,
    bool? tethering,
    bool? removed,
  }) => SourceSpec(
    mode: mode ?? this.mode,
    packages: packages ?? this.packages,
    tethering: tethering ?? this.tethering,
    removed: removed ?? this.removed,
  );

  Map<String, Object?> toJson() => {
    'mode': mode.wire,
    'packages': packages,
    'tethering': tethering,
    'removed': removed,
  };

  factory SourceSpec.fromJson(Map<String, Object?> json) => SourceSpec(
    mode: SourceMode.parse(json['mode']),
    packages: [
      for (final p in (json['packages'] as List? ?? const []))
        if (p is String) p,
    ],
    tethering: json['tethering'] == true,
    removed: json['removed'] == true,
  );

  @override
  bool operator ==(Object other) =>
      other is SourceSpec &&
      other.mode == mode &&
      other.tethering == tethering &&
      other.removed == removed &&
      _listEquals(other.packages, packages);

  @override
  int get hashCode =>
      Object.hash(mode, tethering, removed, Object.hashAll(packages));
}

/// SIM 選擇：全部 SIM，或指定一張。
final class SimSelection {
  const SimSelection.all()
    : specific = false,
      key = null,
      label = null,
      imsi = null,
      savedId = null;

  const SimSelection.specific({
    required String this.key,
    required String this.label,
    this.imsi,
    this.savedId,
  }) : specific = true;

  /// 參照 App 內「已儲存的 SIM」。設定只記 id，IMSI 只存一份在 SIM 清單裡。
  factory SimSelection.saved(SavedSim sim) => SimSelection.specific(
    key: 'saved:${sim.id}',
    label: sim.name,
    savedId: sim.id,
  );

  /// 使用者手動輸入 IMSI 的指定 SIM：不需要 Shizuku。
  factory SimSelection.manual(String imsi) => SimSelection.specific(
    key: 'manual:$imsi',
    label: imsiLabel(imsi),
    imsi: imsi,
  );

  final bool specific;

  /// 穩定識別（由 IMSI 雜湊而來）。指定 SIM 時一定有值。
  final String? key;

  /// 儲存當下的顯示名稱；那張卡不在時還能顯示給使用者看。
  final String? label;

  /// 直接帶著的 IMSI（不會存進設定檔，除了舊版留下的資料，載入時會被搬進 SIM 清單）。
  final String? imsi;

  /// 參照的「已儲存的 SIM」id。非 null 時，查詢前要先用 SIM 清單解析出 IMSI。
  final String? savedId;

  bool get isManual => imsi != null;
  bool get isSaved => savedId != null;

  Map<String, Object?> toJson() => {
    'mode': specific ? 'specific' : 'all',
    if (specific) 'key': key,
    if (specific) 'label': label,
    if (savedId != null) 'savedId': savedId,
    if (imsi != null) 'imsi': imsi,
  };

  factory SimSelection.fromJson(Map<String, Object?> json) {
    final key = json['key'];
    if (json['mode'] == 'specific' && key is String && key.isNotEmpty) {
      return SimSelection.specific(
        key: key,
        label: json['label'] is String ? json['label']! as String : 'SIM',
        imsi: json['imsi'] is String && (json['imsi']! as String).isNotEmpty
            ? json['imsi']! as String
            : null,
        savedId:
            json['savedId'] is String && (json['savedId']! as String).isNotEmpty
            ? json['savedId']! as String
            : null,
      );
    }
    return const SimSelection.all();
  }

  @override
  bool operator ==(Object other) =>
      other is SimSelection &&
      other.specific == specific &&
      other.key == key &&
      other.label == label &&
      other.imsi == imsi &&
      other.savedId == savedId;

  @override
  int get hashCode => Object.hash(specific, key, label, imsi, savedId);
}

/// 使用者手動輸入過的 SIM（App 層級，只輸入一次，所有觀察設定都能選）。
final class SavedSim {
  const SavedSim({required this.id, required this.name, required this.imsi});

  final String id;
  final String name;
  final String imsi;

  SavedSim copyWith({String? name, String? imsi}) =>
      SavedSim(id: id, name: name ?? this.name, imsi: imsi ?? this.imsi);

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'imsi': imsi};

  static SavedSim? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final imsi = raw['imsi'];
    if (id is! String || imsi is! String || id.isEmpty || imsi.isEmpty) {
      return null;
    }
    final name = raw['name'];
    return SavedSim(
      id: id,
      name: name is String && name.isNotEmpty ? name : imsiLabel(imsi),
      imsi: imsi,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SavedSim &&
      other.id == id &&
      other.name == name &&
      other.imsi == imsi;

  @override
  int get hashCode => Object.hash(id, name, imsi);
}

/// 一組觀察設定。
final class WatchConfig {
  const WatchConfig({
    required this.id,
    required this.name,
    required this.period,
    this.network = NetworkKind.mobile,
    RoamingMode roaming = RoamingMode.all,
    this.source = const SourceSpec(),
    SimSelection sim = const SimSelection.all(),
    this.utcOffsetMinutes,
    this.quota,
    this.alertPercents = const [],
    bool alertPersistent = false,
  }) : // 漫遊與 SIM 只對行動網路有意義；Wi-Fi 一律不帶這兩個條件。
       roaming = identical(network, NetworkKind.wifi)
           ? RoamingMode.all
           : roaming,
       sim = identical(network, NetworkKind.wifi)
           ? const SimSelection.all()
           : sim,
       // 具名參數不能直接寫成私有欄位的 initializing formal。
       // ignore: prefer_initializing_formals
       _alertPersistent = alertPersistent;

  final String id;
  final String name;
  final PeriodSpec period;
  final NetworkKind network;
  final RoamingMode roaming;
  final SourceSpec source;
  final SimSelection sim;

  /// 這組設定使用的時區（固定 UTC 偏移，分鐘）；null = 裝置時區。
  /// 影響帳單週期的重置時間點，以及固定區間輸入的時間、畫面上顯示的日期。
  final int? utcOffsetMinutes;

  /// 流量額度，例如 `1GB`、`500MB`；null = 沒有設定。
  final String? quota;

  /// 用量達額度的幾 %（[kAlertPercentMin]–[kAlertPercentMax]，由小到大）時發通知；
  /// 空 = 不通知。每跨過一個更高的門檻通知一次。只有設定了 [quota] 才會生效，原生端也會檢查。
  final List<int> alertPercents;

  final bool _alertPersistent;

  /// 提醒的通知是否做成消不掉的常駐通知（用量降到門檻以下，例如換了新的一期，才會自己消失）。
  /// 沒開提醒就沒有「常駐」可言。
  bool get alertPersistent => alertPercents.isNotEmpty && _alertPersistent;

  Duration? get zoneOffset =>
      utcOffsetMinutes == null ? null : Duration(minutes: utcOffsetMinutes!);

  /// 預設：每月 1 日 00:00 重置的帳單週期。
  factory WatchConfig.draft() => WatchConfig(
    id: newId(),
    name: '',
    period: const BillingPeriod(day: 1, hour: 0, minute: 0),
  );

  WatchConfig copyWith({
    String? id,
    String? name,
    PeriodSpec? period,
    NetworkKind? network,
    RoamingMode? roaming,
    SourceSpec? source,
    SimSelection? sim,
    int? utcOffsetMinutes,
    bool useDeviceZone = false,
    String? quota,
    bool clearQuota = false,
    List<int>? alertPercents,
    bool clearAlert = false,
    bool? alertPersistent,
  }) => WatchConfig(
    id: id ?? this.id,
    name: name ?? this.name,
    period: period ?? this.period,
    network: network ?? this.network,
    roaming: roaming ?? this.roaming,
    source: source ?? this.source,
    sim: sim ?? this.sim,
    // 要把時區改回「裝置時區」（null）時傳 useDeviceZone: true。
    utcOffsetMinutes: useDeviceZone
        ? null
        : (utcOffsetMinutes ?? this.utcOffsetMinutes),
    quota: clearQuota ? null : (quota ?? this.quota),
    alertPercents: clearAlert
        ? const []
        : (alertPercents ?? this.alertPercents),
    alertPersistent: clearAlert
        ? false
        : (alertPersistent ?? this.alertPersistent),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'period': period.toJson(),
    'network': network.wire,
    'roaming': roaming.wire,
    'source': source.toJson(),
    'sim': sim.toJson(),
    if (utcOffsetMinutes != null) 'utcOffsetMinutes': utcOffsetMinutes,
    if (quota != null) 'quota': quota,
    if (alertPercents.isNotEmpty) 'alertPercents': alertPercents,
    if (alertPersistent) 'alertPersistent': true,
  };

  factory WatchConfig.fromJson(Map<String, Object?> json) => WatchConfig(
    id: json['id'] is String ? json['id']! as String : newId(),
    name: json['name'] is String ? json['name']! as String : '',
    period: PeriodSpec.fromJson(_asMap(json['period'])),
    network: NetworkKind.parse(json['network']),
    roaming: RoamingMode.parse(json['roaming']),
    source: SourceSpec.fromJson(_asMap(json['source'])),
    sim: SimSelection.fromJson(_asMap(json['sim'])),
    utcOffsetMinutes: json['utcOffsetMinutes'] is num
        ? (json['utcOffsetMinutes']! as num).toInt().clamp(-720, 840)
        : null,
    quota: parseQuota(json['quota']) == null ? null : json['quota']! as String,
    alertPercents: _readAlertPercents(json),
    alertPersistent: json['alertPersistent'] == true,
  );

  @override
  bool operator ==(Object other) =>
      other is WatchConfig &&
      other.id == id &&
      other.name == name &&
      other.period == period &&
      other.network == network &&
      other.roaming == roaming &&
      other.source == source &&
      other.sim == sim &&
      other.utcOffsetMinutes == utcOffsetMinutes &&
      other.quota == quota &&
      _listEquals(other.alertPercents, alertPercents) &&
      other.alertPersistent == alertPersistent;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    period,
    network,
    roaming,
    source,
    sim,
    utcOffsetMinutes,
    quota,
    Object.hashAll(alertPercents),
    alertPersistent,
  );

  static final _random = Random();

  static String newId() {
    final ts = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final rnd = _random.nextInt(1 << 32).toRadixString(36);
    return '$ts-$rnd';
  }
}

Map<String, Object?> _asMap(Object? value) =>
    value is Map ? value.cast<String, Object?>() : const {};

int _readInt(
  Object? value,
  int fallback, {
  required int min,
  required int max,
}) {
  final n = value is num ? value.toInt() : fallback;
  return n.clamp(min, max);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
