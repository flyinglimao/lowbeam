import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/native_api.dart';
import '../l10n/l10n.dart';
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
    final l10n = context.l10n;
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
            text = l10n.simVerifyOk(formatBytes(total, base: c.unitBase));
          } else {
            text = l10n.simVerifyZero;
          }
          if (carrierMismatch) {
            text += l10n.simVerifyMismatch;
          }
        case UsageFailure():
          final m = describeFailure(
            result,
            const WatchConfig(id: '', name: '', period: RecentPeriod(days: 1)),
            l10n,
          );
          text = l10n.failTitleBody(m.body, m.title);
      }
    } catch (e) {
      text = l10n.simVerifyError('$e');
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
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.simDialogDeleteTitle(existing.name)),
        content: Text(
          used == 0
              ? l10n.simDialogDeleteUnused
              : l10n.simDialogDeleteUsed(used),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonDelete),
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
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    final editing = widget.existing != null;
    return AlertDialog(
      title: Text(editing ? l10n.simDialogTitleEdit : l10n.simDialogTitleNew),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.simDialogIntro, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.simDialogNameLabel,
                hintText: l10n.simDialogNameHint,
                border: const OutlineInputBorder(),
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
                labelText: l10n.simDialogImsiLabel,
                border: const OutlineInputBorder(),
                errorText: _imsiText.text.isNotEmpty && !_valid
                    ? l10n.simDialogImsiError
                    : null,
              ),
              onChanged: (_) => setState(() => _verifyResult = null),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l10n.simDialogHowTitle),
              childrenPadding: EdgeInsets.zero,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.simDialogHowBody, style: theme.textTheme.bodySmall),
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
              label: Text(l10n.simDialogVerify),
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
            child: Text(l10n.commonDelete),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _valid ? _save : null,
          child: Text(l10n.commonOk),
        ),
      ],
    );
  }
}
