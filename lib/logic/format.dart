import '../l10n/l10n.dart';
import '../models/watch_config.dart';
import 'period_calculator.dart';
import 'time_zone.dart';

/// 流量進位方式：1024（1 GB = 1024 MB，部分業者的算法）或 1000（1 GB = 1000 MB，手機系統設定頁的算法）。
/// 各家業者的算法不同，所以讓使用者自己選；預設 1024。
const int kUnitBase1024 = 1024;
const int kUnitBase1000 = 1000;

/// 流量數字。單位一律寫 KB / MB / GB（業者與手機設定頁也都是這樣寫）。
String formatBytes(num bytes, {int base = kUnitBase1024}) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.abs().toDouble();
  var unit = 0;
  while (value >= base && unit < units.length - 1) {
    value /= base;
    unit++;
  }
  final String text;
  if (unit == 0) {
    text = value.toStringAsFixed(0);
  } else if (value < 10) {
    text = value.toStringAsFixed(2);
  } else if (value < 100) {
    text = value.toStringAsFixed(1);
  } else {
    text = value.toStringAsFixed(0);
  }
  return '${bytes < 0 ? '-' : ''}$text ${units[unit]}';
}

String _two(int n) => n.toString().padLeft(2, '0');

String formatClock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

String formatClockWithSeconds(DateTime t) =>
    '${formatClock(t)}:${_two(t.second)}';

/// `MM/dd`；與 [now] 不同年份時加上年份。
String formatMonthDay(DateTime t, DateTime now) =>
    '${t.year == now.year ? '' : '${t.year}/'}${_two(t.month)}/${_two(t.day)}';

/// `MM/dd HH:mm`；與 [now] 不同年份時加上年份。
String formatMonthDayTime(DateTime t, DateTime now) =>
    '${formatMonthDay(t, now)} ${formatClock(t)}';

/// 完整日期時間 `yyyy/MM/dd HH:mm`（編輯畫面用）。
String formatFullDateTime(DateTime t) =>
    '${t.year}/${_two(t.month)}/${_two(t.day)} ${formatClock(t)}';

/// 卡片上的期間說明，例如「每月 1 日 00:00 重置 · 11/01 – 11/26」。
/// 日期用 [zoneOffset] 指定的時區顯示（null = 裝置時區）；指定了時區會在最後標示。
String describePeriod(
  PeriodSpec spec,
  ResolvedPeriod resolved,
  DateTime now,
  AppLocalizations l10n, {
  Duration? zoneOffset,
}) {
  final wallNow = toZoneWall(now, zoneOffset);
  final start = toZoneWall(resolved.start, zoneOffset);
  final end = toZoneWall(resolved.effectiveEnd(now), zoneOffset);
  final fullEnd = toZoneWall(resolved.end, zoneOffset);
  final zone = zoneOffset == null
      ? ''
      : l10n.periodZoneSuffix(offsetLabel(zoneOffset.inMinutes));
  switch (spec) {
    case FixedPeriod():
      return l10n.periodFixedDesc(
            formatMonthDayTime(fullEnd, wallNow),
            formatMonthDayTime(start, wallNow),
          ) +
          zone;
    case BillingPeriod(:final day, :final hour, :final minute):
      return l10n.periodBillingDesc(
            day,
            formatMonthDay(end, wallNow),
            formatMonthDay(start, wallNow),
            '${_two(hour)}:${_two(minute)}',
          ) +
          zone;
    case CyclePeriod(:final days, start: final anchor):
      return l10n.periodCycleDesc(
            days,
            formatMonthDay(end, wallNow),
            formatMonthDay(start, wallNow),
            formatClock(toZoneWall(anchor, zoneOffset)),
          ) +
          zone;
    case RecentPeriod(:final days):
      return l10n.periodRecentDesc(
            days,
            formatMonthDay(end, wallNow),
            formatMonthDay(start, wallNow),
          ) +
          zone;
  }
}

/// 「起 – 迄」的查詢區間文字（編輯畫面與選擇應用畫面共用）。指定了時區會標示在最後。
String describeRange(
  ResolvedPeriod resolved,
  DateTime now,
  AppLocalizations l10n, {
  Duration? zoneOffset,
}) {
  final wallNow = toZoneWall(now, zoneOffset);
  final start = toZoneWall(resolved.start, zoneOffset);
  final end = toZoneWall(resolved.effectiveEnd(now), zoneOffset);
  final zone = zoneOffset == null
      ? ''
      : l10n.periodZoneSuffix(offsetLabel(zoneOffset.inMinutes));
  return '${formatMonthDayTime(start, wallNow)} – '
      '${formatMonthDayTime(end, wallNow)}$zone';
}

String roamingLabel(RoamingMode mode, AppLocalizations l10n) => switch (mode) {
  RoamingMode.all => l10n.roamingAll,
  RoamingMode.only => l10n.roamingOnly,
  RoamingMode.none => l10n.roamingNone,
};

String sourceModeLabel(SourceMode mode, AppLocalizations l10n) =>
    switch (mode) {
      SourceMode.all => l10n.sourceAll,
      SourceMode.excludeTethering => l10n.sourceExcludeTethering,
      SourceMode.onlyTethering => l10n.sourceOnlyTethering,
      SourceMode.apps => l10n.sourceApps,
    };

/// 漫遊條件的標籤文字；「全部」不需要顯示。
String? roamingChipLabel(RoamingMode mode, AppLocalizations l10n) =>
    mode == RoamingMode.all ? null : roamingLabel(mode, l10n);

/// 指定應用的來源說明，例如「3 個應用」「熱點分享」。
List<String> appSelectionParts(SourceSpec source, AppLocalizations l10n) => [
  if (source.packages.isNotEmpty) l10n.sourceAppCount(source.packages.length),
  if (source.tethering) l10n.specialTethering,
  if (source.removed) l10n.specialRemoved,
];

/// 卡片上的來源標籤。[tether] 為 true 的用熱點分享的配色。
typedef SourceChip = ({String label, bool tether});

List<SourceChip> sourceChips(SourceSpec source, AppLocalizations l10n) {
  switch (source.mode) {
    case SourceMode.all:
      return const [];
    case SourceMode.excludeTethering:
      return [(label: l10n.sourceExcludeTethering, tether: true)];
    case SourceMode.onlyTethering:
      return [(label: l10n.sourceOnlyTethering, tether: true)];
    case SourceMode.apps:
      final chips = <SourceChip>[
        if (source.packages.isNotEmpty)
          (label: l10n.sourceAppCount(source.packages.length), tether: false),
        if (source.tethering) (label: l10n.specialTethering, tether: true),
        if (source.removed) (label: l10n.specialRemoved, tether: false),
      ];
      return chips.isEmpty
          ? [(label: l10n.sourceNoAppsChip, tether: false)]
          : chips;
  }
}

/// 來源條件的標籤文字。
List<String> sourceChipLabels(SourceSpec source, AppLocalizations l10n) => [
  for (final chip in sourceChips(source, l10n)) chip.label,
];
