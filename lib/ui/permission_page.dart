import 'package:material_ui/material_ui.dart';

import '../data/native_api.dart';
import '../l10n/l10n.dart';
import '../state/app_controller.dart';
import 'config_edit_page.dart';
import 'theme.dart';

const String _shizukuSite = 'https://shizuku.rikka.app/';

/// 權限引導。[gate] 為 true 時是第一次打開／缺少必要權限的全螢幕引導；
/// 否則是從主畫面進來查看狀態。
class PermissionPage extends StatefulWidget {
  const PermissionPage({
    super.key,
    required this.controller,
    required this.gate,
  });

  final AppController controller;
  final bool gate;

  @override
  State<PermissionPage> createState() => _PermissionPageState();
}

class _PermissionPageState extends State<PermissionPage>
    with WidgetsBindingObserver {
  AppController get c => widget.controller;

  String? _notice;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    c.refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 從系統設定或 Shizuku 回來後更新狀態。
    if (state == AppLifecycleState.resumed) c.refreshPermissions();
  }

  Future<void> _requestPhone() async {
    final l10n = context.l10n;
    final result = await c.api.requestPhonePermission();
    await c.refreshPermissions();
    if (!mounted) return;
    if (!result.granted && result.permanentlyDenied) {
      setState(() => _notice = l10n.permNoticePhoneDenied);
      await c.api.openAppSettings();
    }
  }

  Future<void> _requestShizuku() async {
    final l10n = context.l10n;
    final result = await c.api.requestShizukuPermission();
    await c.refreshPermissions();
    if (!mounted) return;
    if (!result.granted && !result.canAskAgain) {
      setState(() => _notice = l10n.permNoticeShizukuDenied);
      await c.api.launchShizuku();
    }
  }

  /// 完成權限引導。第一次使用且還沒有任何設定時，接著建立第一組觀察；
  /// 按返回就是略過，之後不會再自動打開。
  void _start() {
    final createFirst =
        !c.onboarded && c.configs.isEmpty && c.pendingLink == null;
    final navigator = Navigator.of(context);
    c.completeOnboarding();
    if (createFirst) {
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => ConfigEditPage(controller: c)),
      );
    }
  }

  Future<void> _openShizuku() async {
    final l10n = context.l10n;
    final opened = await c.api.launchShizuku();
    if (!opened && mounted) {
      setState(() => _notice = l10n.permNoticeShizukuOpenFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.permissions;
        final l10n = context.l10n;
        final theme = Theme.of(context);
        final requiredOk = p?.requiredGranted ?? false;
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.gate ? l10n.permTitleGate : l10n.permTitle),
            automaticallyImplyLeading: !widget.gate,
          ),
          body: p == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    if (widget.gate)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          l10n.permIntro,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    _PermissionCard(
                      icon: Icons.data_usage_rounded,
                      title: l10n.permUsageTitle,
                      requiredTag: true,
                      granted: p.usageAccess,
                      description: l10n.permUsageDesc,
                      actionLabel: l10n.commonOpenSettings,
                      onAction: c.api.openUsageAccessSettings,
                    ),
                    const SizedBox(height: 12),
                    _PermissionCard(
                      icon: Icons.sim_card_outlined,
                      title: l10n.permPhoneTitle,
                      requiredTag: true,
                      granted: p.phoneState,
                      description: l10n.permPhoneDesc,
                      actionLabel: l10n.commonAllow,
                      onAction: _requestPhone,
                    ),
                    const SizedBox(height: 12),
                    _ShizukuCard(
                      status: p.shizuku,
                      onAuthorize: _requestShizuku,
                      onOpen: _openShizuku,
                      onLearnMore: () => c.api.openUrl(_shizukuSite),
                    ),
                    if (_notice != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _notice!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (widget.gate)
                      FilledButton(
                        onPressed: requiredOk ? _start : null,
                        child: Text(
                          requiredOk ? l10n.permStart : l10n.permFinishRequired,
                        ),
                      )
                    else
                      FilledButton.tonal(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(l10n.commonDone),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.granted,
    required this.description,
    required this.actionLabel,
    required this.onAction,
    this.requiredTag = false,
  });

  final IconData icon;
  final String title;
  final bool requiredTag;
  final bool granted;
  final String description;
  final String actionLabel;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    return SurfaceCard(
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                _StatusBadge(
                  label: granted
                      ? l10n.permBadgeGranted
                      : (requiredTag
                            ? l10n.permBadgeRequiredMissing
                            : l10n.permBadgeMissing),
                  ok: granted,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(description, style: theme.textTheme.bodyMedium),
            if (!granted) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: onAction,
                  child: Text(actionLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShizukuCard extends StatelessWidget {
  const _ShizukuCard({
    required this.status,
    required this.onAuthorize,
    required this.onOpen,
    required this.onLearnMore,
  });

  final ShizukuStatus status;
  final Future<void> Function() onAuthorize;
  final Future<void> Function() onOpen;
  final Future<void> Function() onLearnMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final (String badge, String? detail) = switch (status) {
      ShizukuStatus.ready => (l10n.permShizukuReadyBadge, null),
      ShizukuStatus.noPermission => (l10n.permShizukuNoPermBadge, null),
      ShizukuStatus.notRunning => (
        l10n.permShizukuNotRunningBadge,
        l10n.permShizukuNotRunningDetail,
      ),
      ShizukuStatus.notInstalled => (l10n.permShizukuNotInstalledBadge, null),
    };
    return SurfaceCard(
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.vpn_key_outlined, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.permShizukuTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                _StatusBadge(label: badge, ok: status == ShizukuStatus.ready),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.permShizukuIntro, style: theme.textTheme.bodyMedium),
            if (detail != null) ...[
              const SizedBox(height: 4),
              Text(
                detail,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: onLearnMore,
                  child: Text(l10n.permShizukuLearnMore),
                ),
                if (status == ShizukuStatus.notRunning)
                  FilledButton.tonal(
                    onPressed: onOpen,
                    child: Text(l10n.permShizukuOpen),
                  ),
                if (status == ShizukuStatus.noPermission)
                  FilledButton(
                    onPressed: onAuthorize,
                    child: Text(l10n.commonAllow),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final colors = LowbeamColors.of(context);
    final bg = ok ? colors.successBg : colors.neutralBg;
    final fg = ok ? colors.success : colors.neutralFg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
