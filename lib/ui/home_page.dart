import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../logic/format.dart';
import '../logic/plan_link.dart';
import '../models/watch_config.dart';
import '../state/app_controller.dart';
import 'about_page.dart';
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

  void _openAbout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AboutPage(controller: controller),
      ),
    );
  }

  Future<void> _showActions(BuildContext context, WatchConfig config) async {
    final l10n = context.l10n;
    final displayName = config.name.isEmpty ? l10n.commonUnnamed : config.name;
    final link = buildPlanLink(config, controller.now());
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(displayName)),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: Text(l10n.homeDuplicate),
              onTap: () => Navigator.pop(context, 'copy'),
            ),
            if (link != null)
              ListTile(
                leading: const Icon(Icons.link_rounded),
                title: Text(l10n.homeShare),
                onTap: () => Navigator.pop(context, 'share'),
              ),
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                l10n.commonDelete,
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
      case 'share':
        await Clipboard.setData(ClipboardData(text: link!));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                planLinkDropsConditions(config)
                    ? l10n.shareCopiedPartial
                    : l10n.shareCopied,
              ),
            ),
          );
        }
      case 'copy':
        await controller.duplicate(
          config.id,
          copyName: (name) =>
              l10n.homeCopyName(name.isEmpty ? l10n.commonUnnamed : name),
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.homeDuplicated)));
        }
      case 'delete':
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.homeDeleteTitle),
            content: Text(l10n.homeDeleteBody(displayName)),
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
        final l10n = context.l10n;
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
                      ? l10n.homeNotUpdated
                      : l10n.homeLastUpdated(formatClockWithSeconds(updated)),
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
                  tooltip: l10n.homeRefresh,
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () => controller.refresh(),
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
                  if (value == 'language') {
                    showLanguageDialog(
                      context,
                      controller.language,
                      controller.setLanguage,
                    );
                  }
                  if (value == 'permissions') _openPermissions(context);
                  if (value == 'about') _openAbout(context);
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'info',
                    child: Text(l10n.homeMenuStatsInfo),
                  ),
                  PopupMenuItem(value: 'unit', child: Text(l10n.homeMenuUnit)),
                  PopupMenuItem(
                    value: 'language',
                    child: Text(l10n.homeMenuLanguage),
                  ),
                  PopupMenuItem(
                    value: 'permissions',
                    child: Text(l10n.homeMenuPermissions),
                  ),
                  PopupMenuItem(
                    value: 'about',
                    child: Text(l10n.homeMenuAbout),
                  ),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => controller.refresh(),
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
                    itemCount: configs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final config = configs[index];
                      return UsageCard(
                        key: ValueKey(config.id),
                        state: controller.cardFor(config),
                        now: now,
                        simLabel: controller.simLabel(config.sim, l10n),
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
            label: Text(l10n.homeAddConfig),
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
    final l10n = context.l10n;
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
                Text(l10n.homeEmptyTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  l10n.homeEmptyBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.homeAddConfig),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
