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
  DateTime now, {
  Duration? zoneOffset,
}) {
  final wallNow = toZoneWall(now, zoneOffset);
  final start = toZoneWall(resolved.start, zoneOffset);
  final end = toZoneWall(resolved.effectiveEnd(now), zoneOffset);
  final fullEnd = toZoneWall(resolved.end, zoneOffset);
  final zone = zoneOffset == null
      ? ''
      : '（${offsetLabel(zoneOffset.inMinutes)}）';
  switch (spec) {
    case FixedPeriod():
      return '固定區間 · ${formatMonthDayTime(start, wallNow)} – '
          '${formatMonthDayTime(fullEnd, wallNow)}$zone';
    case BillingPeriod(:final day, :final hour, :final minute):
      return '每月 $day 日 ${_two(hour)}:${_two(minute)} 重置 · '
          '${formatMonthDay(start, wallNow)} – ${formatMonthDay(end, wallNow)}$zone';
    case RecentPeriod(:final days):
      return '最近 $days 天 · ${formatMonthDay(start, wallNow)} – '
          '${formatMonthDay(end, wallNow)}$zone';
  }
}

/// 漫遊條件的標籤文字；「全部」不需要顯示。
String? roamingChipLabel(RoamingMode mode) =>
    mode == RoamingMode.all ? null : mode.label;

/// 指定應用的來源說明，例如「3 個應用」「熱點分享」。
List<String> appSelectionParts(SourceSpec source) => [
  if (source.packages.isNotEmpty) '${source.packages.length} 個應用',
  if (source.tethering) '熱點分享',
  if (source.removed) '已移除的應用',
];

/// 來源條件的標籤文字。
List<String> sourceChipLabels(SourceSpec source) {
  switch (source.mode) {
    case SourceMode.all:
      return const [];
    case SourceMode.excludeTethering:
      return const ['排除熱點分享'];
    case SourceMode.onlyTethering:
      return const ['僅熱點分享'];
    case SourceMode.apps:
      final parts = appSelectionParts(source);
      return parts.isEmpty ? const ['未選擇應用'] : parts;
  }
}
