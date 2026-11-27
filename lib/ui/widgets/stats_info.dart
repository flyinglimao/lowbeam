import 'package:material_ui/material_ui.dart';

import '../../logic/period_calculator.dart';

/// 說明數字怎麼來的（2 小時粒度、資料保留期限）。
const String kGranularityNote =
    '系統大約每 2 小時才記錄一次流量，查詢時會把與區間重疊的整個時段都算進去，'
    '所以區間開頭與結尾的數字可能比實際多一些。';

const String kRetentionNote =
    '系統只保留約 $kStatsRetentionDays 天的統計，更早的流量查不到，'
    '開始時間早於這個範圍的設定會標示「資料可能不完整」。';

Future<void> showStatsInfoDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.info_outline_rounded),
      title: const Text('關於這些數字'),
      content: const SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(kGranularityNote),
            SizedBox(height: 12),
            Text(kRetentionNote),
            SizedBox(height: 12),
            Text('是否為漫遊，是依系統當時的判定。熱點分享與已移除的應用會各自獨立計算。'),
            SizedBox(height: 12),
            Text('流量單位以 1000 為進位（1 GB = 1000 MB），和電信業者的計算方式相同。'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('知道了'),
        ),
      ],
    ),
  );
}
