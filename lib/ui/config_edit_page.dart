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
import 'widgets/form_kit.dart';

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
  late List<int> _alertPercents = _base.alertPercents.isEmpty
      ? const [kAlertPercentDefault]
      : List.of(_base.alertPercents);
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

  /// 精靈（逐步）還是手動（整頁）。只有新增時採用上次的選擇；編輯與分享連結預設手動。
  late bool _wizard =
      widget.initial == null && widget.fromLink == null && c.wizardMode;
  int _step = 0;
  static const _lastStep = 3;
  _Template _template = _Template.monthly;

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

  /// 提醒要有額度才有意義：沒填額度時不顯示、也不儲存。
  bool get _alertAvailable =>
      _quotaValue != null && parseQuota(_quotaValue) != null;

  /// 內建範本只填期間和額度，名稱與其他條件不動。
  void _applyTemplate(
    _Template template,
    PeriodType type, {
    int days = 1,
    String quota = '',
  }) {
    final wall = toZoneWall(c.now(), _offset);
    setState(() {
      _template = template;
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
    final alertPercents = _alertOn && _alertAvailable ? _alertPercents : null;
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

  // --- 精靈 ---------------------------------------------------------------

  Future<void> _setWizard(bool on) async {
    setState(() => _wizard = on);
    await c.setWizardMode(on);
  }

  /// 這一步的欄位和期間都合法才能往下。
  void _next() {
    if (!_formKey.currentState!.validate()) return;
    if (_step == 1 && _period() == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.editPeriodInvalid)));
      return;
    }
    setState(() => _step++);
  }

  void _back() => setState(() => _step--);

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
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? l10n.editTitleNew : l10n.editTitleEdit),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<bool>(
              key: const ValueKey('editMode'),
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(value: true, label: Text(l10n.editModeWizard)),
                ButtonSegment(value: false, label: Text(l10n.editModeManual)),
              ],
              selected: {_wizard},
              onSelectionChanged: (s) => _setWizard(s.first),
            ),
          ),
        ],
      ),
      // 自己處理鍵盤高度：內容區底部讓出鍵盤的空間，按鈕固定在最下方，
      // 鍵盤彈出時按鈕會被推到鍵盤上方，不會被蓋住。
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Column(
          children: [
            if (_wizard) _progress(context),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  // 換步驟時回到頂端。
                  key: ValueKey(_wizard ? _step : -1),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    if (widget.fromLink != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(l10n.editFromLink),
                      ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _wizard ? 16 : 12,
                      children: _wizard
                          ? _wizardStep(context)
                          : _manualSections(context),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              bottom: keyboard == 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: _wizard
                    ? _wizardButtons(l10n)
                    : SizedBox(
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

  // --- 手動：整頁表單 -----------------------------------------------------

  List<Widget> _manualSections(BuildContext context) {
    final l10n = context.l10n;
    final picking = widget.initial == null && widget.fromLink == null;
    return [
      FormCard(
        title: l10n.editSectionBasic,
        children: [
          if (picking)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: Text(l10n.templateDaily),
                  onPressed: () => _pickTemplate(_Template.daily),
                ),
                ActionChip(
                  label: Text(l10n.templateWeekly),
                  onPressed: () => _pickTemplate(_Template.weekly),
                ),
                ActionChip(
                  label: Text(l10n.templateMonthly),
                  onPressed: () => _pickTemplate(_Template.monthly),
                ),
              ],
            ),
          _nameField(context),
        ],
      ),
      FormCard(title: l10n.editSectionPeriod, children: _periodFields(context)),
      FormCard(
        title: l10n.editSectionQuota,
        children: [
          _networkField(context),
          _quotaField(context),
          if (_alertAvailable) ..._alertFields(context),
        ],
      ),
      _advancedCard(context),
    ];
  }

  // --- 精靈：一次一步 -----------------------------------------------------

  Widget _progress(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Row(
              spacing: 6,
              children: [
                for (var i = 0; i <= _lastStep; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= _step
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            context.l10n.wizardStepOf(_step + 1, _lastStep + 1),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _wizardButtons(AppLocalizations l10n) {
    final last = _step == _lastStep;
    return Row(
      spacing: 12,
      children: [
        if (_step > 0)
          OutlinedButton(onPressed: _back, child: Text(l10n.wizardBack)),
        Expanded(
          child: FilledButton(
            onPressed: last ? _save : _next,
            child: Text(last ? l10n.editSave : l10n.wizardNext),
          ),
        ),
      ],
    );
  }

  List<Widget> _wizardStep(BuildContext context) {
    final l10n = context.l10n;
    switch (_step) {
      case 0:
        final picking = widget.initial == null && widget.fromLink == null;
        return [
          if (picking) ...[
            _StepHeader(l10n.wizardTemplateTitle, l10n.wizardTemplateHint),
            RadioGroup<_Template>(
              groupValue: _template,
              onChanged: (t) {
                if (t != null) _pickTemplate(t);
              },
              child: OptionColumn(
                children: [
                  for (final (t, label) in [
                    (_Template.daily, l10n.templateDaily),
                    (_Template.weekly, l10n.templateWeekly),
                    (_Template.monthly, l10n.templateMonthly),
                    (_Template.custom, l10n.wizardTemplateCustom),
                  ])
                    OptionTile<_Template>(
                      value: t,
                      selected: _template == t,
                      title: Text(label),
                    ),
                ],
              ),
            ),
          ],
          _nameField(context),
        ];
      case 1:
        return [
          _StepHeader(l10n.wizardPeriodTitle, l10n.wizardPeriodHint),
          ..._periodFields(context),
        ];
      case 2:
        return [
          _StepHeader(l10n.wizardNetworkTitle, l10n.wizardNetworkHint),
          _networkField(context),
          _quotaField(context),
          if (_alertAvailable) FormCard(children: _alertFields(context)),
          _advancedCard(context),
        ];
      default:
        return [
          _StepHeader(l10n.wizardConfirmTitle, l10n.wizardConfirmHint),
          _summary(context),
          ..._previewBox(context),
        ];
    }
  }

  /// 確認頁：每一列都能點回去改。
  Widget _summary(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final now = c.now();
    final period = _period();
    final name = _name.text.trim();
    final alert = _alertOn && _alertAvailable;
    final rows = <(String, String, String?, int)>[
      (l10n.wizardSumName, name.isEmpty ? l10n.commonUnnamed : name, null, 0),
      (
        l10n.editSectionPeriod,
        period == null
            ? l10n.editPeriodInvalid
            : describePeriod(
                period,
                resolvePeriod(period, now, zoneOffset: _offset),
                now,
                l10n,
                zoneOffset: _offset,
              ),
        null,
        1,
      ),
      (
        l10n.editSectionNetwork,
        _network == NetworkKind.mobile ? l10n.networkMobile : l10n.networkWifi,
        null,
        2,
      ),
      (
        l10n.wizardSumQuota,
        _quotaValue == null ? l10n.wizardNoQuota : '$_quotaText $_quotaUnit',
        null,
        2,
      ),
      (
        l10n.wizardSumAlert,
        alert
            ? _alertPercents.map((p) => '$p%').join(l10n.commonListSeparator)
            : l10n.wizardAlertOff,
        alert && _alertPersistent ? l10n.editAlertPersistent : null,
        2,
      ),
      (l10n.editAdvanced, _advancedSummary(l10n), null, 2),
    ];
    return Material(
      color: LowbeamColors.of(context).card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              onTap: () => setState(() => _step = rows[i].$4),
              leading: SizedBox(
                width: 64,
                child: Text(
                  rows[i].$1,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              title: Text(rows[i].$2),
              subtitle: rows[i].$3 == null ? null : Text(rows[i].$3!),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ],
      ),
    );
  }

  /// 進階條件的一行摘要；全部是預設值就寫「皆為預設」。
  String _advancedSummary(AppLocalizations l10n) {
    final mobile = _network == NetworkKind.mobile;
    final parts = [
      if (_zoneMinutes != null) zoneChoiceLabel(_zoneMinutes!, l10n),
      if (mobile && _roaming != RoamingMode.all) roamingLabel(_roaming, l10n),
      if (_sourceMode == SourceMode.apps)
        ...appSelectionParts(_source(), l10n)
      else if (_sourceMode != SourceMode.all)
        sourceModeLabel(_sourceMode, l10n),
      if (mobile && _simKey != null) _simLabel ?? 'SIM',
    ];
    return parts.isEmpty
        ? l10n.wizardMoreDefault
        : parts.join(l10n.commonListSeparator);
  }

  // --- 兩種模式共用的欄位 -------------------------------------------------

  void _pickTemplate(_Template t) {
    switch (t) {
      case _Template.daily:
        _applyTemplate(t, PeriodType.cycle, quota: '1');
      case _Template.weekly:
        _applyTemplate(t, PeriodType.cycle, days: 7);
      case _Template.monthly:
        _applyTemplate(t, PeriodType.billing);
      case _Template.custom:
        setState(() => _template = t);
    }
  }

  Widget _nameField(BuildContext context) {
    final l10n = context.l10n;
    return FieldBlock(
      label: l10n.editNameLabel,
      child: TextFormField(
        controller: _name,
        decoration: fieldDecoration(context, hint: l10n.editNameHint),
        textInputAction: TextInputAction.done,
      ),
    );
  }

  Widget _networkField(BuildContext context) {
    final l10n = context.l10n;
    return FieldBlock(
      label: l10n.editSectionNetwork,
      child: SizedBox(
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
          onSelectionChanged: (s) => setState(() => _network = s.first),
        ),
      ),
    );
  }

  Widget _quotaField(BuildContext context) {
    final l10n = context.l10n;
    return FieldBlock(
      label: l10n.editQuota,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(
            child: TextFormField(
              key: const ValueKey('quota'),
              controller: _quota,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: fieldDecoration(context),
              // 額度有沒有填，決定提醒選項要不要出現。
              onChanged: (_) => setState(() {}),
              validator: (_) =>
                  _quotaValue == null || parseQuota(_quotaValue) != null
                  ? null
                  : l10n.editQuotaInvalid,
            ),
          ),
          // 欄位約 48dp 高、分段按鈕 40dp：往下推一點讓兩者置中對齊。
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'MB', label: Text('MB')),
                ButtonSegment(value: 'GB', label: Text('GB')),
              ],
              selected: {_quotaUnit},
              onSelectionChanged: (s) => setState(() => _quotaUnit = s.first),
            ),
          ),
        ],
      ),
    );
  }

  /// 額度提醒：開關、門檻（%）、是否做成消不掉的通知。
  List<Widget> _alertFields(BuildContext context) {
    final l10n = context.l10n;
    return [
      SwitchListTile(
        key: const ValueKey('alertSwitch'),
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.editAlert),
        subtitle: Text(l10n.editAlertHint),
        value: _alertOn,
        onChanged: _setAlert,
      ),
      if (_alertOn) ...[
        FieldBlock(
          key: const ValueKey('alertPercent'),
          label: l10n.editAlertPercent,
          help: l10n.editAlertPercentHelper,
          child: ThresholdChips(
            values: _alertPercents,
            canAdd: _alertPercents.length < kAlertMaxThresholds,
            onRemove: (v) => setState(
              () => _alertPercents = [
                for (final p in _alertPercents)
                  if (p != v) p,
              ],
            ),
            onAdd: _addThreshold,
            addLabel: l10n.editAlertAdd,
            removeLabel: l10n.editAlertRemove,
          ),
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
    ];
  }

  Future<void> _addThreshold() async {
    final v = await showDialog<int>(
      context: context,
      builder: (_) => const _ThresholdDialog(),
    );
    if (v == null) return;
    setState(
      () => _alertPercents = normalizeAlertPercents([..._alertPercents, v]),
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

  /// 時區、漫遊、流量來源、SIM。有任何非預設值時一開始就展開。
  Widget _advancedCard(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return FormCard(
      children: [
        ExpansionTile(
          title: Text(
            l10n.editAdvanced,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          initiallyExpanded: _startAdvanced,
          maintainState: true,
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(top: 8),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          shape: const Border(),
          collapsedShape: const Border(),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                _zonePicker(context),
                if (_network == NetworkKind.mobile)
                  FieldBlock(
                    label: l10n.editSectionRoaming,
                    child: SizedBox(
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
                  ),
                FieldBlock(
                  label: l10n.editSectionSource,
                  child: _sourceSection(context),
                ),
                if (_network == NetworkKind.mobile)
                  FieldBlock(
                    label: l10n.editSectionSim,
                    child: _simSection(context),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  /// 時區：預設跟著手機；用國外門號漫遊時，可以改成該門號所在地的時區。
  Widget _zonePicker(BuildContext context) {
    final l10n = context.l10n;
    final deviceMinutes = deviceOffsetMinutes(c.now());
    return FieldBlock(
      label: l10n.zoneLabel,
      help: l10n.zoneHelp,
      child: DropdownButtonFormField<int>(
        key: const ValueKey('zone'),
        initialValue: _zoneMinutes ?? kDeviceZoneChoice,
        isExpanded: true,
        decoration: fieldDecoration(context),
        items: [
          DropdownMenuItem(
            value: kDeviceZoneChoice,
            child: Text(l10n.zoneDevice(offsetLabel(deviceMinutes))),
          ),
          for (final m in kOffsetChoicesMinutes)
            DropdownMenuItem(value: m, child: Text(zoneChoiceLabel(m, l10n))),
        ],
        onChanged: (v) => setState(
          () => _zoneMinutes = (v == null || v == kDeviceZoneChoice) ? null : v,
        ),
      ),
    );
  }

  String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// 數字欄位（日、天數）：單位放在欄位裡當後綴。
  Widget _numberField({
    Key? key,
    required TextEditingController controller,
    required String suffix,
    required int min,
    required int max,
  }) => TextFormField(
    key: key,
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: fieldDecoration(
      context,
      suffix: suffix.isEmpty ? null : suffix,
    ),
    validator: (v) {
      final n = int.tryParse((v ?? '').trim());
      return (n == null || n < min || n > max) ? '$min–$max' : null;
    },
    onChanged: (_) => setState(() {}),
  );

  List<Widget> _periodFields(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final period = _period();
    return [
      RadioGroup<PeriodType>(
        groupValue: _type,
        onChanged: (v) {
          if (v != null) setState(() => _type = v);
        },
        child: OptionColumn(
          children: [
            for (final (t, label) in [
              (PeriodType.billing, l10n.periodMonthly),
              (PeriodType.cycle, l10n.periodEveryDays),
              (PeriodType.fixed, l10n.periodTypeFixed),
              (PeriodType.recent, l10n.periodTypeRecent),
            ])
              OptionTile<PeriodType>(
                value: t,
                selected: _type == t,
                title: Text(label),
              ),
          ],
        ),
      ),
      switch (_type) {
        PeriodType.fixed => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            FieldBlock(
              label: l10n.editStart,
              child: PickerField(
                value: formatFullDateTime(_fixedStart),
                icon: Icons.event_rounded,
                onTap: _pickStart,
              ),
            ),
            FieldBlock(
              label: l10n.editEnd,
              child: PickerField(
                value: formatFullDateTime(_fixedEnd),
                icon: Icons.event_rounded,
                onTap: _pickEnd,
              ),
            ),
            if (!_fixedEnd.isAfter(_fixedStart))
              Text(
                l10n.editEndBeforeStart,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
          ],
        ),
        PeriodType.billing => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  child: FieldBlock(
                    label: l10n.editBillingDay,
                    child: _numberField(
                      controller: _billingDay,
                      suffix: l10n.editDaySuffix,
                      min: 1,
                      max: 31,
                    ),
                  ),
                ),
                Expanded(
                  child: FieldBlock(
                    label: l10n.editBillingTime,
                    child: PickerField(
                      value: _hhmm(_billingTime),
                      icon: Icons.schedule_rounded,
                      onTap: _pickBillingTime,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              l10n.editBillingNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        PeriodType.cycle => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            FieldBlock(
              label: l10n.editCycleEvery,
              child: _numberField(
                key: const ValueKey('cycleDays'),
                controller: _cycleDays,
                suffix: l10n.editRecentSuffix,
                min: 1,
                max: 3650,
              ),
            ),
            FieldBlock(
              label: l10n.editCycleStart,
              child: PickerField(
                value: formatFullDateTime(_cycleStart),
                icon: Icons.event_rounded,
                onTap: _pickCycleStart,
              ),
            ),
          ],
        ),
        PeriodType.recent => FieldBlock(
          label: l10n.editRecentDays,
          child: _numberField(
            controller: _recentDays,
            suffix: l10n.editRecentSuffix,
            min: 1,
            max: 3650,
          ),
        ),
      },
      ..._previewBox(context, period),
    ];
  }

  /// 「查詢範圍」預覽；期間不合法時不顯示。
  List<Widget> _previewBox(BuildContext context, [PeriodSpec? given]) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final now = c.now();
    final period = given ?? _period();
    if (period == null) return const [];
    final resolved = resolvePeriod(period, now, zoneOffset: _offset);
    return [
      InfoBox(
        children: [
          Text(
            l10n.editWillQuery(
              describeRange(resolved, now, l10n, zoneOffset: _offset),
            ),
          ),
          if (isPossiblyIncomplete(resolved.start, now))
            Text(
              l10n.editPossiblyIncomplete(kStatsRetentionDays),
              style: theme.textTheme.bodySmall?.copyWith(
                color: LowbeamColors.of(context).warning,
              ),
            ),
        ],
      ),
    ];
  }

  Widget _sourceSection(BuildContext context) {
    final l10n = context.l10n;
    final parts = appSelectionParts(_source(), l10n);
    return Column(
      spacing: 8,
      children: [
        RadioGroup<SourceMode>(
          groupValue: _sourceMode,
          onChanged: (v) {
            if (v == null) return;
            setState(() => _sourceMode = v);
          },
          child: OptionColumn(
            children: [
              for (final mode in SourceMode.values)
                OptionTile<SourceMode>(
                  value: mode,
                  selected: _sourceMode == mode,
                  title: Text(sourceModeLabel(mode, l10n)),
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
    final current = _simKey ?? '';

    Widget option(
      String value, {
      required Widget title,
      Widget? subtitle,
      Widget? secondary,
      bool enabled = true,
    }) => OptionTile<String>(
      value: value,
      selected: value == current,
      enabled: enabled,
      title: title,
      subtitle: subtitle,
      secondary: secondary,
    );

    final options = <Widget>[
      option('', title: Text(l10n.simAll)),
      for (final sim in sims ?? const <SimInfo>[])
        option(
          sim.key ?? 'unavailable-${sim.subscriptionId}',
          enabled: shizukuReady && sim.key != null,
          title: Text(sim.label),
          subtitle: !shizukuReady
              ? Text(l10n.simNeedsShizuku)
              : sim.key == null
              ? Text(l10n.simKeyError(sim.keyError ?? l10n.simUnknownReason))
              : null,
        ),
      if (shizukuKeyMissing)
        option(
          _simKey!,
          title: Text(_simLabel ?? 'SIM'),
          subtitle: Text(sims == null ? l10n.simLoading : l10n.simNotDetected),
        ),
      // 已儲存的 SIM：輸入一次，所有設定都能選。
      for (final saved in c.savedSims)
        option(
          'saved:${saved.id}',
          title: Text(saved.name),
          subtitle: Text(imsiLabel(saved.imsi)),
          secondary: IconButton(
            tooltip: l10n.simEditTooltip,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editSim(saved),
          ),
        ),
      if (savedGone)
        option(
          _simKey!,
          title: Text(l10n.simDeletedTitle(_simLabel ?? 'SIM')),
          subtitle: Text(l10n.simDeletedSubtitle),
        ),
      option(_addSimToken, title: Text(l10n.simAddTitle)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        RadioGroup<String>(
          groupValue: current,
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
          child: OptionColumn(children: options),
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

/// 精靈第 1 步的方案範本。
enum _Template { daily, weekly, monthly, custom }

/// 精靈每一步最上面的問題與一行說明。
class _StepHeader extends StatelessWidget {
  const _StepHeader(this.title, this.hint);

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            hint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// 新增一個提醒門檻（1–100 的整數）。
class _ThresholdDialog extends StatefulWidget {
  const _ThresholdDialog();

  @override
  State<_ThresholdDialog> createState() => _ThresholdDialogState();
}

class _ThresholdDialogState extends State<_ThresholdDialog> {
  final _text = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final n = int.tryParse(_text.text.trim());
    if (n == null || n < kAlertPercentMin || n > kAlertPercentMax) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(n);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.editAlertAddTitle),
      content: TextField(
        key: const ValueKey('alertAddField'),
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: fieldDecoration(
          context,
          suffix: '%',
        ).copyWith(errorText: _invalid ? l10n.editAlertAddInvalid : null),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.commonOk)),
      ],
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
