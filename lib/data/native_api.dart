import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/watch_config.dart';

enum ShizukuStatus {
  notInstalled('notInstalled'),
  notRunning('notRunning'),
  noPermission('noPermission'),
  ready('ready');

  const ShizukuStatus(this.wire);
  final String wire;

  static ShizukuStatus parse(Object? value) => ShizukuStatus.values.firstWhere(
    (s) => s.wire == value,
    orElse: () => ShizukuStatus.notInstalled,
  );
}

@immutable
class PermissionState {
  const PermissionState({
    required this.usageAccess,
    required this.phoneState,
    required this.shizuku,
  });

  final bool usageAccess;
  final bool phoneState;
  final ShizukuStatus shizuku;

  /// 兩個必要權限都有了。
  /// 電話權限只有要從插著的 SIM 挑一張時才需要，不算必要。
  bool get requiredGranted => usageAccess;

  bool get shizukuReady => shizuku == ShizukuStatus.ready;

  @override
  bool operator ==(Object other) =>
      other is PermissionState &&
      other.usageAccess == usageAccess &&
      other.phoneState == phoneState &&
      other.shizuku == shizuku;

  @override
  int get hashCode => Object.hash(usageAccess, phoneState, shizuku);
}

@immutable
class PhonePermissionResult {
  const PhonePermissionResult({
    required this.granted,
    required this.permanentlyDenied,
  });
  final bool granted;
  final bool permanentlyDenied;
}

@immutable
class NotificationPermissionResult {
  const NotificationPermissionResult({
    required this.granted,
    required this.permanentlyDenied,
  });
  final bool granted;

  /// 不能再跳出系統對話框：只能請使用者到系統設定開。
  final bool permanentlyDenied;
}

@immutable
class ShizukuPermissionResult {
  const ShizukuPermissionResult({
    required this.granted,
    required this.canAskAgain,
  });
  final bool granted;
  final bool canAskAgain;
}

@immutable
class SimInfo {
  const SimInfo({
    required this.subscriptionId,
    required this.slotIndex,
    required this.displayName,
    required this.carrierName,
    required this.key,
    this.keyError,
  });

  final int subscriptionId;
  final int slotIndex;
  final String displayName;
  final String carrierName;

  /// 穩定識別（由 IMSI 雜湊而來）。讀不到時為 null，這張卡就不能被指定。
  final String? key;

  /// [key] 讀不到的原因（給使用者看）。
  final String? keyError;

  String get slotLabel => 'SIM ${slotIndex + 1}';

  /// 選單與卡片標籤用的名稱，例如「SIM 1 · Chunghwa」。
  String get label {
    final name = displayName.trim().isEmpty
        ? carrierName.trim()
        : displayName.trim();
    return name.isEmpty ? slotLabel : '$slotLabel · $name';
  }

  factory SimInfo.fromMap(Map<Object?, Object?> map) => SimInfo(
    subscriptionId: (map['subscriptionId'] as num?)?.toInt() ?? -1,
    slotIndex: (map['slotIndex'] as num?)?.toInt() ?? 0,
    displayName: map['displayName'] as String? ?? '',
    carrierName: map['carrierName'] as String? ?? '',
    key: (map['key'] as String?)?.isEmpty ?? true
        ? null
        : map['key'] as String?,
    keyError: map['keyError'] as String?,
  );
}

/// 一次流量查詢需要的所有條件（時間已換算成毫秒）。
@immutable
class UsageQuery {
  const UsageQuery({
    required this.start,
    required this.end,
    this.network = NetworkKind.mobile,
    required this.roaming,
    required this.source,
    required this.sim,
  });

  final DateTime start;
  final DateTime end;
  final NetworkKind network;
  final RoamingMode roaming;
  final SourceSpec source;
  final SimSelection sim;

  Map<String, Object?> toArgs() => {
    'start': start.millisecondsSinceEpoch,
    'end': end.millisecondsSinceEpoch,
    'network': network.wire,
    'roaming': roaming.wire,
    'source': source.toJson(),
    'sim': sim.toJson(),
  };
}

enum UsageErrorCode {
  usageAccess('usage_access'),
  phonePermission('phone_permission'),
  shizukuRequired('shizuku_required'),
  simMissing('sim_missing'),
  simIdUnavailable('sim_id_unavailable'),
  queryFailed('query_failed');

  const UsageErrorCode(this.wire);
  final String wire;

  static UsageErrorCode parse(Object? value) =>
      UsageErrorCode.values.firstWhere(
        (c) => c.wire == value,
        orElse: () => UsageErrorCode.queryFailed,
      );
}

/// 流量查詢結果：成功（[UsageOk]）或失敗並附原因（[UsageFailure]）。
sealed class UsageResult {
  const UsageResult();

