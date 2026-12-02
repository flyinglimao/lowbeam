import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/native_api.dart';
import '../l10n/l10n.dart';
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

const String _addSimToken = '__add_sim__';

/// 新增／編輯一組觀察設定。[initial] 為 null 時是新增。
class ConfigEditPage extends StatefulWidget {
  const ConfigEditPage({
    super.key,
    required this.controller,
    this.initial,
    this.fromLink,
  });

  final AppController controller;
  final WatchConfig? initial;

  /// 分享連結帶來的設定：只是預先填好，按下儲存才會新增。
  final WatchConfig? fromLink;

  @override
  State<ConfigEditPage> createState() => _ConfigEditPageState();
}

class _ConfigEditPageState extends State<ConfigEditPage> {
  AppController get c => widget.controller;

  final _formKey = GlobalKey<FormState>();
  late final WatchConfig _base =
      widget.initial ?? widget.fromLink ?? WatchConfig.draft();

  late final TextEditingController _name = TextEditingController(
    text: _base.name,
  );
  late final TextEditingController _billingDay;
  late final TextEditingController _recentDays;
  late final TextEditingController _cycleDays;
  late final TextEditingController _quota;
  late String _quotaUnit = parseQuota(_base.quota)?.unit ?? 'GB';
  late bool _alertOn = _base.alertPercents.isNotEmpty;
  late final TextEditingController _alertPercent = TextEditingController(
    text:
        (_base.alertPercents.isEmpty
                ? const [kAlertPercentDefault]
                : _base.alertPercents)
            .join(', '),
  );
  late bool _alertPersistent = _base.alertPersistent;
  late DateTime _cycleStart;

  late PeriodType _type = _base.period.type;
  late DateTime _fixedStart;
  late DateTime _fixedEnd;
  late TimeOfDay _billingTime;

  late NetworkKind _network = _base.network;
  late RoamingMode _roaming = _base.roaming;

  late SourceMode _sourceMode = _base.source.mode;
  late List<String> _packages = List.of(_base.source.packages);
  late bool _tethering = _base.source.tethering;
  late bool _removed = _base.source.removed;

  late String? _simKey = _base.sim.specific ? _base.sim.key : null;
  late String? _simLabel = _base.sim.label;
  late String? _savedId = _base.sim.savedId;

