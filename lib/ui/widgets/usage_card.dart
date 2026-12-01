import 'package:material_ui/material_ui.dart';

import '../../data/native_api.dart';
import '../../l10n/l10n.dart';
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
    final l10n = context.l10n;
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
                      config.name.isEmpty ? l10n.commonUnnamed : config.name,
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
                        l10n,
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
                  Text(
                    l10n.cardDownload(formatBytes(result.rx, base: unitBase)),
                  ),
                  Text(l10n.cardUpload(formatBytes(result.tx, base: unitBase))),
                ],
              ),
            ),
            if (quotaBytes(config.quota, unitBase) case final quota?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  result.total > quota
                      ? l10n.cardQuotaOver(
                          formatBytes(result.total - quota, base: unitBase),
                          formatBytes(quota, base: unitBase),
                        )
                      : l10n.cardQuotaLeft(
                          formatBytes(quota - result.total, base: unitBase),
                          formatBytes(quota, base: unitBase),
                        ),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: result.total > quota ? scheme.error : scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (result.carrierMismatch)
              _Note(
                icon: Icons.sim_card_alert_outlined,
                text: l10n.cardCarrierMismatch,
              ),
          ],
          if (isPossiblyIncomplete(period.start, now))
            _Note(
              icon: Icons.warning_amber_rounded,
              text: l10n.cardIncomplete(kStatsRetentionDays),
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
    final message = describeFailure(failure, config, context.l10n);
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
                child: Text(context.l10n.commonOpenSettings),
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
    final l10n = context.l10n;
    final roaming = roamingChipLabel(config.roaming, l10n);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        TagChip(
          label: config.network == NetworkKind.wifi ? 'Wi-Fi' : simLabel,
          kind: ChipKind.sim,
        ),
        if (roaming != null) TagChip(label: roaming, kind: ChipKind.roaming),
        for (final chip in sourceChips(config.source, l10n))
          TagChip(
            label: chip.label,
            kind: chip.tether ? ChipKind.tether : ChipKind.neutral,
          ),
      ],
    );
  }
}
