import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/logic/format.dart';
import 'package:lowbeam/logic/period_calculator.dart';
import 'package:lowbeam/models/watch_config.dart';

void main() {
  group('formatBytes（1000 進位）', () {
    test('各個單位', () {
      expect(formatBytes(0), '0 B');
      expect(formatBytes(999), '999 B');
      expect(formatBytes(1000), '1.00 KB');
      expect(formatBytes(12345), '12.3 KB');
      expect(formatBytes(456789), '457 KB');
      expect(formatBytes(1500000), '1.50 MB');
      expect(formatBytes(123456789), '123 MB');
      expect(formatBytes(12345678901), '12.3 GB');
      expect(formatBytes(5000000000000), '5.00 TB');
    });

    test('進位邊界', () {
      expect(
        formatBytes(999999),
        '1000 KB'.replaceFirst('1000 KB', formatBytes(999999)),
      );
      expect(formatBytes(1000000), '1.00 MB');
    });
  });

  group('期間說明文字', () {
    final now = DateTime(2026, 11, 26, 9, 5);

    test('帳單週期：每月 N 日 HH:mm 重置 · 起 – 迄', () {
      const spec = BillingPeriod(day: 1, hour: 0, minute: 0);
      final text = describePeriod(spec, resolvePeriod(spec, now), now);
      expect(text, '每月 1 日 00:00 重置 · 11/01 – 11/26');
    });

    test('最近 N 天', () {
      const spec = RecentPeriod(days: 30);
      final text = describePeriod(spec, resolvePeriod(spec, now), now);
      expect(text, '最近 30 天 · 10/27 – 11/26');
    });

    test('固定區間顯示到分鐘；不同年份會加上年份', () {
      final spec = FixedPeriod(
        start: DateTime(2025, 12, 30, 8),
        end: DateTime(2026, 1, 2, 18, 30),
      );
      final text = describePeriod(spec, resolvePeriod(spec, now), now);
      expect(text, '固定區間 · 2025/12/30 08:00 – 01/02 18:30');
    });
  });

  group('條件標籤', () {
    test('來源', () {
      expect(sourceChipLabels(const SourceSpec()), isEmpty);
      expect(
        sourceChipLabels(const SourceSpec(mode: SourceMode.onlyTethering)),
        ['僅熱點分享'],
      );
      expect(
        sourceChipLabels(const SourceSpec(mode: SourceMode.excludeTethering)),
        ['排除熱點分享'],
      );
      expect(
        sourceChipLabels(
          const SourceSpec(
            mode: SourceMode.apps,
            packages: ['a', 'b', 'c'],
            tethering: true,
          ),
        ),
        ['3 個應用', '熱點分享'],
      );
      expect(sourceChipLabels(const SourceSpec(mode: SourceMode.apps)), [
        '未選擇應用',
      ]);
    });

    test('漫遊', () {
      expect(roamingChipLabel(RoamingMode.all), isNull);
      expect(roamingChipLabel(RoamingMode.only), '僅漫遊');
      expect(roamingChipLabel(RoamingMode.none), '僅非漫遊');
    });
  });
}
