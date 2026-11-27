import 'package:material_ui/material_ui.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// 這個 App 只提供一種中文（正體，台灣用語）。系統語言是任何中文（含簡體、香港）
/// 都對應到它，連同 Material 元件（日期選擇器等）一起用正體中文。
const Locale kTraditionalChinese = Locale('zh', 'TW');

/// 依系統語言挑選：中文 → 正體中文；日文 → 日文；其他一律英文。
Locale resolveAppLocale(Locale? locale, Iterable<Locale> supported) {
  switch (locale?.languageCode) {
    case 'zh':
      return kTraditionalChinese;
    case 'ja':
      return const Locale('ja');
    default:
      return const Locale('en');
  }
}
