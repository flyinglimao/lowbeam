import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/config_store.dart';
import '../data/native_api.dart';
import '../l10n/l10n.dart';
import '../logic/imsi.dart';
import '../logic/period_calculator.dart';
import '../models/watch_config.dart';

/// [UsageFailure.detail] 的特殊值：設定參照的已儲存 SIM 已被刪除。
const String kSavedSimDeleted = 'saved_sim_deleted';

/// 一張卡片目前的狀態。
@immutable
class CardState {
  const CardState({
    required this.config,
    this.period,
    this.result,
    this.loading = false,
  });

  final WatchConfig config;

  /// 最近一次查詢所用的區間（換算後）。
  final ResolvedPeriod? period;

  /// 最近一次查詢結果；null 代表還沒查過。
  final UsageResult? result;

  final bool loading;

  CardState copyWith({
    WatchConfig? config,
    ResolvedPeriod? period,
    UsageResult? result,
    bool? loading,
  }) => CardState(
    config: config ?? this.config,
    period: period ?? this.period,
    result: result ?? this.result,
    loading: loading ?? this.loading,
  );
}

class AppController extends ChangeNotifier {
  AppController({
    required this.api,
    required this.store,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final NativeApi api;
  final ConfigStore store;
  final DateTime Function() _clock;

  DateTime now() => _clock();

  bool _initialized = false;
  bool get initialized => _initialized;

  int _unitBase = 1024;

  /// 流量顯示的進位方式（1024 或 1000），預設 1024。
  int get unitBase => _unitBase;

  bool _wizardMode = false;

  /// 新增設定時用精靈（逐步）還是手動（整頁表單）；記住使用者上次的選擇。
  bool get wizardMode => _wizardMode;

  Future<void> setWizardMode(bool value) async {
    _wizardMode = value;
    await store.saveWizardMode(value);
  }

  Future<void> setUnitBase(int base) async {
    _unitBase = base == 1000 ? 1000 : 1024;
    await store.saveUnitBase(_unitBase);
    notifyListeners();
  }

  String _language = '';

  /// 使用者選的語言代碼（zh、en、ja）；空字串代表跟隨系統。
  String get language => _language;

  /// 重新讀取語言。Android 13 起使用者也可能從系統設定改掉。
  Future<void> loadLanguage() async {
    try {
      final code = (await api.getAppLanguage()).split('-').first;
      if (code == _language) return;
      _language = code;
      notifyListeners();
    } catch (_) {
      // 讀不到就維持目前的語言。
    }
  }

  Future<void> setLanguage(String tag) async {
    await api.setAppLanguage(tag);
    _language = tag.split('-').first;
    notifyListeners();
    updateWidgets();
  }

  String? _pendingLink;

  /// 收到但還沒處理的方案連結（權限引導完成前會先放著）。
  String? get pendingLink => _pendingLink;

  Future<void> loadLink() async {
    try {
      final link = await api.takeLink();
      if (link == null) return;
      _pendingLink = link;
      notifyListeners();
    } catch (_) {
      // 讀不到就當作沒有連結。
    }
  }

  String? consumeLink() {
    final link = _pendingLink;
    _pendingLink = null;
    return link;
  }

  bool _onboarded = false;
  bool get onboarded => _onboarded;

  PermissionState? _permissions;
  PermissionState? get permissions => _permissions;

  List<WatchConfig> _configs = const [];
  List<WatchConfig> get configs => _configs;

  List<SavedSim> _savedSims = const [];

  /// 使用者輸入過的 SIM（IMSI 只存這一份，設定只參照它）。
  List<SavedSim> get savedSims => _savedSims;

  final Map<String, CardState> _cards = {};
  CardState cardFor(WatchConfig config) =>
      _cards[config.id] ?? CardState(config: config);

  DateTime? _lastUpdated;
  DateTime? get lastUpdated => _lastUpdated;

  bool _refreshing = false;
  bool get refreshing => _refreshing;
  bool _refreshQueued = false;

  /// 必要權限還沒齊，或第一次打開時要顯示權限引導。
  bool get needsPermissionGate {
    final p = _permissions;
    if (p == null) return false; // 還在檢查，先不要閃現引導頁
    return !_onboarded || !p.requiredGranted;
  }

  Future<void> init() async {
    _configs = await store.loadConfigs();
    _savedSims = await store.loadSavedSims();
    await _migrateInlineImsi();
    _unitBase = await store.loadUnitBase();
    _wizardMode = await store.loadWizardMode();
    _onboarded = await store.loadOnboarded();
    await loadLanguage();
    await loadLink();
    try {
      _permissions = await api.getPermissionStatus();
    } catch (_) {
      _permissions = const PermissionState(
        usageAccess: false,
        phoneState: false,
        shizuku: ShizukuStatus.notInstalled,
      );
    }
    _initialized = true;
    notifyListeners();
    if (_permissions!.requiredGranted) {
      await refresh();
    }
  }

  /// 舊版把手動輸入的 IMSI 直接存在設定裡；搬進 SIM 清單，設定改成只參照它。
  Future<void> _migrateInlineImsi() async {
    var changed = false;
    final next = <WatchConfig>[];
    for (final config in _configs) {
      final sim = config.sim;
      if (sim.specific && sim.imsi != null && sim.savedId == null) {
        final saved =
            _savedSims.where((s) => s.imsi == sim.imsi).firstOrNull ??
            SavedSim(
              id: WatchConfig.newId(),
              name: sim.label ?? imsiLabel(sim.imsi!),
              imsi: sim.imsi!,
            );
        if (!_savedSims.contains(saved)) _savedSims = [..._savedSims, saved];
        next.add(config.copyWith(sim: SimSelection.saved(saved)));
        changed = true;
      } else {
        next.add(config);
      }
    }
    if (changed) {
      _configs = next;
      await store.saveConfigs(_configs);
      await store.saveSavedSims(_savedSims);
    }
  }

  // --- 已儲存的 SIM ---------------------------------------------------------

  SavedSim? savedSimById(String id) =>
      _savedSims.where((s) => s.id == id).firstOrNull;

  /// 新增一張 SIM。相同 IMSI 已經存過就直接回傳那一筆，不會重複。
  Future<SavedSim> addSavedSim({
    required String name,
    required String imsi,
  }) async {
    final existing = _savedSims.where((s) => s.imsi == imsi).firstOrNull;
    if (existing != null) return existing;
    final sim = SavedSim(
      id: WatchConfig.newId(),
      name: name.trim().isEmpty ? imsiLabel(imsi) : name.trim(),
      imsi: imsi,
    );
    _savedSims = [..._savedSims, sim];
    await store.saveSavedSims(_savedSims);
    notifyListeners();
    return sim;
  }

  Future<void> updateSavedSim(SavedSim sim) async {
    _savedSims = [for (final s in _savedSims) s.id == sim.id ? sim : s];
    await store.saveSavedSims(_savedSims);
    notifyListeners();
    unawaited(refresh());
  }

  /// 使用這張 SIM 的設定數量（刪除前提醒用）。
  int configsUsingSim(String id) =>
      _configs.where((c) => c.sim.savedId == id).length;

  Future<void> removeSavedSim(String id) async {
    _savedSims = _savedSims.where((s) => s.id != id).toList();
    await store.saveSavedSims(_savedSims);
    notifyListeners();
    unawaited(refresh());
  }

  /// 查詢前把「參照已儲存 SIM」換成帶著 IMSI 的形式。對應的 SIM 已被刪除時回傳 null。
  SimSelection? resolveSim(SimSelection sim) {
    final id = sim.savedId;
    if (id == null) return sim;
    final saved = savedSimById(id);
    if (saved == null) return null;
    return SimSelection.specific(
      key: 'saved:$id',
      label: saved.name,
      imsi: saved.imsi,
      savedId: id,
    );
  }

  /// 卡片與清單上顯示的 SIM 名稱（跟著 SIM 清單裡的名稱走）。
  String simLabel(SimSelection sim, AppLocalizations l10n) {
    if (!sim.specific) return l10n.simAll;
    final id = sim.savedId;
    if (id != null) return savedSimById(id)?.name ?? sim.label ?? 'SIM';
    return sim.label ?? 'SIM';
  }

  Future<void> refreshPermissions() async {
    try {
      final next = await api.getPermissionStatus();
      if (next != _permissions) {
        _permissions = next;
        notifyListeners();
      }
    } catch (_) {
      // 查不到就維持原狀。
    }
  }

  Future<void> completeOnboarding() async {
    _onboarded = true;
    await store.saveOnboarded(true);
    notifyListeners();
    await refresh();
  }

  /// 重新讀取權限與每一組設定的用量。重複呼叫時，進行中的這輪結束後會再補跑一次。
  /// [notifyWidgets] 為 false 時不通知桌面 widget（畫面上的定時更新用，免得每次都重算 widget）。
  Future<void> refresh({bool notifyWidgets = true}) async {
    if (_refreshing) {
      _refreshQueued = true;
      return;
    }
    _refreshing = true;
    notifyListeners();
    try {
      do {
        _refreshQueued = false;
        await refreshPermissions();
        await _queryAll();
      } while (_refreshQueued);
    } finally {
      _refreshing = false;
      _lastUpdated = _clock();
      notifyListeners();
      if (notifyWidgets) {
        updateWidgets();
        syncAlerts();
      }
    }
  }

  /// 桌面 widget 自己會讀同一份設定；App 這邊有變動就通知它更新。
  void updateWidgets() {
    unawaited(api.updateWidgets().catchError((_) {}));
  }

  /// 額度提醒由原生端在背景檢查；設定有變動、用量重新整理後通知它同步。
  void syncAlerts() {
    unawaited(api.syncAlerts().catchError((_) {}));
  }

  Future<void> _queryAll() async {
    final snapshot = List<WatchConfig>.of(_configs);
    for (final config in snapshot) {
      _cards[config.id] = cardFor(config)
          .copyWith(config: config, loading: true);
    }
    notifyListeners();
    await Future.wait(snapshot.map(_queryOne));
  }

  Future<void> _queryOne(WatchConfig config) async {
    final now = _clock();
    final period = resolvePeriod(
      config.period,
      now,
      zoneOffset: config.zoneOffset,
    );
    UsageResult result;
    final sim = resolveSim(config.sim);
    if (sim == null) {
      // 參照的 SIM 已經被刪掉：不可以退回「全部 SIM」。
      result = const UsageFailure(
        code: UsageErrorCode.simMissing,
        detail: kSavedSimDeleted,
      );
    } else if (period.isEmptyAt(now)) {
      result = const UsageOk(rx: 0, tx: 0);
    } else {
      try {
        result = await api.queryUsage(
          UsageQuery(
            start: period.start,
            end: period.effectiveEnd(now),
            network: config.network,
            roaming: config.roaming,
            source: config.source,
            sim: sim,
          ),
        );
      } catch (e) {
        result = UsageFailure(code: UsageErrorCode.queryFailed, detail: '$e');
      }
    }
    // 查詢期間設定被改掉或刪除的話，不要把舊結果寫回去。
    final current = _configs.where((c) => c.id == config.id).firstOrNull;
    if (current == null || current != config) return;
    _cards[config.id] = CardState(
      config: config,
      period: period,
      result: result,
      loading: false,
    );
    notifyListeners();
  }

  // --- 設定的增刪改 -------------------------------------------------------

  Future<void> upsert(WatchConfig config) async {
    final index = _configs.indexWhere((c) => c.id == config.id);
    final next = List<WatchConfig>.of(_configs);
    if (index >= 0) {
      next[index] = config;
    } else {
      next.add(config);
    }
    _configs = next;
    _cards.remove(config.id);
    await store.saveConfigs(_configs);
    notifyListeners();
    unawaited(refresh());
  }

  Future<void> remove(String id) async {
    _configs = _configs.where((c) => c.id != id).toList();
    _cards.remove(id);
    await store.saveConfigs(_configs);
    notifyListeners();
    updateWidgets();
    syncAlerts();
  }

  /// 複製一組設定，插在原本那組的後面。[copyName] 由畫面依語言產生複本的名稱。
  Future<WatchConfig?> duplicate(
    String id, {
    required String Function(String name) copyName,
  }) async {
    final index = _configs.indexWhere((c) => c.id == id);
    if (index < 0) return null;
    final source = _configs[index];
    final copy = source.copyWith(
      id: WatchConfig.newId(),
      name: copyName(source.name),
    );
    final next = List<WatchConfig>.of(_configs)..insert(index + 1, copy);
    _configs = next;
    await store.saveConfigs(_configs);
    notifyListeners();
    unawaited(refresh());
    return copy;
  }
}
