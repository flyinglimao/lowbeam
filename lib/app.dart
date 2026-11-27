import 'package:material_ui/material_ui.dart';

import 'state/app_controller.dart';
import 'ui/home_page.dart';
import 'ui/permission_page.dart';

class LowbeamApp extends StatefulWidget {
  const LowbeamApp({super.key, required this.controller});

  final AppController controller;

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
      locale: const Locale('zh', 'TW'),
      supportedLocales: const [Locale('zh', 'TW')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      themeMode: ThemeMode.system,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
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

  ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1E88E5),
      brightness: brightness,
    ),
    visualDensity: VisualDensity.standard,
  );
}
