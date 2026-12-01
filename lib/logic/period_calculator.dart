import '../models/watch_config.dart';
import 'time_zone.dart';

/// 系統只保留約 90 天的統計；開始時間比這更早就可能不完整。
const int kStatsRetentionDays = 90;

/// 換算後的實際時間區間 [start, end)。
final class ResolvedPeriod {
  const ResolvedPeriod({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  /// 查詢用的結束時間：尚未結束的區間只算到現在。
  DateTime effectiveEnd(DateTime now) => end.isAfter(now) ? now : end;

  /// 查詢區間是否為空（例如固定區間還沒開始）。
  bool isEmptyAt(DateTime now) => !effectiveEnd(now).isAfter(start);

  @override
  bool operator ==(Object other) =>
      other is ResolvedPeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'ResolvedPeriod($start – $end)';
}

/// 把期間設定依 [now] 換算成實際區間。
///
/// [zoneOffset] 是這組設定指定的時區（固定 UTC 偏移）；null 代表裝置時區。
/// 帳單週期的「每月 N 日 HH:mm」就是依這個時區的牆上時間算的。
ResolvedPeriod resolvePeriod(
  PeriodSpec spec,
  DateTime now, {
  Duration? zoneOffset,
}) => switch (spec) {
  FixedPeriod(:final start, :final end) => ResolvedPeriod(
    start: start,
    end: end,
  ),
  RecentPeriod(:final days) => ResolvedPeriod(
    start: now.subtract(Duration(days: days)),
    end: now,
  ),
  BillingPeriod() => _resolveBilling(spec, now, zoneOffset),
  CyclePeriod() => _resolveCycle(spec, now, zoneOffset),
};

ResolvedPeriod _resolveBilling(
  BillingPeriod spec,
  DateTime now,
  Duration? offset,
) {
  final utc = offset != null;
  final wallNow = toZoneWall(now, offset);
  // 本月的重置時間點；還沒到的話，這一期從上個月的重置時間點開始。
  final thisMonth = billingResetAt(wallNow.year, wallNow.month, spec, utc: utc);
  final start = thisMonth.isAfter(wallNow)
      ? billingResetAt(wallNow.year, wallNow.month - 1, spec, utc: utc)
      : thisMonth;
  final end = billingResetAt(start.year, start.month + 1, spec, utc: utc);
  return ResolvedPeriod(
    start: fromZoneWall(start, offset),
    end: fromZoneWall(end, offset),
  );
}

/// 每 N 天重置：以起算時間的牆上時刻為準，一期是 N 個日曆日。
/// 還沒到起算時間時回傳第一期（此時查詢區間是空的）。
ResolvedPeriod _resolveCycle(CyclePeriod spec, DateTime now, Duration? offset) {
  final wallNow = toZoneWall(now, offset);
  final anchor = toZoneWall(spec.start, offset);
  DateTime resetAt(int index) {
    final day = anchor.day + index * spec.days;
    return offset == null
        ? DateTime(anchor.year, anchor.month, day, anchor.hour, anchor.minute)
        : DateTime.utc(
            anchor.year,
            anchor.month,
            day,
            anchor.hour,
            anchor.minute,
          );
  }

  // 用日期算天數（不受夏令時間影響），再修正「今天的重置時刻還沒到」。
  final elapsedDays = DateTime.utc(
    wallNow.year,
    wallNow.month,
    wallNow.day,
  ).difference(DateTime.utc(anchor.year, anchor.month, anchor.day)).inDays;
  var index = elapsedDays <= 0 ? 0 : elapsedDays ~/ spec.days;
  if (index > 0 && resetAt(index).isAfter(wallNow)) index--;
  return ResolvedPeriod(
    start: fromZoneWall(resetAt(index), offset),
    end: fromZoneWall(resetAt(index + 1), offset),
  );
}

/// 某年某月的重置時間點（牆上時間）。[day] 超過該月天數時用月底。
/// [month] 允許超出 1..12（會自動進退位）。[utc] 為 true 時回傳 UTC 旗標的 DateTime，
/// 用來表示「指定時區的牆上時間」，避免被裝置時區的夏令時間影響。
DateTime billingResetAt(
  int year,
  int month,
  BillingPeriod spec, {
  bool utc = false,
}) {
  // DateTime(year, month + 1, 0) 是該月最後一天。
  final daysInMonth = DateTime.utc(year, month + 1, 0).day;
  final day = spec.day > daysInMonth ? daysInMonth : spec.day;
  return utc
      ? DateTime.utc(year, month, day, spec.hour, spec.minute)
      : DateTime(year, month, day, spec.hour, spec.minute);
}

/// 區間開始時間是否早於系統保留期限，統計可能不完整。
bool isPossiblyIncomplete(DateTime start, DateTime now) =>
    start.isBefore(now.subtract(const Duration(days: kStatsRetentionDays)));
