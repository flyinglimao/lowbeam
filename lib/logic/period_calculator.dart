import '../models/watch_config.dart';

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

/// 把期間設定依 [now] 換算成實際區間。全部用本地時間。
ResolvedPeriod resolvePeriod(PeriodSpec spec, DateTime now) => switch (spec) {
  FixedPeriod(:final start, :final end) => ResolvedPeriod(
    start: start,
    end: end,
  ),
  RecentPeriod(:final days) => ResolvedPeriod(
    start: now.subtract(Duration(days: days)),
    end: now,
  ),
  BillingPeriod() => _resolveBilling(spec, now),
};

ResolvedPeriod _resolveBilling(BillingPeriod spec, DateTime now) {
  // 本月的重置時間點；還沒到的話，這一期從上個月的重置時間點開始。
  final thisMonth = billingResetAt(now.year, now.month, spec);
  final start = thisMonth.isAfter(now)
      ? billingResetAt(now.year, now.month - 1, spec)
      : thisMonth;
  final end = billingResetAt(start.year, start.month + 1, spec);
  return ResolvedPeriod(start: start, end: end);
}

/// 某年某月的重置時間點。[day] 超過該月天數時用月底。
/// [month] 允許超出 1..12（會自動進退位）。
DateTime billingResetAt(int year, int month, BillingPeriod spec) {
  // DateTime(year, month + 1, 0) 是該月最後一天。
  final daysInMonth = DateTime(year, month + 1, 0).day;
  final day = spec.day > daysInMonth ? daysInMonth : spec.day;
  return DateTime(year, month, day, spec.hour, spec.minute);
}

/// 區間開始時間是否早於系統保留期限，統計可能不完整。
bool isPossiblyIncomplete(DateTime start, DateTime now) =>
    start.isBefore(now.subtract(const Duration(days: kStatsRetentionDays)));
