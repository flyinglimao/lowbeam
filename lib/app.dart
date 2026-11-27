import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'state/app_controller.dart';
import 'ui/home_page.dart';
import 'ui/permission_page.dart';
import 'ui/theme.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    c.init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 回到前景（包含從系統設定頁回來）就重新整理。
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && c.initialized) {
      c.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lowbeam',
      debugShowCheckedModeBanner: false,
      locale: widget.locale,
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
      home: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          if (!c.initialized) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (c.needsPermissionGate) {
            return PermissionPage(controller: c, gate: true);
          }
          return HomePage(controller: c);
        },
      ),
    );
  }
}
