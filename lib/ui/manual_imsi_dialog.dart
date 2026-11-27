import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/native_api.dart';
import '../logic/format.dart';
import '../logic/imsi.dart';
import '../models/watch_config.dart';
import '../state/app_controller.dart';
import 'messages.dart';

/// 手動輸入 IMSI（一次性設定）。回傳整理過的 IMSI，取消時回傳 null。
Future<String?> showManualImsiDialog(
  BuildContext context,
  AppController controller, {
  String? initial,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _ManualImsiDialog(controller: controller, initial: initial),
  );
}

class _ManualImsiDialog extends StatefulWidget {
  const _ManualImsiDialog({required this.controller, this.initial});

  final AppController controller;
  final String? initial;

  @override
  State<_ManualImsiDialog> createState() => _ManualImsiDialogState();
}

class _ManualImsiDialogState extends State<_ManualImsiDialog> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial ?? '',
  );
  bool _verifying = false;
  String? _verifyResult;
  bool _verifyOk = false;

  String get _imsi => normalizeImsi(_text.text);
  bool get _valid => isPlausibleImsi(_imsi);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// 用輸入的 IMSI 查近 90 天，讓使用者當場確認有沒有查到流量。
  Future<void> _verify() async {
    final c = widget.controller;
    final now = c.now();
    setState(() {
      _verifying = true;
      _verifyResult = null;
    });
    String text;
    var ok = false;
    try {
      final result = await c.api.queryUsage(
        UsageQuery(
          start: now.subtract(const Duration(days: 90)),
          end: now,
          roaming: RoamingMode.all,
          source: const SourceSpec(),
          sim: SimSelection.manual(_imsi),
        ),
      );
      switch (result) {
        case UsageOk(:final total, :final carrierMismatch):
          if (total > 0) {
            ok = true;
            text = '查到近 90 天共 ${formatBytes(total)}，看起來正確。';
          } else {
            text = '查到 0 B。可能是 IMSI 輸入錯誤，也可能這張卡近 90 天沒有用過行動數據。';
          }
          if (carrierMismatch) {
            text += '\n注意：目前插著的 SIM 和這個 IMSI 不是同一家電信。';
          }
        case UsageFailure():
          final m = describeFailure(
            result,
            const WatchConfig(id: '', name: '', period: RecentPeriod(days: 1)),
          );
          text = '${m.title}：${m.body}';
      }
    } catch (e) {
      text = '驗證失敗：$e';
    }
    if (!mounted) return;
    setState(() {
      _verifying = false;
      _verifyResult = text;
      _verifyOk = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AlertDialog(
      title: const Text('手動輸入 IMSI'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'IMSI 是 SIM 卡的用戶識別碼，用來在系統統計裡區分是哪一張卡。'
              '只要輸入一次，之後不需要 Shizuku。只會存在這支手機裡。',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _text,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9\s\-]')),
              ],
              maxLength: 20,
              decoration: InputDecoration(
                labelText: 'IMSI（14–15 位數字）',
                border: const OutlineInputBorder(),
                errorText: _text.text.isNotEmpty && !_valid
                    ? '應為 14–15 位數字'
                    : null,
              ),
              onChanged: (_) => setState(() => _verifyResult = null),
            ),
            const SizedBox(height: 4),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('怎麼找到 IMSI？'),
              childrenPadding: EdgeInsets.zero,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '1. 打開撥號畫面，輸入 *#*#4636#*#*（有些機型打完就會跳出，有些要再按撥號鍵），'
                  '進入「手機資訊」，部分機型會在這裡顯示 IMSI。\n'
                  '2. 也可以看「設定 → 關於手機 → SIM 卡狀態」，少數廠牌會列出 IMSI。\n'
                  '3. 電信業者的 App、客服或 SIM 卡本身的資料，有時也查得到。\n\n'
                  '注意：*#06# 顯示的是 IMEI（手機本身的序號），不是 IMSI，不能用。\n'
                  '不是每個廠牌、每個 Android 版本都找得到 IMSI；找不到的話，只能改用 Shizuku。\n\n'
                  'IMSI 開頭是 3 碼國碼（台灣 466、日本 440 / 441）加 2–3 碼電信代碼，共 15 碼。',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
              ],
            ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: _valid && !_verifying ? _verify : null,
              icon: _verifying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.fact_check_outlined),
              label: const Text('驗證（查近 90 天）'),
            ),
            if (_verifyResult != null) ...[
              const SizedBox(height: 8),
              Text(
                _verifyResult!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _verifyOk ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _valid ? () => Navigator.pop(context, _imsi) : null,
          child: const Text('確定'),
        ),
      ],
    );
  }
}
