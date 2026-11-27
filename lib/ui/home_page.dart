import 'package:material_ui/material_ui.dart';

import '../logic/format.dart';
import '../models/watch_config.dart';
import '../state/app_controller.dart';
import 'config_edit_page.dart';
import 'permission_page.dart';
import 'widgets/stats_info.dart';
import 'widgets/usage_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});

  final AppController controller;

  void _openEditor(BuildContext context, WatchConfig? config) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConfigEditPage(controller: controller, initial: config),
      ),
    );
  }

  void _openPermissions(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PermissionPage(controller: controller, gate: false),
      ),
    );
  }

  Future<void> _showActions(BuildContext context, WatchConfig config) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(config.name.isEmpty ? '未命名' : config.name),
              subtitle: const Text('要對這組設定做什麼？'),
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text('複製'),
              onTap: () => Navigator.pop(context, 'copy'),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                '刪除',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    switch (action) {
      case 'copy':
        await controller.duplicate(config.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('已複製')));
        }
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('刪除這組設定？'),
            content: Text(
              '「${config.name.isEmpty ? '未命名' : config.name}」會被刪除，無法復原。',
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
        if (ok == true) await controller.remove(config.id);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final configs = controller.configs;
        final updated = controller.lastUpdated;
        final now = controller.now();
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Lowbeam'),
                Text(
                  updated == null
                      ? '尚未更新'
                      : '最後更新 ${formatClockWithSeconds(updated)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: [
              if (controller.refreshing)
                const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                IconButton(
                  tooltip: '重新整理',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: controller.refresh,
                ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'info') showStatsInfoDialog(context);
                  if (value == 'unit') {
                    showUnitBaseDialog(
                      context,
                      controller.unitBase,
                      controller.setUnitBase,
                    );
                  }
                  if (value == 'permissions') _openPermissions(context);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'info', child: Text('關於這些數字')),
                  PopupMenuItem(value: 'unit', child: Text('流量單位')),
                  PopupMenuItem(
                    value: 'permissions',
                    child: Text('權限與 Shizuku'),
                  ),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: controller.refresh,
            child: configs.isEmpty
                ? _EmptyState(onAdd: () => _openEditor(context, null))
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      96 + MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: configs.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == configs.length) return const _Footnote();
                      final config = configs[index];
                      return UsageCard(
                        key: ValueKey(config.id),
                        state: controller.cardFor(config),
                        now: now,
                        simLabel: controller.simLabel(config.sim),
                        unitBase: controller.unitBase,
                        onTap: () => _openEditor(context, config),
                        onLongPress: () => _showActions(context, config),
                        onFixPermissions: () => _openPermissions(context),
                      );
                    },
                  ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEditor(context, null),
            icon: const Icon(Icons.add_rounded),
            label: const Text('新增設定'),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // 放在可捲動的容器裡，空清單時也能下拉重新整理。
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.network_cell_rounded,
                  size: 64,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text('還沒有觀察設定', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  '一組設定就是一個「期間 + 條件」，例如「每月 1 日重置的全部流量」。',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('新增設定'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Footnote extends StatelessWidget {
  const _Footnote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        '只統計行動網路，不含 Wi-Fi。系統約每 2 小時記錄一次，區間邊緣的數字可能偏多。',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
