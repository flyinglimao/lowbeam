import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/native_api.dart';
import '../logic/format.dart';
import '../logic/imsi.dart';
import '../logic/time_zone.dart';
import '../logic/period_calculator.dart';
import '../models/watch_config.dart';
import '../state/app_controller.dart';
import 'app_picker_page.dart';
import 'saved_sim_dialog.dart';
import 'theme.dart';
import 'permission_page.dart';
import 'widgets/stats_info.dart';

const String _addSimToken = '__add_sim__';

/// 新增／編輯一組觀察設定。[initial] 為 null 時是新增。
class ConfigEditPage extends StatefulWidget {
  const ConfigEditPage({super.key, required this.controller, this.initial});

  final AppController controller;
  final WatchConfig? initial;

  @override
  State<ConfigEditPage> createState() => _ConfigEditPageState();
}

class _ConfigEditPageState extends State<ConfigEditPage> {
  AppController get c => widget.controller;

  final _formKey = GlobalKey<FormState>();
  late final WatchConfig _base = widget.initial ?? WatchConfig.draft();

  late final TextEditingController _name = TextEditingController(
    text: _base.name,
  );
  late final TextEditingController _billingDay;
  late final TextEditingController _recentDays;

  late PeriodType _type = _base.period.type;
  late DateTime _fixedStart;
  late DateTime _fixedEnd;
  late TimeOfDay _billingTime;

  late RoamingMode _roaming = _base.roaming;

  late SourceMode _sourceMode = _base.source.mode;
  late List<String> _packages = List.of(_base.source.packages);
  late bool _tethering = _base.source.tethering;
  late bool _removed = _base.source.removed;

  late String? _simKey = _base.sim.specific ? _base.sim.key : null;
  late String? _simLabel = _base.sim.label;
  late String? _savedId = _base.sim.savedId;

  /// 這組設定的時區（固定 UTC 偏移，分鐘）；null = 裝置時區。
  late int? _zoneMinutes = _base.utcOffsetMinutes;

  Duration? get _offset =>
      _zoneMinutes == null ? null : Duration(minutes: _zoneMinutes!);

  List<SimInfo>? _sims;
  bool _simsFailed = false;

  @override
  void initState() {
    super.initState();
    final now = c.now();
    final spec = _base.period;
    // 各種期間類型的預設值；編輯既有設定時用既有的值。
    // 固定區間在畫面上用「選定時區的牆上時間」編輯。
    final wallNow = toZoneWall(now, _offset);
    _fixedStart = spec is FixedPeriod
        ? toZoneWall(spec.start, _offset)
        : DateTime(wallNow.year, wallNow.month, 1);
    _fixedEnd = spec is FixedPeriod
        ? toZoneWall(spec.end, _offset)
        : DateTime(
            wallNow.year,
            wallNow.month,
            wallNow.day,
            wallNow.hour,
            wallNow.minute,
          );
    final billing = spec is BillingPeriod
        ? spec
        : const BillingPeriod(day: 1, hour: 0, minute: 0);
    _billingDay = TextEditingController(text: '${billing.day}');
    _billingTime = TimeOfDay(hour: billing.hour, minute: billing.minute);
    _recentDays = TextEditingController(
      text: '${spec is RecentPeriod ? spec.days : 30}',
    );
    _loadSims();
  }

  @override
  void dispose() {
    _name.dispose();
    _billingDay.dispose();
    _recentDays.dispose();
    super.dispose();
  }

  Future<void> _loadSims() async {
    await c.refreshPermissions();
    try {
      final sims = c.permissions?.phoneState == true
          ? await c.api.listSims()
          : <SimInfo>[];
      if (mounted) setState(() => _sims = sims);
    } catch (_) {
      if (mounted) setState(() => _simsFailed = true);
    }
  }

  // --- 由畫面狀態組出設定 -------------------------------------------------

  int? get _dayValue => int.tryParse(_billingDay.text.trim());
  int? get _daysValue => int.tryParse(_recentDays.text.trim());

