import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/logic/period_calculator.dart';
import 'package:lowbeam/models/watch_config.dart';

BillingPeriod billing(int day, [int hour = 0, int minute = 0]) =>
    BillingPeriod(day: day, hour: hour, minute: minute);

void main() {
  group('帳單週期', () {
    test('本月重置日已過：這一期從本月重置日開始，到下個月重置日', () {
      final r = resolvePeriod(billing(1), DateTime(2026, 11, 26, 15, 30));
      expect(r.start, DateTime(2026, 11, 1));
      expect(r.end, DateTime(2026, 12, 1));
    });

    test('本月重置日還沒到：這一期從上個月的重置日開始', () {
      final r = resolvePeriod(billing(15), DateTime(2026, 11, 3, 9));
      expect(r.start, DateTime(2026, 10, 15));
      expect(r.end, DateTime(2026, 11, 15));
    });

    test('重置日當天、但時間還沒到：仍屬上一期', () {
      final r = resolvePeriod(
        billing(10, 8, 30),
        DateTime(2026, 11, 10, 8, 29),
      );
      expect(r.start, DateTime(2026, 10, 10, 8, 30));
      expect(r.end, DateTime(2026, 11, 10, 8, 30));
    });

    test('重置日當天、時間已到：新的一期開始', () {
      final r = resolvePeriod(
        billing(10, 8, 30),
        DateTime(2026, 11, 10, 8, 30),
      );
      expect(r.start, DateTime(2026, 11, 10, 8, 30));
      expect(r.end, DateTime(2026, 12, 10, 8, 30));
    });

    test('跨年：一月還沒到重置日 → 從去年十二月開始', () {
      final r = resolvePeriod(billing(15), DateTime(2026, 1, 5));
      expect(r.start, DateTime(2025, 12, 15));
      expect(r.end, DateTime(2026, 1, 15));
    });

    test('跨年：十二月已過重置日 → 到明年一月', () {
      final r = resolvePeriod(billing(15), DateTime(2026, 12, 20));
      expect(r.start, DateTime(2026, 12, 15));
      expect(r.end, DateTime(2027, 1, 15));
    });

    test('N 大於當月天數時用月底（31 日 / 非閏年二月）', () {
      // 2 月沒有 31 日 → 2/28 重置；現在是 2/20，還沒到，所以這一期從 1/31 開始。
      final r = resolvePeriod(billing(31), DateTime(2026, 2, 20, 10));
      expect(r.start, DateTime(2026, 1, 31));
      expect(r.end, DateTime(2026, 2, 28));
    });

    test('N 大於當月天數時用月底：已到月底，下一期結束在下個月底', () {
      final r = resolvePeriod(billing(31), DateTime(2026, 2, 28, 12));
      expect(r.start, DateTime(2026, 2, 28));
      expect(r.end, DateTime(2026, 3, 31));
    });

    test('閏年二月的月底是 29 日', () {
      final r = resolvePeriod(billing(31), DateTime(2028, 2, 29, 1));
      expect(r.start, DateTime(2028, 2, 29));
      expect(r.end, DateTime(2028, 3, 31));
    });

    test('30 日在二月用月底，在四月用 30 日', () {
      expect(billingResetAt(2026, 2, billing(30)), DateTime(2026, 2, 28));
      expect(billingResetAt(2026, 4, billing(30)), DateTime(2026, 4, 30));
      expect(billingResetAt(2026, 4, billing(31)), DateTime(2026, 4, 30));
      expect(billingResetAt(2026, 5, billing(31)), DateTime(2026, 5, 31));
    });

    test('連續幾個月都落在月底的設定，各期首尾相接', () {
      final spec = billing(31, 23, 59);
      var now = DateTime(2026, 1, 31, 23, 59);
      final starts = <DateTime>[];
      for (var i = 0; i < 6; i++) {
        final r = resolvePeriod(spec, now);
        starts.add(r.start);
        // 前進到下一期的起點。
        now = r.end;
      }
      expect(starts, [
        DateTime(2026, 1, 31, 23, 59),
        DateTime(2026, 2, 28, 23, 59),
        DateTime(2026, 3, 31, 23, 59),
        DateTime(2026, 4, 30, 23, 59),
        DateTime(2026, 5, 31, 23, 59),
        DateTime(2026, 6, 30, 23, 59),
      ]);
    });

    test('現在一定落在 [start, end) 之內', () {
      for (final day in [1, 15, 28, 29, 30, 31]) {
        for (var m = 1; m <= 12; m++) {
          for (final d in [1, 10, 28]) {
            final now = DateTime(2027, m, d, 12, 34);
            final r = resolvePeriod(billing(day, 6, 7), now);
            expect(r.start.isAfter(now), isFalse, reason: '$day / $now');
            expect(r.end.isAfter(now), isTrue, reason: '$day / $now');
          }
        }
      }
    });

    test('查詢結束時間只算到現在', () {
      final now = DateTime(2026, 11, 26, 15);
      final r = resolvePeriod(billing(1), now);
      expect(r.effectiveEnd(now), now);
      expect(r.isEmptyAt(now), isFalse);
    });
  });

  group('最近 N 天', () {
    test('從現在往回推 N 天', () {
      final now = DateTime(2026, 11, 27, 10, 20);
      final r = resolvePeriod(const RecentPeriod(days: 7), now);
      expect(r.start, DateTime(2026, 11, 20, 10, 20));
      expect(r.end, now);
      expect(r.effectiveEnd(now), now);
    });

    test('可以跨月、跨年', () {
      final now = DateTime(2026, 1, 3, 0, 0);
      final r = resolvePeriod(const RecentPeriod(days: 10), now);
      expect(r.start, DateTime(2025, 12, 24));
    });

    test('1 天就是 24 小時前', () {
      final now = DateTime.utc(2026, 11, 27, 12);
      final r = resolvePeriod(const RecentPeriod(days: 1), now);
      expect(now.difference(r.start), const Duration(days: 1));
    });
  });

  group('固定區間', () {
    final spec = FixedPeriod(
      start: DateTime(2026, 11, 1, 8),
      end: DateTime(2026, 11, 10, 18),
    );

    test('原樣回傳；結束時間已過就用結束時間', () {
      final now = DateTime(2026, 11, 27);
      final r = resolvePeriod(spec, now);
      expect(r.start, DateTime(2026, 11, 1, 8));
      expect(r.end, DateTime(2026, 11, 10, 18));
      expect(r.effectiveEnd(now), DateTime(2026, 11, 10, 18));
    });

    test('進行中的區間只算到現在', () {
      final now = DateTime(2026, 11, 5);
      expect(resolvePeriod(spec, now).effectiveEnd(now), now);
    });

    test('還沒開始的區間是空的', () {
      final now = DateTime(2026, 10, 1);
      expect(resolvePeriod(spec, now).isEmptyAt(now), isTrue);
    });
  });

  group('資料可能不完整', () {
    final now = DateTime(2026, 11, 27, 12);

    test('開始時間早於 90 天前 → 不完整', () {
      expect(
        isPossiblyIncomplete(now.subtract(const Duration(days: 91)), now),
        isTrue,
      );
    });

    test('剛好 90 天前 → 還在保留範圍內', () {
      expect(
        isPossiblyIncomplete(now.subtract(const Duration(days: 90)), now),
        isFalse,
      );
    });

    test('最近的開始時間 → 沒問題', () {
      expect(
        isPossiblyIncomplete(now.subtract(const Duration(days: 3)), now),
        isFalse,
      );
    });
  });
}
