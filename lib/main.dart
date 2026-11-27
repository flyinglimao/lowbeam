import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/config_store.dart';
import 'data/native_api.dart';
import 'state/app_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(
    api: MethodChannelNativeApi(),
    store: SharedPrefsConfigStore(),
  );
  runApp(LowbeamApp(controller: controller));
}
