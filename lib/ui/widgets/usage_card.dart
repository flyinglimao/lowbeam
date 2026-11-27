import 'package:material_ui/material_ui.dart';

import '../../data/native_api.dart';
import '../../logic/format.dart';
import '../../logic/period_calculator.dart';
import '../../models/watch_config.dart';
import '../../state/app_controller.dart';
import '../messages.dart';

/// 主畫面的一張觀察卡片。
class UsageCard extends StatelessWidget {
  const UsageCard({
    super.key,
    required this.state,
    required this.now,
    required this.onTap,
    required this.onLongPress,
    required this.onFixPermissions,
  });

  final CardState state;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onFixPermissions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final config = state.config;
    final period = state.period ?? resolvePeriod(config.period, now);
    final result = state.result;

    return Card.filled(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      config.name.isEmpty ? '未命名' : config.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (state.loading)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                describePeriod(config.period, period, now),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              switch (result) {
                UsageOk() => _Totals(result: result),
                UsageFailure() => _Failure(
                  failure: result,
                  config: config,
                  onFix: onFixPermissions,
                ),
                null => Text(
                  '讀取中…',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              },
              if (result is UsageOk && result.carrierMismatch) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.sim_card_alert_outlined,
                      size: 16,
                      color: scheme.tertiary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '目前插著的 SIM 和這個 IMSI 不是同一家電信，可能已經換卡。',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.tertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (isPossiblyIncomplete(period.start, now)) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: scheme.tertiary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '資料可能不完整（系統只保留約 $kStatsRetentionDays 天）',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.tertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              _Chips(config: config),
            ],
          ),
        ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.result});

  final UsageOk result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formatBytes(result.total),
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            _Direction(
              icon: Icons.south_rounded,
              label: '下載',
              bytes: result.rx,
            ),
            const SizedBox(width: 24),
            _Direction(
              icon: Icons.north_rounded,
              label: '上傳',
              bytes: result.tx,
            ),
          ],
        ),
      ],
    );
  }
}

class _Direction extends StatelessWidget {
  const _Direction({
    required this.icon,
    required this.label,
    required this.bytes,
  });

  final IconData icon;
  final String label;
  final int bytes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text('$label ${formatBytes(bytes)}', style: theme.textTheme.bodyMedium),
      ],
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
    final scheme = theme.colorScheme;
    final message = describeFailure(failure, config);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: scheme.onErrorContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            message.body,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onErrorContainer,
            ),
          ),
          if (message.needsPermissionPage)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onFix,
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onErrorContainer,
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
  const _Chips({required this.config});

  final WatchConfig config;

  @override
  Widget build(BuildContext context) {
    final roaming = roamingChipLabel(config.roaming);
    final chips = <(IconData, String)>[
      (
        Icons.sim_card_outlined,
        config.sim.specific ? (config.sim.label ?? 'SIM') : '全部 SIM',
      ),
      if (roaming != null) (Icons.public_rounded, roaming),
      for (final label in sourceChipLabels(config.source))
        (Icons.apps_rounded, label),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final (icon, label) in chips)
          Chip(
            avatar: Icon(icon, size: 16),
            label: Text(label),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
      ],
    );
  }
}