  factory UsageResult.fromMap(Map<Object?, Object?> map) {
    if (map['status'] == 'ok') {
      return UsageOk(
        rx: (map['rx'] as num?)?.toInt() ?? 0,
        tx: (map['tx'] as num?)?.toInt() ?? 0,
        warning: map['warning'] as String?,
      );
    }
    return UsageFailure(
      code: UsageErrorCode.parse(map['code']),
      shizuku: map['shizuku'] == null
          ? null
          : ShizukuStatus.parse(map['shizuku']),
      detail: map['detail'] as String?,
    );
  }
}

final class UsageOk extends UsageResult {
  const UsageOk({required this.rx, required this.tx, this.warning});

  /// 下載（bytes）。
  final int rx;

  /// 上傳（bytes）。
  final int tx;

  /// 數字有了，但有需要提醒的事（例如手動輸入的 IMSI 和目前插著的卡電信商不同）。
  final String? warning;

  bool get carrierMismatch => warning == 'carrier_mismatch';

  int get total => rx + tx;
}

final class UsageFailure extends UsageResult {
  const UsageFailure({required this.code, this.shizuku, this.detail});

  final UsageErrorCode code;
  final ShizukuStatus? shizuku;
  final String? detail;
}

@immutable
class Traffic {
  const Traffic({this.rx = 0, this.tx = 0});
  final int rx;
  final int tx;
  int get total => rx + tx;

  factory Traffic.fromMap(Object? map) => map is Map
      ? Traffic(
          rx: (map['rx'] as num?)?.toInt() ?? 0,
          tx: (map['tx'] as num?)?.toInt() ?? 0,
        )
      : const Traffic();
}

@immutable
class PackageRef {
  const PackageRef({required this.packageName, required this.label});
  final String packageName;
  final String label;
}

/// 共用同一個 UID 的 package 合併成一列。
@immutable
class AppUsageEntry {
  const AppUsageEntry({
    required this.uid,
    required this.packages,
    required this.traffic,
  });

  final int uid;
  final List<PackageRef> packages;
  final Traffic traffic;

  String get label => packages.map((p) => p.label).toSet().join(' / ');
  String get packageNames => packages.map((p) => p.packageName).join(', ');
}

/// 選擇應用畫面的資料：所有已安裝應用 + 這段期間的用量。
@immutable
class AppUsageResult {
  const AppUsageResult({
    required this.apps,
    required this.tethering,
    required this.removed,
    this.failure,
  });

  final List<AppUsageEntry> apps;
  final Traffic tethering;
  final Traffic removed;

  /// 不為 null 時代表用量查不到（應用清單仍然有）。
  final UsageFailure? failure;

  factory AppUsageResult.fromMap(Map<Object?, Object?> map) {
    final apps = <AppUsageEntry>[];
    for (final raw in (map['apps'] as List? ?? const [])) {
      if (raw is! Map) continue;
      apps.add(
        AppUsageEntry(
          uid: (raw['uid'] as num?)?.toInt() ?? 0,
          packages: [
            for (final p in (raw['packages'] as List? ?? const []))
              if (p is Map)
                PackageRef(
                  packageName: p['packageName'] as String? ?? '',
                  label: p['label'] as String? ?? '',
                ),
          ],
          traffic: Traffic(
            rx: (raw['rx'] as num?)?.toInt() ?? 0,
            tx: (raw['tx'] as num?)?.toInt() ?? 0,
          ),
        ),
      );
    }
    final failure = map['status'] == 'ok'
        ? null
        : UsageResult.fromMap(map) as UsageFailure;
    return AppUsageResult(
      apps: apps,
      tethering: Traffic.fromMap(map['tethering']),
      removed: Traffic.fromMap(map['removed']),
      failure: failure,
    );
  }
}

/// 與原生（Kotlin）溝通的介面；測試時可替換成假的實作。
abstract class NativeApi {
  Future<PermissionState> getPermissionStatus();
  Future<void> openUsageAccessSettings();
  Future<void> openAppSettings();
  Future<PhonePermissionResult> requestPhonePermission();
  Future<ShizukuPermissionResult> requestShizukuPermission();

  /// 通知目前是否允許（Android 13 起的執行期權限，以及系統設定裡的總開關）。
  Future<bool> notificationsAllowed();

  /// 請使用者允許通知。Android 12 以前沒有這個對話框，被關掉時直接回傳 permanentlyDenied。
  Future<NotificationPermissionResult> requestNotificationPermission();

  /// 設定有變動或用量重新整理後呼叫：原生端依設定排程定期檢查、立刻檢查一次，
  /// 並收掉已不需要的額度通知。
  Future<void> syncAlerts();
  Future<bool> launchShizuku();
  Future<bool> openUrl(String url);

  /// 這個 App 的版本名稱（versionName）；查不到時回傳 null。
  Future<String?> getAppVersion();

  /// 取走開啟 App 的方案連結（取過就清掉）；沒有的話是 null。
  Future<String?> takeLink();

