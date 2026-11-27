import 'package:material_ui/material_ui.dart';

import '../data/native_api.dart';
import '../l10n/l10n.dart';
import '../logic/format.dart';
import '../logic/period_calculator.dart';
import '../models/watch_config.dart';
import '../state/app_controller.dart';
import 'messages.dart';
import 'widgets/app_icon.dart';

/// 選擇應用畫面的結果。
class AppSelection {
  const AppSelection({
    required this.packages,
    required this.tethering,
    required this.removed,
  });

  final List<String> packages;
  final bool tethering;
  final bool removed;
}

class AppPickerPage extends StatefulWidget {
  const AppPickerPage({
    super.key,
    required this.controller,
    required this.period,
    this.zoneOffset,
    required this.network,
    required this.roaming,
    required this.sim,
    required this.config,
    required this.initial,
  });

  final AppController controller;

  /// 顯示用量所用的期間、漫遊與 SIM（來自正在編輯的設定，不套用來源篩選）。
  final ResolvedPeriod period;

  /// 顯示日期用的時區（null = 裝置時區）。
  final Duration? zoneOffset;
  final NetworkKind network;
  final RoamingMode roaming;
  final SimSelection sim;

  /// 正在編輯的設定（用來產生錯誤說明文字）。
  final WatchConfig config;

  final SourceSpec initial;

  @override
  State<AppPickerPage> createState() => _AppPickerPageState();
}

class _AppPickerPageState extends State<AppPickerPage> {
  late final AppIconCache _icons = AppIconCache(widget.controller.api);
  final TextEditingController _search = TextEditingController();

  late final Set<String> _selected = widget.initial.packages.toSet();
  late bool _tethering = widget.initial.tethering;
  late bool _removed = widget.initial.removed;

  AppUsageResult? _result;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final now = widget.controller.now();
    try {
      final result = await widget.controller.api.queryUsageByApp(
        start: widget.period.start,
        end: widget.period.effectiveEnd(now),
        network: widget.network,
        roaming: widget.roaming,
        // 參照的已儲存 SIM 被刪掉時不能退回「全部 SIM」：交給原生回報錯誤，應用清單仍然會列出。
        sim:
            widget.controller.resolveSim(widget.sim) ??
            const SimSelection.specific(key: 'deleted', label: 'SIM'),
      );
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  List<AppUsageEntry> _visibleApps(AppUsageResult result) {
    final q = _search.text.trim().toLowerCase();
    final list = result.apps.where((a) {
      if (q.isEmpty) return true;
      return a.label.toLowerCase().contains(q) ||
          a.packages.any((p) => p.packageName.toLowerCase().contains(q));
    }).toList();
    list.sort((a, b) {
      final byUsage = b.traffic.total.compareTo(a.traffic.total);
      return byUsage != 0
          ? byUsage
          : a.label.toLowerCase().compareTo(b.label.toLowerCase());
    });
    return list;
  }

  bool _isChecked(AppUsageEntry e) =>
      e.packages.any((p) => _selected.contains(p.packageName));

  void _toggle(AppUsageEntry e) {
    setState(() {
      if (_isChecked(e)) {
        for (final p in e.packages) {
          _selected.remove(p.packageName);
        }
      } else {
        for (final p in e.packages) {
          _selected.add(p.packageName);
        }
      }
    });
  }

  void _done() {
    Navigator.of(context).pop(
      AppSelection(
        packages: _selected.toList()..sort(),
        tethering: _tethering,
        removed: _removed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final result = _result;
    final count = _selected.length + (_tethering ? 1 : 0) + (_removed ? 1 : 0);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          count == 0 ? l10n.pickerTitle : l10n.pickerTitleCount(count),
        ),
        actions: [TextButton(onPressed: _done, child: Text(l10n.commonDone))],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchBar(
              controller: _search,
              hintText: l10n.pickerSearchHint,
              leading: const Icon(Icons.search_rounded),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (_) => setState(() {}),
              trailing: [
                if (_search.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(_search.clear),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.pickerLoadFailed('$_loadError'),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : result == null
          ? const Center(child: CircularProgressIndicator())
          : _buildList(context, theme, result),
    );
  }

  Widget _buildList(
    BuildContext context,
    ThemeData theme,
    AppUsageResult result,
  ) {
    final l10n = context.l10n;
    final apps = _visibleApps(result);
    final failure = result.failure;
    final showUsage = failure == null;
    final searching = _search.text.trim().isNotEmpty;

    String usage(Traffic t) => showUsage
        ? formatBytes(t.total, base: widget.controller.unitBase)
        : '—';

    return ListView(
      children: [
        _UsageHint(
          zoneOffset: widget.zoneOffset,
          period: widget.period,
          now: widget.controller.now(),
          failure: failure,
          config: widget.config,
        ),
        _SpecialTile(
          icon: Icons.wifi_tethering_rounded,
          title: l10n.specialTethering,
          subtitle: l10n.pickerTetheringSubtitle,
          usage: usage(result.tethering),
          value: _tethering,
          onChanged: (v) => setState(() => _tethering = v),
        ),
        _SpecialTile(
          icon: Icons.delete_sweep_outlined,
          title: l10n.specialRemoved,
          subtitle: l10n.pickerRemovedSubtitle,
          usage: usage(result.removed),
          value: _removed,
          onChanged: (v) => setState(() => _removed = v),
        ),
        const Divider(height: 1),
        if (apps.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Text(
                searching ? l10n.pickerNoMatch : l10n.pickerNoApps,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        for (final app in apps)
          ListTile(
            key: ValueKey(app.uid),
            leading: AppIcon(
              cache: _icons,
              packageName: app.packages.first.packageName,
            ),
            title: Text(
              app.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              app.packages.length > 1
                  ? l10n.pickerSharedUid(app.packageNames)
                  : app.packages.first.packageName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(usage(app.traffic), style: theme.textTheme.bodyMedium),
                Checkbox(
                  value: _isChecked(app),
                  onChanged: (_) => _toggle(app),
                ),
              ],
            ),
            onTap: () => _toggle(app),
          ),
        SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
      ],
    );
  }
}

class _UsageHint extends StatelessWidget {
  const _UsageHint({
    required this.zoneOffset,
    required this.period,
    required this.now,
    required this.failure,
    required this.config,
  });

  final Duration? zoneOffset;
  final ResolvedPeriod period;
  final DateTime now;
  final UsageFailure? failure;
  final WatchConfig config;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final scheme = theme.colorScheme;
    final failure = this.failure;
    final String text;
    if (failure == null) {
      text = l10n.pickerUsageHint(
        describeRange(period, now, l10n, zoneOffset: zoneOffset),
      );
    } else {
      final message = describeFailure(failure, config, l10n);
      text = l10n.failTitleBody(message.body, message.title);
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: failure == null
            ? scheme.surfaceContainerHigh
            : scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: failure == null
              ? scheme.onSurfaceVariant
              : scheme.onErrorContainer,
        ),
      ),
    );
  }
}

class _SpecialTile extends StatelessWidget {
  const _SpecialTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.usage,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String usage;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: SizedBox(
        width: 40,
        height: 40,
        child: Icon(icon, color: theme.colorScheme.primary),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(usage, style: theme.textTheme.bodyMedium),
          Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
        ],
      ),
      onTap: () => onChanged(!value),
    );
  }
}
