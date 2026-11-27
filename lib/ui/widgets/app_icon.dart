import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../data/native_api.dart';

/// 應用圖示（由原生以 PackageManager 讀取）的簡單記憶體快取。
class AppIconCache {
  AppIconCache(this._api);

  final NativeApi _api;
  final Map<String, Future<Uint8List?>> _futures = {};

  Future<Uint8List?> get(String packageName) => _futures.putIfAbsent(
    packageName,
    () => _api.getAppIcon(packageName).catchError((_) => null),
  );
}

class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.cache,
    required this.packageName,
    this.size = 40,
  });

  final AppIconCache cache;
  final String packageName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.android_rounded,
      size: size * 0.8,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return SizedBox(
      width: size,
      height: size,
      child: FutureBuilder<Uint8List?>(
        future: cache.get(packageName),
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes == null) return Center(child: placeholder);
          return Image.memory(
            bytes,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
          );
        },
      ),
    );
  }
}