  /// 使用者選的語言（BCP 47 tag）；空字串代表跟隨系統。
  Future<String> getAppLanguage();
  Future<void> setAppLanguage(String tag);
  Future<List<SimInfo>> listSims();
  Future<UsageResult> queryUsage(UsageQuery query);
  Future<AppUsageResult> queryUsageByApp({
    required DateTime start,
    required DateTime end,
    required NetworkKind network,
    required RoamingMode roaming,
    required SimSelection sim,
  });
  Future<Uint8List?> getAppIcon(String packageName, {int sizePx = 96});

  /// 通知桌面 widget 重新讀取（App 重新整理後、設定變更後呼叫）。
  Future<void> updateWidgets();
}

class MethodChannelNativeApi implements NativeApi {
  MethodChannelNativeApi([MethodChannel? channel])
    : _channel =
          channel ?? const MethodChannel('com.flyinglimao.lowbeam/native');

  final MethodChannel _channel;

  Future<Map<Object?, Object?>> _map(String method, [Object? args]) async {
    final result = await _channel.invokeMethod<Map<Object?, Object?>>(
      method,
      args,
    );
    return result ?? const {};
  }

  @override
  Future<PermissionState> getPermissionStatus() async {
    final m = await _map('getPermissionStatus');
    return PermissionState(
      usageAccess: m['usageAccess'] == true,
      phoneState: m['phoneState'] == true,
      shizuku: ShizukuStatus.parse(m['shizuku']),
    );
  }

  @override
  Future<void> openUsageAccessSettings() =>
      _channel.invokeMethod<void>('openUsageAccessSettings');

  @override
  Future<void> openAppSettings() =>
      _channel.invokeMethod<void>('openAppSettings');

  @override
  Future<PhonePermissionResult> requestPhonePermission() async {
    final m = await _map('requestPhonePermission');
    return PhonePermissionResult(
      granted: m['granted'] == true,
      permanentlyDenied: m['permanentlyDenied'] == true,
    );
  }

  @override
  Future<ShizukuPermissionResult> requestShizukuPermission() async {
    final m = await _map('requestShizukuPermission');
    return ShizukuPermissionResult(
      granted: m['granted'] == true,
      canAskAgain: m['canAskAgain'] != false,
    );
  }

  @override
  Future<bool> notificationsAllowed() async =>
      await _channel.invokeMethod<bool>('notificationsAllowed') ?? false;

  @override
  Future<NotificationPermissionResult> requestNotificationPermission() async {
    final m = await _map('requestNotificationPermission');
    return NotificationPermissionResult(
      granted: m['granted'] == true,
      permanentlyDenied: m['permanentlyDenied'] == true,
    );
  }

  @override
  Future<void> syncAlerts() => _channel.invokeMethod<void>('syncAlerts');

  @override
  Future<bool> launchShizuku() async =>
      await _channel.invokeMethod<bool>('launchShizuku') ?? false;

  @override
  Future<bool> openUrl(String url) async =>
      await _channel.invokeMethod<bool>('openUrl', {'url': url}) ?? false;

  @override
  Future<String?> getAppVersion() =>
      _channel.invokeMethod<String>('getAppVersion');

  @override
  Future<String?> takeLink() => _channel.invokeMethod<String>('takeLink');

  @override
  Future<String> getAppLanguage() async =>
      await _channel.invokeMethod<String>('getAppLanguage') ?? '';

  @override
  Future<void> setAppLanguage(String tag) =>
      _channel.invokeMethod<void>('setAppLanguage', {'tag': tag});

  @override
  Future<List<SimInfo>> listSims() async {
    final list = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'listSims',
    );
    return [
      for (final m in list ?? const <Map<Object?, Object?>>[])
        SimInfo.fromMap(m),
    ];
  }

  @override
  Future<UsageResult> queryUsage(UsageQuery query) async =>
      UsageResult.fromMap(await _map('queryUsage', query.toArgs()));

  @override
  Future<AppUsageResult> queryUsageByApp({
    required DateTime start,
    required DateTime end,
    required NetworkKind network,
    required RoamingMode roaming,
    required SimSelection sim,
  }) async {
    final m = await _map('queryUsageByApp', {
      'start': start.millisecondsSinceEpoch,
      'end': end.millisecondsSinceEpoch,
      'network': network.wire,
      'roaming': roaming.wire,
      'sim': sim.toJson(),
    });
    return AppUsageResult.fromMap(m);
  }

  @override
  Future<void> updateWidgets() => _channel.invokeMethod<void>('updateWidgets');

  @override
  Future<Uint8List?> getAppIcon(String packageName, {int sizePx = 96}) =>
      _channel.invokeMethod<Uint8List>('getAppIcon', {
        'packageName': packageName,
        'sizePx': sizePx,
      });
}
