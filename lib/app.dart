import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'state/app_controller.dart';
import 'ui/home_page.dart';
import 'ui/permission_page.dart';
import 'ui/theme.dart';

/// App 在前景時自動重新整理的間隔。系統在查詢時才更新統計，而且 15 秒內只會做一次
/// （被擋下的查詢也會重新計時），所以間隔一定要大於 15 秒。
const Duration kForegroundRefreshInterval = Duration(seconds: 30);

class LowbeamApp extends StatefulWidget {
  const LowbeamApp({super.key, required this.controller, this.locale});

  final AppController controller;

  /// 指定語言（測試用）；null 時跟著系統語言。
  final Locale? locale;

  @override
  State<LowbeamApp> createState() => _LowbeamAppState();
}

class _LowbeamAppState extends State<LowbeamApp> with WidgetsBindingObserver {
  AppController get c => widget.controller;

  Timer? _ticker;

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(kForegroundRefreshInterval, (_) {
      if (c.initialized && !c.needsPermissionGate && !c.refreshing) {
        c.refresh(notifyWidgets: false);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    c.init();
    _startTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 回到前景（包含從系統設定頁回來）就重新整理；離開前景就停止定時更新。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (c.initialized) {
        c.loadLanguage();
        c.refresh();
      }
      _startTicker();
    } else {
      _ticker?.cancel();
      // 定時更新期間沒有通知 widget，離開時補一次。
      if (state == AppLifecycleState.paused && c.initialized) c.updateWidgets();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => MaterialApp(
        title: 'Lowbeam',
        debugShowCheckedModeBanner: false,
        locale:
            widget.locale ?? (c.language.isEmpty ? null : Locale(c.language)),
        onGenerateTitle: (_) => 'Lowbeam',
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: resolveAppLocale,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        themeMode: ThemeMode.system,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: _home(),
      ),
    );
  }

  Widget _home() {
    if (!c.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (c.needsPermissionGate) return PermissionPage(controller: c, gate: true);
    return HomePage(controller: c);
  }
}