  /// 目前輸入對應的期間；輸入不合法時回傳 null。
  PeriodSpec? _period() {
    switch (_type) {
      case PeriodType.fixed:
        return _fixedEnd.isAfter(_fixedStart)
            ? FixedPeriod(
                start: fromZoneWall(_fixedStart, _offset),
                end: fromZoneWall(_fixedEnd, _offset),
              )
            : null;
      case PeriodType.billing:
        final day = _dayValue;
        if (day == null || day < 1 || day > 31) return null;
        return BillingPeriod(
          day: day,
          hour: _billingTime.hour,
          minute: _billingTime.minute,
        );
      case PeriodType.recent:
        final days = _daysValue;
        if (days == null || days < 1 || days > 3650) return null;
        return RecentPeriod(days: days);
    }
  }

  SourceSpec _source() => SourceSpec(
    mode: _sourceMode,
    packages: _sourceMode == SourceMode.apps ? _packages : const [],
    tethering: _sourceMode == SourceMode.apps && _tethering,
    removed: _sourceMode == SourceMode.apps && _removed,
  );

  SimSelection _sim() {
    if (_simKey == null) return const SimSelection.all();
    if (_savedId != null) {
      return SimSelection.specific(
        key: 'saved:$_savedId',
        label: _simLabel ?? 'SIM',
        savedId: _savedId,
      );
    }
    return SimSelection.specific(key: _simKey!, label: _simLabel ?? 'SIM');
  }

  void _selectSaved(SavedSim sim) => setState(() {
    _simKey = 'saved:${sim.id}';
    _savedId = sim.id;
    _simLabel = sim.name;
  });

  Future<void> _addSim() async {
    final result = await showSavedSimDialog(context, c);
    final sim = result?.sim;
    if (sim == null || !mounted) return;
    _selectSaved(sim);
  }

  Future<void> _editSim(SavedSim sim) async {
    final result = await showSavedSimDialog(context, c, existing: sim);
    if (result == null || !mounted) return;
    setState(() {
      if (_savedId != sim.id) return;
      if (result.deleted) {
        _simKey = null;
        _savedId = null;
        _simLabel = null;
      } else if (result.sim != null) {
        _simLabel = result.sim!.name;
      }
    });
  }

