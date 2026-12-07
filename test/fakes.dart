import 'dart:typed_data';

import 'package:lowbeam/data/config_store.dart';
import 'package:lowbeam/data/native_api.dart';
import 'package:lowbeam/models/watch_config.dart';

class MemoryConfigStore implements ConfigStore {
  MemoryConfigStore({
    List<WatchConfig> configs = const [],
    List<SavedSim> sims = const [],
    this.onboarded = false,
  }) : configs = List.of(configs),
       sims = List.of(sims);

  List<WatchConfig> configs;
  List<SavedSim> sims;
  int unitBase = 1024;
  bool onboarded;
  bool wizard = false;

  @override
  Future<List<WatchConfig>> loadConfigs() async => List.of(configs);

  @override
  Future<void> saveConfigs(List<WatchConfig> value) async =>
      configs = List.of(value);

  @override
  Future<List<SavedSim>> loadSavedSims() async => List.of(sims);

  @override
  Future<void> saveSavedSims(List<SavedSim> value) async =>
      sims = List.of(value);

  @override
  Future<int> loadUnitBase() async => unitBase;

  @override
  Future<void> saveUnitBase(int base) async => unitBase = base;

  @override
  Future<bool> loadOnboarded() async => onboarded;

  @override
  Future<void> saveOnboarded(bool value) async => onboarded = value;

  @override
  Future<bool> loadWizardMode() async => wizard;

  @override
  Future<void> saveWizardMode(bool value) async => wizard = value;
}

class FakeNativeApi implements NativeApi {
  PermissionState permissions = const PermissionState(
    usageAccess: true,
    phoneState: true,
    shizuku: ShizukuStatus.notInstalled,
  );

  /// openUrl 的紀錄與回傳值。
  final List<String> openedUrls = [];
  bool openUrlResult = true;

  /// 每次查詢的紀錄。
  final List<UsageQuery> queries = [];

  UsageResult Function(UsageQuery query) onQuery = (_) =>
      const UsageOk(rx: 3000000000, tx: 500000000);

  List<SimInfo> sims = const [];
  AppUsageResult appUsage = const AppUsageResult(
    apps: [],
    tethering: Traffic(),
    removed: Traffic(),
  );

  @override
  Future<PermissionState> getPermissionStatus() async => permissions;

  @override
  Future<UsageResult> queryUsage(UsageQuery query) async {
    queries.add(query);
    return onQuery(query);
  }

  @override
  Future<List<SimInfo>> listSims() async => sims;

  @override
  Future<AppUsageResult> queryUsageByApp({
    required DateTime start,
    required DateTime end,
    required NetworkKind network,
    required RoamingMode roaming,
    required SimSelection sim,
  }) async => appUsage;

  @override
  Future<Uint8List?> getAppIcon(String packageName, {int sizePx = 96}) async =>
      null;

  /// 通知桌面 widget 的次數。
  int widgetUpdates = 0;

  @override
  Future<void> updateWidgets() async => widgetUpdates++;

  @override
  Future<void> openUsageAccessSettings() async {}

  /// 「前往設定」被按下的次數。
  int appSettingsOpened = 0;

  @override
  Future<void> openAppSettings() async => appSettingsOpened++;

  @override
  Future<PhonePermissionResult> requestPhonePermission() async =>
      const PhonePermissionResult(granted: true, permanentlyDenied: false);

  /// 通知權限的假資料；[requestNotificationPermission] 會把結果存回來。
  bool notificationsOn = true;
  NotificationPermissionResult notificationRequestResult =
      const NotificationPermissionResult(
        granted: true,
        permanentlyDenied: false,
      );
  int notificationRequests = 0;

  @override
  Future<bool> notificationsAllowed() async => notificationsOn;

  @override
  Future<NotificationPermissionResult> requestNotificationPermission() async {
    notificationRequests++;
    if (notificationRequestResult.granted) notificationsOn = true;
    return notificationRequestResult;
  }

  /// 通知原生端同步額度提醒的次數。
  int alertSyncs = 0;

  @override
  Future<void> syncAlerts() async => alertSyncs++;

  @override
  Future<ShizukuPermissionResult> requestShizukuPermission() async =>
      const ShizukuPermissionResult(granted: true, canAskAgain: true);

  @override
  Future<bool> launchShizuku() async => true;

  @override
  Future<bool> openUrl(String url) async {
    openedUrls.add(url);
    return openUrlResult;
  }

  @override
  Future<String?> getAppVersion() async => '1.2.3';

  String? link;

  @override
  Future<String?> takeLink() async {
    final value = link;
    link = null;
    return value;
  }

  String language = '';

  @override
  Future<String> getAppLanguage() async => language;

  @override
  Future<void> setAppLanguage(String tag) async => language = tag;
}
