import 'package:material_ui/material_ui.dart';

import '../data/native_api.dart';
import '../state/app_controller.dart';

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
    final result = await c.api.requestPhonePermission();
    await c.refreshPermissions();
    if (!mounted) return;
    if (!result.granted && result.permanentlyDenied) {
      setState(() => _notice = '系統不會再跳出詢問，請到 App 設定頁的「權限」手動允許「電話」。');
      await c.api.openAppSettings();
    }
  }

  Future<void> _requestShizuku() async {
    final result = await c.api.requestShizukuPermission();
    await c.refreshPermissions();
    if (!mounted) return;
    if (!result.granted && !result.canAskAgain) {
      setState(() => _notice = '你之前選了「拒絕且不再詢問」，請打開 Shizuku，到授權管理裡允許本 App。');
      await c.api.launchShizuku();
    }
  }

  Future<void> _openShizuku() async {
    final opened = await c.api.launchShizuku();
    if (!opened && mounted) {
      setState(() => _notice = '開不起來，請手動打開 Shizuku。');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.permissions;
        final theme = Theme.of(context);
        final requiredOk = p?.requiredGranted ?? false;
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.gate ? '開始之前' : '權限與 Shizuku'),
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
                          'Lowbeam 只會讀取手機系統記錄的行動網路用量，不會連上網路，也不會把資料傳到任何地方。'
                          '下面兩項是必要的。',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    _PermissionCard(
                      icon: Icons.data_usage_rounded,
                      title: '查看使用情況',
                      requiredTag: true,
                      granted: p.usageAccess,
                      description:
                          '讓 Lowbeam 讀取手機記錄的各應用流量。在系統設定的清單裡找到 Lowbeam，打開開關。',
                      actionLabel: '前往設定',
                      onAction: c.api.openUsageAccessSettings,
                    ),
                    const SizedBox(height: 12),
                    _PermissionCard(
                      icon: Icons.sim_card_outlined,
                      title: '電話',
                      requiredTag: true,
                      granted: p.phoneState,
                      description: '用來認出手機裡目前插著哪幾張 SIM。不會撥打或讀取通話。',
                      actionLabel: '允許',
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
                        onPressed: requiredOk ? c.completeOnboarding : null,
                        child: Text(requiredOk ? '開始使用' : '請先完成上面兩個必要項目'),
                      )
                    else
                      FilledButton.tonal(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: const Text('完成'),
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
    final scheme = theme.colorScheme;
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                  label: granted ? '已允許' : (requiredTag ? '必要・未允許' : '未允許'),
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
    final (String badge, String detail) = switch (status) {
      ShizukuStatus.ready => ('可以使用', 'Shizuku 運作中，已允許 Lowbeam。'),
      ShizukuStatus.noPermission => ('尚未允許', 'Shizuku 運作中，但還沒允許 Lowbeam。'),
      ShizukuStatus.notRunning => ('沒有執行', '已安裝 Shizuku，但目前沒有啟動。請打開它並依畫面指示啟動。'),
      ShizukuStatus.notInstalled => ('未安裝', '手機上找不到 Shizuku。'),
    };
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.vpn_key_outlined, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Shizuku（選用）',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                _StatusBadge(label: badge, ok: status == ShizukuStatus.ready),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '只有想「分開計算某一張 SIM」時才需要。如果你只看全部 SIM 的流量，可以不用管它；'
              '想分卡但不想用 Shizuku，也可以在設定裡手動輸入 IMSI。',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: onLearnMore,
                  child: const Text('了解 Shizuku'),
                ),
                if (status == ShizukuStatus.notRunning)
                  FilledButton.tonal(
                    onPressed: onOpen,
                    child: const Text('打開 Shizuku'),
                  ),
                if (status == ShizukuStatus.noPermission)
                  FilledButton(onPressed: onAuthorize, child: const Text('允許')),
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
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ok ? scheme.primaryContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
            size: 14,
            color: ok ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: ok ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
