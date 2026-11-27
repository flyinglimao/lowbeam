import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/config_store.dart';
import '../data/native_api.dart';
import '../logic/period_calculator.dart';
import '../models/watch_config.dart';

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

  bool _onboarded = false;
  bool get onboarded => _onboarded;

  PermissionState? _permissions;
  PermissionState? get permissions => _permissions;

  List<WatchConfig> _configs = const [];
  List<WatchConfig> get configs => _configs;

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
    _onboarded = await store.loadOnboarded();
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
  Future<void> refresh() async {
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
    }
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
    final period = resolvePeriod(config.period, now);
    UsageResult result;
    if (period.isEmptyAt(now)) {
      result = const UsageOk(rx: 0, tx: 0);
    } else {
      try {
        result = await api.queryUsage(
          UsageQuery(
            start: period.start,
            end: period.effectiveEnd(now),
            roaming: config.roaming,
            source: config.source,
            sim: config.sim,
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
  }

  /// 複製一組設定，插在原本那組的後面。
  Future<WatchConfig?> duplicate(String id) async {
    final index = _configs.indexWhere((c) => c.id == id);
    if (index < 0) return null;
    final source = _configs[index];
    final copy = source.copyWith(
      id: WatchConfig.newId(),
      name: '${source.name} 複本',
    );
    final next = List<WatchConfig>.of(_configs)..insert(index + 1, copy);
    _configs = next;
    await store.saveConfigs(_configs);
    notifyListeners();
    unawaited(refresh());
    return copy;
  }
}
