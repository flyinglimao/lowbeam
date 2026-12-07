import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/watch_config.dart';

/// 觀察設定的儲存介面。
abstract class ConfigStore {
  Future<List<WatchConfig>> loadConfigs();
  Future<void> saveConfigs(List<WatchConfig> configs);
  Future<List<SavedSim>> loadSavedSims();
  Future<void> saveSavedSims(List<SavedSim> sims);
  Future<int> loadUnitBase();
  Future<void> saveUnitBase(int base);
  Future<bool> loadOnboarded();
  Future<void> saveOnboarded(bool value);
  Future<bool> loadWizardMode();
  Future<void> saveWizardMode(bool value);
}

/// 用 shared_preferences 存一份 JSON。
///
/// 資料量很小（幾組設定）、只會整份讀寫、不需要查詢或關聯，
/// 所以不需要 drift / SQLite 的程式碼產生與 migration 負擔。
/// JSON 內有 `version` 欄位，之後要改格式可以做遷移。
class SharedPrefsConfigStore implements ConfigStore {
  static const _configsKey = 'watch_configs';
  static const _simsKey = 'saved_sims';
  static const _unitBaseKey = 'unit_base';
  static const _onboardedKey = 'onboarded';
  static const _wizardKey = 'edit_wizard';
  static const schemaVersion = 1;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<List<WatchConfig>> loadConfigs() async {
    final raw = (await _prefs).getString(_configsKey);
    return decodeConfigs(raw);
  }

  @override
  Future<void> saveConfigs(List<WatchConfig> configs) async {
    await (await _prefs).setString(_configsKey, encodeConfigs(configs));
  }

  @override
  Future<List<SavedSim>> loadSavedSims() async =>
      decodeSavedSims((await _prefs).getString(_simsKey));

  @override
  Future<void> saveSavedSims(List<SavedSim> sims) async {
    await (await _prefs).setString(_simsKey, encodeSavedSims(sims));
  }

  @override
  Future<int> loadUnitBase() async {
    final v = (await _prefs).getInt(_unitBaseKey);
    return v == 1000 ? 1000 : 1024;
  }

  @override
  Future<void> saveUnitBase(int base) async {
    await (await _prefs).setInt(_unitBaseKey, base == 1000 ? 1000 : 1024);
  }

  @override
  Future<bool> loadOnboarded() async =>
      (await _prefs).getBool(_onboardedKey) ?? false;

  @override
  Future<void> saveOnboarded(bool value) async {
    await (await _prefs).setBool(_onboardedKey, value);
  }

  @override
  Future<bool> loadWizardMode() async =>
      (await _prefs).getBool(_wizardKey) ?? false;

  @override
  Future<void> saveWizardMode(bool value) async {
    await (await _prefs).setBool(_wizardKey, value);
  }
}

String encodeConfigs(List<WatchConfig> configs) => jsonEncode({
  'version': SharedPrefsConfigStore.schemaVersion,
  'configs': [for (final c in configs) c.toJson()],
});

/// 解析失敗或內容壞掉時回傳空清單，不讓 App 因為資料問題打不開。
List<WatchConfig> decodeConfigs(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const [];
    final list = decoded['configs'];
    if (list is! List) return const [];
    return [
      for (final item in list)
        if (item is Map) WatchConfig.fromJson(item.cast<String, Object?>()),
    ];
  } on FormatException {
    return const [];
  }
}

String encodeSavedSims(List<SavedSim> sims) => jsonEncode({
  'version': SharedPrefsConfigStore.schemaVersion,
  'sims': [for (final s in sims) s.toJson()],
});

List<SavedSim> decodeSavedSims(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map || decoded['sims'] is! List) return const [];
    return [
      for (final item in decoded['sims'] as List) ?SavedSim.tryFromJson(item),
    ];
  } on FormatException {
    return const [];
  }
}