  WatchConfig? _build() {
    final period = _period();
    if (period == null) return null;
    return _base.copyWith(
      name: _name.text.trim(),
      period: period,
      roaming: _roaming,
      source: _source(),
      sim: _sim(),
      utcOffsetMinutes: _zoneMinutes,
      useDeviceZone: _zoneMinutes == null,
    );
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_formKey.currentState!.validate()) return;
    final config = _build();
    if (config == null) {
      messenger.showSnackBar(const SnackBar(content: Text('期間的設定有誤，請檢查')));
      return;
    }
    if (_sourceMode == SourceMode.apps && config.source.isAppsSelectionEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('請至少選擇一個應用或特殊項目')));
      return;
    }
    await c.upsert(config);
    if (mounted) Navigator.of(context).pop();
  }

  // --- 日期時間選擇 -------------------------------------------------------

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickStart() async {
    final v = await _pickDateTime(_fixedStart);
    if (v != null) setState(() => _fixedStart = v);
  }

  Future<void> _pickEnd() async {
    final v = await _pickDateTime(_fixedEnd);
    if (v != null) setState(() => _fixedEnd = v);
  }

  Future<void> _pickBillingTime() async {
    final v = await showTimePicker(context: context, initialTime: _billingTime);
    if (v != null) setState(() => _billingTime = v);
  }

  // --- 選擇應用 -----------------------------------------------------------

  Future<void> _pickApps() async {
    final now = c.now();
    final period = resolvePeriod(
      _period() ?? const RecentPeriod(days: 30),
      now,
      zoneOffset: _offset,
    );
    final draft = _build() ?? _base;
    final result = await Navigator.of(context).push<AppSelection>(
      MaterialPageRoute(
        builder: (_) => AppPickerPage(
          controller: c,
          period: period,
          zoneOffset: _offset,
          roaming: _roaming,
          sim: _sim(),
          config: draft,
          initial: SourceSpec(
            mode: SourceMode.apps,
            packages: _packages,
            tethering: _tethering,
            removed: _removed,
          ),
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _packages = result.packages;
        _tethering = result.tethering;
        _removed = result.removed;
      });
    }
  }

  void _openPermissions() {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => PermissionPage(controller: c, gate: false),
          ),
        )
        .then((_) => _loadSims());
  }

  // --- 畫面 ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isNew = widget.initial == null;
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? '新增設定' : '編輯設定')),
      // 自己處理鍵盤高度：內容區底部讓出鍵盤的空間，儲存按鈕固定在最下方，
      // 鍵盤彈出時按鈕會被推到鍵盤上方，不會被蓋住。
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: '名稱',
                        hintText: '例如：本月帳單、旅遊漫遊',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.done,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? '請輸入名稱' : null,
                    ),
                    const _SectionTitle('期間'),
                    _periodSection(context),
                    const _SectionTitle('漫遊'),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<RoamingMode>(
                        showSelectedIcon: false,
                        segments: [
                          for (final m in RoamingMode.values)
                            ButtonSegment(value: m, label: Text(m.label)),
                        ],
                        selected: {_roaming},
                        onSelectionChanged: (s) =>
                            setState(() => _roaming = s.first),
                      ),
                    ),
                    const _SectionTitle('流量來源'),
                    _sourceSection(context),
                    const _SectionTitle('SIM'),
                    _simSection(context),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              bottom: MediaQuery.viewInsetsOf(context).bottom == 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _save,
                    child: const Text('儲存'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 時區：預設跟著手機；用國外門號漫遊時，可以改成該門號所在地的時區。
  Widget _zonePicker(BuildContext context) {
    final theme = Theme.of(context);
    final deviceMinutes = deviceOffsetMinutes(c.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int>(
          key: const ValueKey('zone'),
          initialValue: _zoneMinutes ?? kDeviceZoneChoice,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: '時區',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          items: [
            DropdownMenuItem(
              value: kDeviceZoneChoice,
              child: Text('裝置時區（目前 ${offsetLabel(deviceMinutes)}）'),
            ),
            for (final m in kOffsetChoicesMinutes)
              DropdownMenuItem(value: m, child: Text(zoneChoiceLabel(m))),
          ],
          onChanged: (v) => setState(
            () =>
                _zoneMinutes = (v == null || v == kDeviceZoneChoice) ? null : v,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4),
          child: Text(
            '帳單週期的重置時間與固定區間的時間，都依這個時區計算。'
            '不含夏令時間，實施夏令時間的地區請依目前的偏移選擇。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _periodSection(BuildContext context) {
    final theme = Theme.of(context);
    final now = c.now();
    final period = _period();
    final resolved = period == null
        ? null
        : resolvePeriod(period, now, zoneOffset: _offset);
    final wallNow = toZoneWall(now, _offset);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<PeriodType>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: PeriodType.fixed, label: Text('固定區間')),
              ButtonSegment(value: PeriodType.billing, label: Text('帳單週期')),
              ButtonSegment(value: PeriodType.recent, label: Text('最近 N 天')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
        ),
        const SizedBox(height: 12),
        _zonePicker(context),
        const SizedBox(height: 12),
        switch (_type) {
          PeriodType.fixed => Column(
            children: [
              _DateTimeTile(label: '開始', value: _fixedStart, onTap: _pickStart),
              _DateTimeTile(label: '結束', value: _fixedEnd, onTap: _pickEnd),
              if (!_fixedEnd.isAfter(_fixedStart))
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 4),
                    child: Text(
                      '結束時間必須晚於開始時間',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          PeriodType.billing => Column(
            children: [
              Row(
                children: [
                  const Text('每月第'),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 72,
                    child: TextFormField(
                      controller: _billingDay,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        return (n == null || n < 1 || n > 31) ? '1–31' : null;
                      },
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('日重置'),
                ],
              ),
              _TimeTile(
                label: '重置時間',
                value: _billingTime,
                onTap: _pickBillingTime,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '大於當月天數時用月底（例如設 31 日，2 月會在 28 或 29 日重置）。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          PeriodType.recent => Row(
            children: [
              const Text('最近'),
              const SizedBox(width: 12),
              SizedBox(
                width: 96,
                child: TextFormField(
                  controller: _recentDays,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    return (n == null || n < 1 || n > 3650) ? '1–3650' : null;
                  },
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              const Text('天（從現在往回推）'),
            ],
          ),
        },
        const SizedBox(height: 12),
        if (resolved != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '目前會查詢：'
                  '${formatMonthDayTime(toZoneWall(resolved.start, _offset), wallNow)} – '
                  '${formatMonthDayTime(toZoneWall(resolved.effectiveEnd(now), _offset), wallNow)}'
                  '${_zoneMinutes == null ? '' : '（${offsetLabel(_zoneMinutes!)}）'}',
                  style: theme.textTheme.bodyMedium,
                ),
                if (isPossiblyIncomplete(resolved.start, now)) ...[
                  const SizedBox(height: 4),
                  Text(
                    '開始時間早於 $kStatsRetentionDays 天前，資料可能不完整。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: LowbeamColors.of(context).warning,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  kGranularityNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _sourceSection(BuildContext context) {
    final parts = appSelectionParts(_source());
    return Column(
      children: [
        RadioGroup<SourceMode>(
          groupValue: _sourceMode,
          onChanged: (v) {
            if (v == null) return;
            setState(() => _sourceMode = v);
          },
          child: Column(
            children: [
              for (final mode in SourceMode.values)
                RadioListTile<SourceMode>(
                  value: mode,
                  title: Text(mode.label),
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
        if (_sourceMode == SourceMode.apps)
          Card.outlined(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.apps_rounded),
              title: Text(
                _packages.isEmpty && !_tethering && !_removed
                    ? '尚未選擇應用'
                    : '已選 ${_packages.length} 個應用',
              ),
              subtitle: parts.length > (_packages.isEmpty ? 0 : 1)
                  ? Text(
                      '另含：${[if (_tethering) '熱點分享', if (_removed) '已移除的應用'].join('、')}',
                    )
                  : null,
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _pickApps,
            ),
          ),
      ],
    );
  }

  Widget _simSection(BuildContext context) {
    final theme = Theme.of(context);
    final permissions = c.permissions;
    final shizukuReady = permissions?.shizukuReady ?? false;
    final sims = _sims;
    final activeKeys = {
      for (final s in sims ?? const <SimInfo>[])
        if (s.key != null) s.key!,
    };
    final shizukuKeyMissing =
        _simKey != null && _savedId == null && !activeKeys.contains(_simKey);
    final savedGone = _savedId != null && c.savedSimById(_savedId!) == null;

    final options = <Widget>[
      const RadioListTile<String>(
        value: '',
        title: Text('全部 SIM'),
        contentPadding: EdgeInsets.zero,
      ),
      for (final sim in sims ?? const <SimInfo>[])
        RadioListTile<String>(
          value: sim.key ?? 'unavailable-${sim.subscriptionId}',
          enabled: shizukuReady && sim.key != null,
          contentPadding: EdgeInsets.zero,
          title: Text(sim.label),
          subtitle: Text(
            !shizukuReady
                ? '需要 Shizuku'
                : sim.key == null
                ? '讀不到這張卡的識別碼：${sim.keyError ?? '原因不明'}'
                : '只計算這張卡的流量',
          ),
        ),
      if (shizukuKeyMissing)
        RadioListTile<String>(
          value: _simKey!,
          contentPadding: EdgeInsets.zero,
          title: Text(_simLabel ?? 'SIM'),
          subtitle: Text(sims == null ? '讀取中…' : '目前沒有偵測到這張卡'),
        ),
      // 已儲存的 SIM：輸入一次，所有設定都能選。
      for (final saved in c.savedSims)
        RadioListTile<String>(
          value: 'saved:${saved.id}',
          contentPadding: EdgeInsets.zero,
          title: Text(saved.name),
          subtitle: Text('${imsiLabel(saved.imsi)} · 不需要 Shizuku'),
          secondary: IconButton(
            tooltip: '修改或刪除這張 SIM',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editSim(saved),
          ),
        ),
      if (savedGone)
        RadioListTile<String>(
          value: _simKey!,
          contentPadding: EdgeInsets.zero,
          title: Text('${_simLabel ?? 'SIM'}（已刪除）'),
          subtitle: const Text('這張 SIM 已經從清單刪除，請改選別張'),
        ),
      const RadioListTile<String>(
        value: _addSimToken,
        contentPadding: EdgeInsets.zero,
        title: Text('新增 SIM（手動輸入 IMSI）'),
        subtitle: Text('輸入一次，之後所有設定都能直接選'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RadioGroup<String>(
          groupValue: _simKey ?? '',
          onChanged: (v) {
            if (v == null) return;
            if (v == _addSimToken) {
              _addSim();
              return;
            }
            if (v.startsWith('saved:')) {
              final sim = c.savedSimById(v.substring('saved:'.length));
              if (sim != null) _selectSaved(sim);
              return;
            }
            setState(() {
              _savedId = null;
              if (v.isEmpty) {
                _simKey = null;
                _simLabel = null;
                return;
              }
              final match = (sims ?? const <SimInfo>[])
                  .where((s) => s.key == v)
                  .firstOrNull;
              _simKey = v;
              if (match != null) _simLabel = match.label;
            });
          },
          child: Column(children: options),
        ),
        if (_simsFailed) Text('讀取 SIM 清單失敗。', style: theme.textTheme.bodySmall),
        if (permissions != null && !permissions.phoneState)
          _SimNote(
            icon: Icons.sim_card_alert_outlined,
            text: '還沒有允許「電話」權限，看不到目前插著的 SIM。',
            action: '前往設定',
            onAction: _openPermissions,
          )
        else if (!shizukuReady)
          _SimNote(
            icon: Icons.vpn_key_outlined,
            text:
                '指定單一張 SIM 需要 Shizuku：Android 不讓一般 App 讀取 SIM 的識別資料，'
                '要透過 Shizuku 取得。${_shizukuHint(permissions?.shizuku)}'
                '也可以改用「新增 SIM（手動輸入 IMSI）」，輸入一次就好。',
            action: '查看 Shizuku 狀態',
            onAction: _openPermissions,
          ),
      ],
    );
  }

  String _shizukuHint(ShizukuStatus? status) => switch (status) {
    ShizukuStatus.notInstalled => '目前手機上沒有安裝。',
    ShizukuStatus.notRunning => '目前已安裝但沒有執行。',
    ShizukuStatus.noPermission => '目前還沒允許本 App。',
    _ => '',
  };
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}

class _DateTimeTile extends StatelessWidget {
  const _DateTimeTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.event_rounded),
    title: Text(label),
    trailing: Text(
      formatFullDateTime(value),
      style: Theme.of(context).textTheme.bodyLarge,
    ),
    onTap: onTap,
  );
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final TimeOfDay value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text =
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.schedule_rounded),
      title: Text(label),
      trailing: Text(text, style: Theme.of(context).textTheme.bodyLarge),
      onTap: onTap,
    );
  }
}

class _SimNote extends StatelessWidget {
  const _SimNote({
    required this.icon,
    required this.text,
    required this.action,
    required this.onAction,
  });

  final IconData icon;
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: onAction, child: Text(action)),
          ),
        ],
      ),
    );
  }
}
