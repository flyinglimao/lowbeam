import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/data/config_store.dart';
import 'package:lowbeam/l10n/l10n.dart';
import 'package:lowbeam/logic/format.dart';
import 'package:lowbeam/logic/period_calculator.dart';
import 'package:lowbeam/logic/time_zone.dart';
import 'package:lowbeam/models/watch_config.dart';

void main() {
  final zh = lookupAppLocalizations(const Locale('zh', 'TW'));
  final en = lookupAppLocalizations(const Locale('en'));
  const jst = Duration(hours: 9);
  const billing = BillingPeriod(day: 1, hour: 0, minute: 0);

  // 比較時間點用 UTC，這樣不管測試機器在哪個時區結果都一樣。
  void expectInstant(DateTime actual, DateTime expectedUtc) =>
      expect(actual.toUtc(), expectedUtc, reason: '實際 ${actual.toUtc()}');

  group('時區換算', () {
    test('牆上時間與時間點互相轉換', () {
      final instant = DateTime.utc(2026, 11, 26, 15, 30);
      final wall = toZoneWall(instant, jst);
      expect(
        [wall.year, wall.month, wall.day, wall.hour, wall.minute],
        [2026, 11, 27, 0, 30],
      );
      expectInstant(fromZoneWall(wall, jst), instant);
    });

    test('負的偏移', () {
      const est = Duration(hours: -5);
      final instant = DateTime.utc(2026, 11, 26, 3);
      final wall = toZoneWall(instant, est);
      expect([wall.day, wall.hour], [25, 22]);
      expectInstant(fromZoneWall(wall, est), instant);
    });

    test('半小時偏移的標示', () {
      expect(offsetLabel(330), 'UTC+05:30');
      expect(offsetLabel(-210), 'UTC-03:30');
      expect(zoneChoiceLabel(540, zh), 'UTC+09:00（日本、韓國）');
      expect(zoneChoiceLabel(540, en), 'UTC+09:00 (Japan, South Korea)');
      expect(zoneChoiceLabel(60, zh), 'UTC+01:00');
    });

    test('選項包含日本與台灣', () {
      expect(kOffsetChoicesMinutes, containsAll([480, 540]));
    });
  });

  group('帳單週期依指定時區計算', () {
    test('日本時間 11/27 00:30 → 這一期從日本時間 11/01 00:00 開始', () {
      final r = resolvePeriod(
        billing,
        DateTime.utc(2026, 11, 26, 15, 30),
        zoneOffset: jst,
      );
      expectInstant(r.start, DateTime.utc(2026, 10, 31, 15));
      expectInstant(r.end, DateTime.utc(2026, 11, 30, 15));
    });

    test('正好跨過日本時間 12/01 00:00 的那一刻，新的一期開始', () {
      final at = resolvePeriod(
        billing,
        DateTime.utc(2026, 11, 30, 15),
        zoneOffset: jst,
      );
      expectInstant(at.start, DateTime.utc(2026, 11, 30, 15));
      expectInstant(at.end, DateTime.utc(2026, 12, 31, 15));

      final before = resolvePeriod(
        billing,
        DateTime.utc(2026, 11, 30, 14, 59),
        zoneOffset: jst,
      );
      expectInstant(before.start, DateTime.utc(2026, 10, 31, 15));
    });

    test('同一個瞬間，日本與台灣算出的這一期不同（差一小時）', () {
      final now = DateTime.utc(
        2026,
        11,
        30,
        15,
        30,
      ); // 日本 12/01 00:30、台灣 11/30 23:30
      final tokyo = resolvePeriod(billing, now, zoneOffset: jst);
      final taipei = resolvePeriod(
        billing,
        now,
        zoneOffset: const Duration(hours: 8),
      );
      expectInstant(tokyo.start, DateTime.utc(2026, 11, 30, 15));
      expectInstant(taipei.start, DateTime.utc(2026, 10, 31, 16));
    });

    test('31 日在二月用月底（指定時區）', () {
      const spec = BillingPeriod(day: 31, hour: 0, minute: 0);
      final r = resolvePeriod(
        spec,
        DateTime.utc(2026, 2, 27, 15, 30),
        zoneOffset: jst,
      );
      expectInstant(r.start, DateTime.utc(2026, 2, 27, 15)); // 日本 2/28 00:00
      expectInstant(r.end, DateTime.utc(2026, 3, 30, 15)); // 日本 3/31 00:00
    });

    test('跨年', () {
      final r = resolvePeriod(
        const BillingPeriod(day: 15, hour: 8, minute: 30),
        DateTime.utc(2026, 1, 5),
        zoneOffset: jst,
      );
      expectInstant(
        r.start,
        DateTime.utc(2025, 12, 14, 23, 30),
      ); // 日本 2025/12/15 08:30
      expectInstant(r.end, DateTime.utc(2026, 1, 14, 23, 30));
    });

    test('沒指定時區時行為和以前一樣（裝置時區）', () {
      final now = DateTime(2026, 11, 26, 15, 30);
      final r = resolvePeriod(billing, now);
      expect(r.start, DateTime(2026, 11, 1));
      expect(r.end, DateTime(2026, 12, 1));
    });

    test('最近 N 天與時區無關', () {
      final now = DateTime.utc(2026, 11, 26, 15);
      final a = resolvePeriod(const RecentPeriod(days: 7), now);
      final b = resolvePeriod(
        const RecentPeriod(days: 7),
        now,
        zoneOffset: jst,
      );
      expect(a, b);
    });
  });

  group('顯示與儲存', () {
    test('卡片上的日期依指定時區顯示，並標示時區', () {
      final now = DateTime.utc(2026, 11, 26, 15, 30);
      final resolved = resolvePeriod(billing, now, zoneOffset: jst);
      expect(
        describePeriod(billing, resolved, now, zh, zoneOffset: jst),
        '每月 1 日 00:00 重置 · 11/01 – 11/27（UTC+09:00）',
      );
    });

    test('固定區間顯示指定時區的牆上時間', () {
      final spec = FixedPeriod(
        start: DateTime.utc(2026, 11, 10),
        end: DateTime.utc(2026, 11, 15, 13),
      );
      final now = DateTime.utc(2026, 11, 26);
      final text = describePeriod(
        spec,
        resolvePeriod(spec, now),
        now,
        zh,
        zoneOffset: jst,
      );
      expect(text, '固定區間 · 11/10 09:00 – 11/15 22:00（UTC+09:00）');
    });

    test('時區可以存取；沒設定就是裝置時區', () {
      const withZone = WatchConfig(
        id: 'a',
        name: 'n',
        period: BillingPeriod(day: 1, hour: 0, minute: 0),
        utcOffsetMinutes: 540,
      );
      final back = decodeConfigs(encodeConfigs([withZone])).single;
      expect(back.utcOffsetMinutes, 540);
      expect(back.zoneOffset, jst);

      final device = withZone.copyWith(useDeviceZone: true);
      expect(device.utcOffsetMinutes, isNull);
      expect(device.zoneOffset, isNull);
      expect(device.toJson().containsKey('utcOffsetMinutes'), isFalse);
      expect(
        decodeConfigs(encodeConfigs([device])).single.utcOffsetMinutes,
        isNull,
      );
    });

    test('舊資料沒有時區欄位也能載入', () {
      expect(
        WatchConfig.fromJson({'id': 'x', 'name': 'n'}).utcOffsetMinutes,
        isNull,
      );
    });

    test('不合理的偏移會被限制在範圍內', () {
      expect(
        WatchConfig.fromJson({'utcOffsetMinutes': 99999}).utcOffsetMinutes,
        840,
      );
    });
  });
}
