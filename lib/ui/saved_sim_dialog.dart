import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/native_api.dart';
import '../logic/format.dart';
import '../logic/imsi.dart';
import '../models/watch_config.dart';
import '../state/app_controller.dart';
import 'messages.dart';

/// 對話框的結果：新增／修改後的 SIM，或是被刪除了。
class SavedSimResult {
  const SavedSimResult.saved(SavedSim this.sim) : deleted = false;
  const SavedSimResult.deleted() : sim = null, deleted = true;

  final SavedSim? sim;
  final bool deleted;
}

/// 新增或修改一張「已儲存的 SIM」（手動輸入 IMSI，一次性設定，所有觀察設定都能選）。
Future<SavedSimResult?> showSavedSimDialog(
  BuildContext context,
  AppController controller, {
  SavedSim? existing,
}) {
  return showDialog<SavedSimResult>(
    context: context,
    builder: (_) => _SavedSimDialog(controller: controller, existing: existing),
  );
}

class _SavedSimDialog extends StatefulWidget {
  const _SavedSimDialog({required this.controller, this.existing});

  final AppController controller;
  final SavedSim? existing;

  @override
  State<_SavedSimDialog> createState() => _SavedSimDialogState();
}

class _SavedSimDialogState extends State<_SavedSimDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late final TextEditingController _imsiText = TextEditingController(
    text: widget.existing?.imsi ?? '',
  );
  bool _verifying = false;
  String? _verifyResult;
  bool _verifyOk = false;

  String get _imsi => normalizeImsi(_imsiText.text);
  bool get _valid => isPlausibleImsi(_imsi);

  @override
  void dispose() {
    _name.dispose();
    _imsiText.dispose();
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
            text = '查到近 90 天共 ${formatBytes(total, base: c.unitBase)}，看起來正確。';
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

  Future<void> _save() async {
    final c = widget.controller;
    final existing = widget.existing;
    final SavedSim sim;
    if (existing == null) {
      sim = await c.addSavedSim(name: _name.text, imsi: _imsi);
    } else {
      sim = existing.copyWith(
        name: _name.text.trim().isEmpty ? imsiLabel(_imsi) : _name.text.trim(),
        imsi: _imsi,
      );
      await c.updateSavedSim(sim);
    }
    if (mounted) Navigator.pop(context, SavedSimResult.saved(sim));
  }

  Future<void> _delete() async {
    final existing = widget.existing!;
    final used = widget.controller.configsUsingSim(existing.id);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('刪除「${existing.name}」？'),
        content: Text(
          used == 0
              ? '會從已儲存的 SIM 刪除，無法復原。'
              : '有 $used 組觀察設定正在使用這張 SIM，刪除後它們會顯示「這張 SIM 已被刪除」，需要重新選擇。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('刪除'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await widget.controller.removeSavedSim(existing.id);
    if (mounted) Navigator.pop(context, const SavedSimResult.deleted());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final editing = widget.existing != null;
    return AlertDialog(
      title: Text(editing ? '修改 SIM' : '新增 SIM'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '輸入 SIM 的 IMSI（用戶識別碼），系統的流量統計就是靠它區分是哪一張卡。'
              '只要輸入一次，存好之後所有觀察設定都能直接選，也不需要 Shizuku。只會存在這支手機裡。',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: '名稱（選填）',
                hintText: '例如：日本主卡、旅遊 SIM',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _imsiText,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9\s\-]')),
              ],
              maxLength: 20,
              decoration: InputDecoration(
                labelText: 'IMSI（14–15 位數字）',
                border: const OutlineInputBorder(),
                errorText: _imsiText.text.isNotEmpty && !_valid
                    ? '應為 14–15 位數字'
                    : null,
              ),
              onChanged: (_) => setState(() => _verifyResult = null),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('怎麼找到 IMSI？'),
              childrenPadding: EdgeInsets.zero,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '沒有一個所有手機都通用的位置，下面是常見的幾種，依機型不一定有：\n'
                  '1. 打開撥號畫面，輸入 *#*#4636#*#*（有些機型打完就會跳出，有些要再按撥號鍵），'
                  '進入「手機資訊」，看有沒有 IMSI 或「訂閱者 ID」。\n'
                  '2. 設定 → 關於手機 →「SIM 卡狀態」（或「SIM 卡資訊」），有些廠牌會列出 IMSI。\n'
                  '3. 電信業者的 App 或客服。\n\n'
                  '如果以上都找不到，就只能改用 Shizuku 讓 App 自己讀取。\n\n'
                  'IMSI 開頭是 3 碼國碼（台灣 466、日本 440 / 441）加 2–3 碼電信代碼，共 15 碼。',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
              ],
            ),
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
        if (editing)
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            child: const Text('刪除'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _valid ? _save : null, child: const Text('確定')),
      ],
    );
  }
}