  /// 進階區塊裡有任何非預設值時要展開，免得看不到的條件影響結果。
  late final bool _startAdvanced =
      _base.utcOffsetMinutes != null ||
      _base.roaming != RoamingMode.all ||
      _base.source.mode != SourceMode.all ||
      _base.sim.specific;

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
    final cycle = spec is CyclePeriod ? spec : null;
    _cycleDays = TextEditingController(text: '${cycle?.days ?? 1}');
    _cycleStart = cycle != null
        ? toZoneWall(cycle.start, _offset)
        : DateTime(wallNow.year, wallNow.month, wallNow.day);
    _quota = TextEditingController(text: parseQuota(_base.quota)?.amount ?? '');
    _loadSims();
  }

  @override
  void dispose() {
    _name.dispose();
    _billingDay.dispose();
    _recentDays.dispose();
    _cycleDays.dispose();
    _quota.dispose();
    _alertPercent.dispose();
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
  int? get _cycleDaysValue => int.tryParse(_cycleDays.text.trim());

  /// 有些語言的數字鍵盤用逗號當小數點。
  String get _quotaText => _quota.text.trim().replaceAll(',', '.');

  /// 目前輸入的額度；留空是 null。
  String? get _quotaValue =>
      _quotaText.isEmpty ? null : '$_quotaText$_quotaUnit';

  /// 目前輸入的提醒門檻（由小到大）。沒有輸入、有不是整數或超出範圍的、重複以外的
  /// 數量超過 [kAlertMaxThresholds] 個，都算輸入有誤，回傳 null。
  List<int>? get _alertPercentsValue {
    final tokens = _alertPercent.text
        .split(RegExp(r'[,，、\s]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return null;
    final values = [for (final t in tokens) int.tryParse(t)];
    if (values.contains(null)) return null;
    final distinct = values.whereType<int>().toSet();
    final normalized = normalizeAlertPercents(distinct);
    return normalized.length == distinct.length ? normalized : null;
  }

  /// 提醒要有額度才有意義：沒填額度時不顯示、也不儲存。
  bool get _alertAvailable =>
      _quotaValue != null && parseQuota(_quotaValue) != null;

  /// 內建範本只填期間和額度，名稱與其他條件不動。
  void _applyTemplate(PeriodType type, {int days = 1, String quota = ''}) {
    final wall = toZoneWall(c.now(), _offset);
    setState(() {
      _type = type;
      _cycleDays.text = '$days';
      _cycleStart = DateTime(wall.year, wall.month, wall.day);
      _billingDay.text = '1';
      _billingTime = const TimeOfDay(hour: 0, minute: 0);
      _quota.text = quota;
      _quotaUnit = 'GB';
    });
  }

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
      case PeriodType.cycle:
        final days = _cycleDaysValue;
        if (days == null || days < 1 || days > 3650) return null;
        return CyclePeriod(
          days: days,
          start: fromZoneWall(_cycleStart, _offset),
        );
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
    final alertPercents = _alertOn && _alertAvailable
        ? _alertPercentsValue
        : null;
    return _base.copyWith(
      name: _name.text.trim(),
      period: period,
      network: _network,
      roaming: _roaming,
      source: _source(),
      sim: _sim(),
      utcOffsetMinutes: _zoneMinutes,
      useDeviceZone: _zoneMinutes == null,
      quota: _quotaValue,
      clearQuota: _quotaValue == null,
      alertPercents: alertPercents,
      clearAlert: alertPercents == null,
      alertPersistent: _alertPersistent,
    );
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (!_formKey.currentState!.validate()) return;
    final config = _build();
    if (config == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.editPeriodInvalid)));
      return;
    }
    if (_sourceMode == SourceMode.apps && config.source.isAppsSelectionEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.editPickAtLeastOne)));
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

  Future<void> _pickCycleStart() async {
    final v = await _pickDateTime(_cycleStart);
    if (v != null) setState(() => _cycleStart = v);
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
          network: _network,
          // Wi-Fi 沒有漫遊與 SIM 條件。
          roaming: _network == NetworkKind.wifi ? RoamingMode.all : _roaming,
          sim: _network == NetworkKind.wifi ? const SimSelection.all() : _sim(),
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
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? l10n.editTitleNew : l10n.editTitleEdit),
      ),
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
                    if (widget.fromLink != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(l10n.editFromLink),
                      )
                    else if (isNew)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Wrap(
                          spacing: 8,
                          children: [
                            ActionChip(
                              label: Text(l10n.templateDaily),
                              onPressed: () =>
                                  _applyTemplate(PeriodType.cycle, quota: '1'),
                            ),
                            ActionChip(
                              label: Text(l10n.templateWeekly),
                              onPressed: () =>
                                  _applyTemplate(PeriodType.cycle, days: 7),
                            ),
                            ActionChip(
                              label: Text(l10n.templateMonthly),
                              onPressed: () =>
                                  _applyTemplate(PeriodType.billing),
                            ),
                          ],
                        ),
                      ),
                    TextFormField(
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: l10n.editNameLabel,
                        hintText: l10n.editNameHint,
                        border: const OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.done,
                    ),
                    _SectionTitle(l10n.editSectionPeriod),
                    _periodSection(context),
                    _SectionTitle(l10n.editSectionNetwork),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<NetworkKind>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: NetworkKind.mobile,
                            label: Text(l10n.networkMobile),
                          ),
                          ButtonSegment(
                            value: NetworkKind.wifi,
                            label: Text(l10n.networkWifi),
                          ),
                        ],
                        selected: {_network},
                        onSelectionChanged: (s) =>
                            setState(() => _network = s.first),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _quotaField(context),
                    if (_alertAvailable) _alertSection(context),
                    const SizedBox(height: 16),
                    ExpansionTile(
                      title: Text(l10n.editAdvanced),
                      initiallyExpanded: _startAdvanced,
                      maintainState: true,
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(top: 8),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      shape: const Border(),
                      collapsedShape: const Border(),
                      children: [
                        _zonePicker(context),
                        if (_network == NetworkKind.mobile) ...[
                          _SectionTitle(l10n.editSectionRoaming),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<RoamingMode>(
                              showSelectedIcon: false,
                              segments: [
                                for (final m in RoamingMode.values)
                                  ButtonSegment(
                                    value: m,
                                    label: Text(roamingLabel(m, l10n)),
                                  ),
                              ],
                              selected: {_roaming},
                              onSelectionChanged: (s) =>
                                  setState(() => _roaming = s.first),
                            ),
                          ),
                        ],
                        _SectionTitle(l10n.editSectionSource),
                        _sourceSection(context),
                        if (_network == NetworkKind.mobile) ...[
                          _SectionTitle(l10n.editSectionSim),
                          _simSection(context),
                        ],
                      ],
                    ),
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
                    child: Text(l10n.editSave),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quotaField(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormField(
            key: const ValueKey('quota'),
            controller: _quota,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.editQuota,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            // 額度有沒有填，決定下面的提醒選項要不要出現。
            onChanged: (_) => setState(() {}),
            validator: (_) =>
                _quotaValue == null || parseQuota(_quotaValue) != null
                ? null
                : l10n.editQuotaInvalid,
          ),
        ),
        const SizedBox(width: 12),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 'MB', label: Text('MB')),
            ButtonSegment(value: 'GB', label: Text('GB')),
          ],
          selected: {_quotaUnit},
          onSelectionChanged: (s) => setState(() => _quotaUnit = s.first),
        ),
      ],
    );
  }

  /// 額度提醒：開關、門檻（%）、是否做成消不掉的通知。
  Widget _alertSection(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const ValueKey('alertSwitch'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.editAlert),
          subtitle: Text(l10n.editAlertHint),
          value: _alertOn,
          onChanged: _setAlert,
        ),
        if (_alertOn) ...[
          const SizedBox(height: 4),
          TextFormField(
            key: const ValueKey('alertPercent'),
            controller: _alertPercent,
            // 數字鍵盤不一定有逗號，所以用一般鍵盤，並只允許數字與分隔符號。
            keyboardType: TextInputType.text,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9,，、 ]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.editAlertPercent,
              helperText: l10n.editAlertPercentHelper,
              helperMaxLines: 2,
              suffixText: '%',
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            validator: (_) => _alertPercentsValue == null
                ? l10n.editAlertPercentInvalid
                : null,
          ),
          SwitchListTile(
            key: const ValueKey('alertPersistent'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.editAlertPersistent),
            subtitle: Text(l10n.editAlertPersistentHint),
            value: _alertPersistent,
            onChanged: (v) => setState(() => _alertPersistent = v),
          ),
        ],
      ],
    );
  }

  Future<void> _setAlert(bool on) async {
    setState(() => _alertOn = on);
    if (on) await _ensureNotificationPermission();
  }

  /// 開啟提醒時順便要通知權限；沒拿到也可以儲存設定，只是到時不會顯示。
  Future<void> _ensureNotificationPermission() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      if (await c.api.notificationsAllowed()) return;
      final result = await c.api.requestNotificationPermission();
      if (result.granted || !mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.editAlertNoPermission),
          action: result.permanentlyDenied
              ? SnackBarAction(
                  label: l10n.commonOpenSettings,
                  onPressed: () => c.api.openAppSettings(),
                )
              : null,
        ),
      );
    } catch (_) {
      // 查不到或要求失敗就算了，不影響儲存。
    }
  }

  /// 時區：預設跟著手機；用國外門號漫遊時，可以改成該門號所在地的時區。
  Widget _zonePicker(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final deviceMinutes = deviceOffsetMinutes(c.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int>(
          key: const ValueKey('zone'),
          initialValue: _zoneMinutes ?? kDeviceZoneChoice,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.zoneLabel,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          items: [
            DropdownMenuItem(
              value: kDeviceZoneChoice,
              child: Text(l10n.zoneDevice(offsetLabel(deviceMinutes))),
            ),
            for (final m in kOffsetChoicesMinutes)
              DropdownMenuItem(value: m, child: Text(zoneChoiceLabel(m, l10n))),
          ],
          onChanged: (v) => setState(
            () =>
                _zoneMinutes = (v == null || v == kDeviceZoneChoice) ? null : v,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4),
          child: Text(
            l10n.zoneHelp,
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
    final l10n = context.l10n;
    final now = c.now();
    final period = _period();
    final resolved = period == null
        ? null
        : resolvePeriod(period, now, zoneOffset: _offset);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<PeriodType>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: PeriodType.fixed,
                label: Text(l10n.periodTypeFixed),
              ),
              ButtonSegment(
                value: PeriodType.billing,
                label: Text(l10n.periodTypeBilling),
              ),
              ButtonSegment(
                value: PeriodType.recent,
                label: Text(l10n.periodTypeRecent),
              ),
            ],
            // 「每 N 天」是帳單週期的另一種重置頻率。
            selected: {_type == PeriodType.cycle ? PeriodType.billing : _type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
        ),
        const SizedBox(height: 12),
        if (_type == PeriodType.billing || _type == PeriodType.cycle) ...[
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<PeriodType>(
              key: const ValueKey('billingFrequency'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: PeriodType.billing,
                  label: Text(l10n.periodMonthly),
                ),
                ButtonSegment(
                  value: PeriodType.cycle,
                  label: Text(l10n.periodEveryDays),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
          ),
          const SizedBox(height: 12),
        ],
        switch (_type) {
          PeriodType.fixed => Column(
            children: [
              _DateTimeTile(
                label: l10n.editStart,
                value: _fixedStart,
                onTap: _pickStart,
              ),
              _DateTimeTile(
                label: l10n.editEnd,
                value: _fixedEnd,
                onTap: _pickEnd,
              ),
              if (!_fixedEnd.isAfter(_fixedStart))
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 4),
                    child: Text(
                      l10n.editEndBeforeStart,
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
                  Flexible(child: Text(l10n.editBillingPrefix)),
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
                  Flexible(child: Text(l10n.editBillingSuffix)),
                ],
              ),
              _TimeTile(
                label: l10n.editBillingTime,
                value: _billingTime,
                onTap: _pickBillingTime,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.editBillingNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          PeriodType.cycle => Column(
            children: [
              Row(
                children: [
                  Flexible(child: Text(l10n.editCyclePrefix)),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 96,
                    child: TextFormField(
                      key: const ValueKey('cycleDays'),
                      controller: _cycleDays,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        return (n == null || n < 1 || n > 3650)
                            ? '1–3650'
                            : null;
                      },
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(child: Text(l10n.editCycleSuffix)),
                ],
              ),
              _DateTimeTile(
                label: l10n.editCycleStart,
                value: _cycleStart,
                onTap: _pickCycleStart,
              ),
            ],
          ),
          PeriodType.recent => Row(
            children: [
              Flexible(child: Text(l10n.editRecentPrefix)),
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
              Flexible(child: Text(l10n.editRecentSuffix)),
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
                  l10n.editWillQuery(
                    describeRange(resolved, now, l10n, zoneOffset: _offset),
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
                if (isPossiblyIncomplete(resolved.start, now)) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.editPossiblyIncomplete(kStatsRetentionDays),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: LowbeamColors.of(context).warning,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _sourceSection(BuildContext context) {
    final l10n = context.l10n;
    final parts = appSelectionParts(_source(), l10n);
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
                  title: Text(sourceModeLabel(mode, l10n)),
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
                    ? l10n.editAppsNone
                    : l10n.editAppsSelected(_packages.length),
              ),
              subtitle: parts.length > (_packages.isEmpty ? 0 : 1)
                  ? Text(
                      l10n.editAlsoIncludes(
                        [
                          if (_tethering) l10n.specialTethering,
                          if (_removed) l10n.specialRemoved,
                        ].join(l10n.commonListSeparator),
                      ),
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
    final l10n = context.l10n;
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
      RadioListTile<String>(
        value: '',
        title: Text(l10n.simAll),
        contentPadding: EdgeInsets.zero,
      ),
      for (final sim in sims ?? const <SimInfo>[])
        RadioListTile<String>(
          value: sim.key ?? 'unavailable-${sim.subscriptionId}',
          enabled: shizukuReady && sim.key != null,
          contentPadding: EdgeInsets.zero,
          title: Text(sim.label),
          subtitle: !shizukuReady
              ? Text(l10n.simNeedsShizuku)
              : sim.key == null
              ? Text(l10n.simKeyError(sim.keyError ?? l10n.simUnknownReason))
              : null,
        ),
      if (shizukuKeyMissing)
        RadioListTile<String>(
          value: _simKey!,
          contentPadding: EdgeInsets.zero,
          title: Text(_simLabel ?? 'SIM'),
          subtitle: Text(sims == null ? l10n.simLoading : l10n.simNotDetected),
        ),
      // 已儲存的 SIM：輸入一次，所有設定都能選。
      for (final saved in c.savedSims)
        RadioListTile<String>(
          value: 'saved:${saved.id}',
          contentPadding: EdgeInsets.zero,
          title: Text(saved.name),
          subtitle: Text(imsiLabel(saved.imsi)),
          secondary: IconButton(
            tooltip: l10n.simEditTooltip,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editSim(saved),
          ),
        ),
      if (savedGone)
        RadioListTile<String>(
          value: _simKey!,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.simDeletedTitle(_simLabel ?? 'SIM')),
          subtitle: Text(l10n.simDeletedSubtitle),
        ),
      RadioListTile<String>(
        value: _addSimToken,
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.simAddTitle),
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
        if (_simsFailed)
          Text(l10n.simLoadFailed, style: theme.textTheme.bodySmall),
        if (permissions != null && !permissions.phoneState)
          _SimNote(
            icon: Icons.sim_card_alert_outlined,
            text: l10n.simNoPhonePermission,
            action: l10n.commonOpenSettings,
            onAction: _openPermissions,
          )
        else if (!shizukuReady)
          _SimNote(
            icon: Icons.vpn_key_outlined,
            text: l10n.simShizukuNote(_shizukuHint(permissions?.shizuku, l10n)),
            action: l10n.simViewShizuku,
            onAction: _openPermissions,
          ),
      ],
    );
  }

  String _shizukuHint(ShizukuStatus? status, AppLocalizations l10n) =>
      switch (status) {
        ShizukuStatus.notInstalled => l10n.simShizukuHintNotInstalled,
        ShizukuStatus.notRunning => l10n.simShizukuHintNotRunning,
        ShizukuStatus.noPermission => l10n.simShizukuHintNoPermission,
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
