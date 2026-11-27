import 'package:material_ui/material_ui.dart';

/// 依設計稿定義的語意色：卡片、各類標籤、提醒。
/// 淺色用設計稿的色票；深色是對應的暗色版本（對比度都有檢查過）。
@immutable
class LowbeamColors extends ThemeExtension<LowbeamColors> {
  const LowbeamColors({
    required this.card,
    required this.simBg,
    required this.simFg,
    required this.roamingBg,
    required this.roamingFg,
    required this.tetherBg,
    required this.tetherFg,
    required this.neutralBg,
    required this.neutralFg,
    required this.warning,
    required this.warningBg,
    required this.onWarningBg,
    required this.success,
    required this.successBg,
  });

  final Color card;

  /// SIM 標籤（藍）
  final Color simBg, simFg;

  /// 漫遊標籤（橘）
  final Color roamingBg, roamingFg;

  /// 熱點分享、特殊項目標籤（青綠）
  final Color tetherBg, tetherFg;

  /// 其他標籤（灰）
  final Color neutralBg, neutralFg;

  /// 提醒文字與圖示（橘）
  final Color warning;

  /// 查不到、需要處理時的提示區塊
  final Color warningBg, onWarningBg;

  /// 「已允許」徽章
  final Color success, successBg;

  static const light = LowbeamColors(
    card: Color(0xFFFFFFFF),
    simBg: Color(0xFFEAF0FA),
    simFg: Color(0xFF174A94),
    roamingBg: Color(0xFFFCEEE3),
    roamingFg: Color(0xFF9A4410),
    tetherBg: Color(0xFFE6F1EF),
    tetherFg: Color(0xFF1D5E55),
    neutralBg: Color(0xFFEEF0F3),
    neutralFg: Color(0xFF3D434F),
    warning: Color(0xFF9A4410),
    warningBg: Color(0xFFFCEEE3),
    onWarningBg: Color(0xFF6B3009),
    success: Color(0xFF1E6B3A),
    successBg: Color(0xFFE3F2E8),
  );

  static const dark = LowbeamColors(
    card: Color(0xFF1A1F29),
    simBg: Color(0xFF1F3A66),
    simFg: Color(0xFFCFE0FF),
    roamingBg: Color(0xFF4A2A12),
    roamingFg: Color(0xFFFFD2B0),
    tetherBg: Color(0xFF17413B),
    tetherFg: Color(0xFFBDEBE1),
    neutralBg: Color(0xFF2A303B),
    neutralFg: Color(0xFFD3D7DF),
    warning: Color(0xFFFFB784),
    warningBg: Color(0xFF3A2410),
    onWarningBg: Color(0xFFFFD9BF),
    success: Color(0xFF8FD6A8),
    successBg: Color(0xFF1B3A28),
  );

  static LowbeamColors of(BuildContext context) =>
      Theme.of(context).extension<LowbeamColors>() ?? light;

  @override
  LowbeamColors copyWith() => this;

  @override
  LowbeamColors lerp(ThemeExtension<LowbeamColors>? other, double t) =>
      t < 0.5 ? this : (other as LowbeamColors? ?? this);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1F5FBF),
    brightness: brightness,
  );
  final scheme = dark
      ? base.copyWith(
          primary: const Color(0xFF8AB4F8),
          onPrimary: const Color(0xFF0B2A5B),
          primaryContainer: const Color(0xFF1F3A66),
          onPrimaryContainer: const Color(0xFFD6E4FF),
          secondaryContainer: const Color(0xFF1F3A66),
          onSecondaryContainer: const Color(0xFFD6E4FF),
          surface: const Color(0xFF101319),
          onSurface: const Color(0xFFE4E6EB),
          onSurfaceVariant: const Color(0xFFA3A9B6),
          outline: const Color(0xFF8A909C),
          outlineVariant: const Color(0xFF3A4150),
          surfaceContainerLow: const Color(0xFF151A22),
          surfaceContainer: const Color(0xFF1A1F29),
          surfaceContainerHigh: const Color(0xFF222833),
          surfaceContainerHighest: const Color(0xFF2A303B),
        )
      : base.copyWith(
          primary: const Color(0xFF1F5FBF),
          onPrimary: const Color(0xFFFFFFFF),
          primaryContainer: const Color(0xFFEAF0FA),
          onPrimaryContainer: const Color(0xFF174A94),
          secondaryContainer: const Color(0xFFEAF0FA),
          onSecondaryContainer: const Color(0xFF174A94),
          surface: const Color(0xFFF4F5F7),
          onSurface: const Color(0xFF16181D),
          onSurfaceVariant: const Color(0xFF5B6270),
          outline: const Color(0xFF7C8290),
          outlineVariant: const Color(0xFFC4C8D0),
          surfaceContainerLow: const Color(0xFFF4F5F7),
          surfaceContainer: const Color(0xFFEEF0F3),
          surfaceContainerHigh: const Color(0xFFEAECF0),
          surfaceContainerHighest: const Color(0xFFE4E7EC),
        );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark
          ? LowbeamColors.dark.card
          : LowbeamColors.light.card,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark
          ? LowbeamColors.dark.card
          : LowbeamColors.light.card,
      surfaceTintColor: Colors.transparent,
    ),
    extensions: [dark ? LowbeamColors.dark : LowbeamColors.light],
  );
}

/// 設計稿的卡片：白底（深色為深灰）、圓角 16、沒有陰影。
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = LowbeamColors.of(context);
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// 依類型上色的標籤（設計稿：SIM 藍、漫遊橘、熱點分享青綠、其他灰）。
enum ChipKind { sim, roaming, tether, neutral }

class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    required this.kind,
    this.icon,
  });

  final String label;
  final ChipKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = LowbeamColors.of(context);
    final (bg, fg) = switch (kind) {
      ChipKind.sim => (c.simBg, c.simFg),
      ChipKind.roaming => (c.roamingBg, c.roamingFg),
      ChipKind.tether => (c.tetherBg, c.tetherFg),
      ChipKind.neutral => (c.neutralBg, c.neutralFg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: fg, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
