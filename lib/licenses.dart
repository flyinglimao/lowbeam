import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 把 Flutter 沒辦法自動收集的授權放進「開放原始碼授權」頁：
/// 本專案自己的 GPL、以及原生端（Kotlin）用到的 Shizuku API。
/// Dart 套件與 Flutter 本身的授權由 Flutter 自動收集。
void registerExtraLicenses() {
  LicenseRegistry.addLicense(() async* {
    final shizuku = await rootBundle.loadString(
      'assets/licenses/shizuku-api-MIT.txt',
    );
    yield LicenseEntryWithLineBreaks([
      'Shizuku API / provider (RikkaApps/Shizuku-API)',
    ], shizuku);

    final gpl = await rootBundle.loadString('LICENSE');
    yield LicenseEntryWithLineBreaks([
      'Lowbeam',
      'traffic-light (leekleak/traffic-light) — transaction-code lookup technique',
    ], gpl);
  });
}
