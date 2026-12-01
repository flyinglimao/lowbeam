import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../logic/period_calculator.dart';

/// 說明數字怎麼來的（2 小時粒度、資料保留期限）。
Future<void> showStatsInfoDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        icon: const Icon(Icons.info_outline_rounded),
        title: Text(l10n.statsInfoTitle),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.statsInfoGranularity),
              const SizedBox(height: 12),
              Text(l10n.statsInfoRetention(kStatsRetentionDays)),
              const SizedBox(height: 12),
              Text(l10n.statsInfoRoaming),
              const SizedBox(height: 12),
              Text(l10n.statsInfoUnits),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.statsInfoGotIt),
          ),
        ],
      );
    },
  );
}

/// 選擇流量進位方式（1024 或 1000）。
Future<void> showUnitBaseDialog(
  BuildContext context,
  int current,
  ValueChanged<int> onSelected,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.homeMenuUnit),
      content: RadioGroup<int>(
        groupValue: current,
        onChanged: (v) {
          if (v == null) return;
          onSelected(v);
          Navigator.pop(context);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<int>(
              value: 1024,
              title: Text(context.l10n.unit1024Title),
              subtitle: Text(context.l10n.unit1024Subtitle),
            ),
            RadioListTile<int>(
              value: 1000,
              title: Text(context.l10n.unit1000Title),
              subtitle: Text(context.l10n.unit1000Subtitle),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.commonCancel),
        ),
      ],
    ),
  );
}

/// 選擇 App 語言。語言名稱固定用該語言自己的寫法，看不懂目前語言也找得到。
Future<void> showLanguageDialog(
  BuildContext context,
  String current,
  ValueChanged<String> onSelected,
) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final options = {
        '': context.l10n.languageSystem,
        'zh-TW': '正體中文',
        'en': 'English',
        'ja': '日本語',
      };
      return AlertDialog(
        title: Text(context.l10n.homeMenuLanguage),
        content: RadioGroup<String>(
          groupValue: current,
          onChanged: (v) {
            if (v == null) return;
            // 對話框的選項值是語言代碼，存的時候換回完整的 tag。
            onSelected(v == 'zh' ? 'zh-TW' : v);
            Navigator.pop(context);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final MapEntry(:key, :value) in options.entries)
                RadioListTile<String>(
                  value: key.split('-').first,
                  title: Text(value),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.commonCancel),
          ),
        ],
      );
    },
  );
}
