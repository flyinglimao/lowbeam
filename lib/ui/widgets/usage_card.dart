import 'package:material_ui/material_ui.dart';

import '../../data/native_api.dart';
import '../../logic/format.dart';
import '../../logic/period_calculator.dart';
import '../../models/watch_config.dart';
import '../../state/app_controller.dart';
import '../messages.dart';
import '../theme.dart';

/// 主畫面的一張觀察卡片（版面與配色依設計稿）。
class UsageCard extends StatelessWidget {
  const UsageCard({
    super.key,
    required this.state,
    required this.now,
    required this.simLabel,
    required this.unitBase,
    required this.onTap,
    required this.onLongPress,
    required this.onFixPermissions,
  });

  final CardState state;
  final DateTime now;

  /// 已經套用「已儲存 SIM」名稱的 SIM 標籤文字。
  final String simLabel;

  /// 流量進位（1024 或 1000）。
  final int unitBase;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onFixPermissions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = LowbeamColors.of(context);
    final config = state.config;
    final period =
        state.period ??
        resolvePeriod(config.period, now, zoneOffset: config.zoneOffset);
    final result = state.result;

    return SurfaceCard(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      config.name.isEmpty ? '未命名' : config.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      describePeriod(
                        config.period,
                        period,
                        now,
                        zoneOffset: config.zoneOffset,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (result is UsageOk)
                _Total(bytes: result.total, base: unitBase)
              else if (state.loading || result == null)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: scheme.primary,
                  ),
                ),
            ],
          ),
          if (result is UsageFailure) ...[
            const SizedBox(height: 12),
            _Failure(failure: result, config: config, onFix: onFixPermissions),
          ],
          const SizedBox(height: 12),
          _Chips(config: config, simLabel: simLabel),
          if (result is UsageOk) ...[
            const SizedBox(height: 12),
            DefaultTextStyle.merge(
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                color: colors.neutralFg,
              ),
              child: Wrap(
                spacing: 16,
                children: [
                  Text('下載 ${formatBytes(result.rx, base: unitBase)}'),
                  Text('上傳 ${formatBytes(result.tx, base: unitBase)}'),
                ],
              ),
            ),
            if (result.carrierMismatch)
              _Note(
                icon: Icons.sim_card_alert_outlined,
                text: '目前插著的 SIM 和這個 IMSI 不是同一家電信，可能已經換卡。',
              ),
          ],
          if (isPossiblyIncomplete(period.start, now))
            _Note(
              icon: Icons.warning_amber_rounded,
              text: '資料可能不完整（系統只保留約 $kStatsRetentionDays 天）',
            ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.bytes, required this.base});

  final int bytes;
  final int base;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parts = formatBytes(bytes, base: base).split(' ');
    return Text.rich(
      TextSpan(
        text: parts.first,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 26,
        ),
        children: [
          TextSpan(
            text: ' ${parts.last}',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = LowbeamColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 16, color: colors.warning),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.warning),
            ),
          ),
        ],
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({
    required this.failure,
    required this.config,
    required this.onFix,
  });

  final UsageFailure failure;
  final WatchConfig config;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = LowbeamColors.of(context);
    final message = describeFailure(failure, config);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.warningBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: colors.warning),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onWarningBg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            message.body,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onWarningBg,
              height: 1.5,
            ),
          ),
          if (message.needsPermissionPage)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onFix,
                style: TextButton.styleFrom(
                  foregroundColor: colors.onWarningBg,
                ),
                child: const Text('前往設定'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.config, required this.simLabel});

  final WatchConfig config;
  final String simLabel;

  @override
  Widget build(BuildContext context) {
    final roaming = roamingChipLabel(config.roaming);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        TagChip(label: simLabel, kind: ChipKind.sim),
        if (roaming != null) TagChip(label: roaming, kind: ChipKind.roaming),
        for (final label in sourceChipLabels(config.source))
          TagChip(
            label: label,
            kind: label.contains('熱點分享') ? ChipKind.tether : ChipKind.neutral,
          ),
      ],
    );
  }
}
