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
