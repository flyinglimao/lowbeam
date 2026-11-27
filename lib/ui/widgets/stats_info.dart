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
            Text(
              '各家電信業者換算 GB 的方式不盡相同：有些用 1 GB = 1024 MB，手機的系統設定頁則用 1 GB = 1000 MB。'
              '可以在選單的「流量單位」切換，預設 1024。',
            ),
            SizedBox(height: 12),
            Text(
              '業者計費時是否算入封包標頭、怎麼進位、怎麼切計費日，都和手機端的記錄不同，所以即使進位方式選對了，數字也不會和帳單完全一致。',
            ),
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

/// 選擇流量進位方式（1024 或 1000）。
Future<void> showUnitBaseDialog(
  BuildContext context,
  int current,
  ValueChanged<int> onSelected,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('流量單位'),
      content: RadioGroup<int>(
        groupValue: current,
        onChanged: (v) {
          if (v == null) return;
          onSelected(v);
          Navigator.pop(context);
        },
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<int>(
              value: 1024,
              title: Text('1 GB = 1024 MB（預設）'),
              subtitle: Text('部分業者的算法（例如 Verizon、mineo），數字比較接近它們 App 顯示的用量'),
            ),
            RadioListTile<int>(
              value: 1000,
              title: Text('1 GB = 1000 MB'),
              subtitle: Text('和 Android 系統設定頁的流量數字一致'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
      ],
    ),
  );
}
