import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/logic/period_calculator.dart';
import 'package:lowbeam/logic/plan_link.dart';
import 'package:lowbeam/models/watch_config.dart';

void main() {
  // 指定偏移的案例用 UTC 時間比較，結果和執行測試的機器時區無關。
  const jst = Duration(hours: 9);

  group('每 N 天', () {
    ResolvedPeriod at(DateTime now, int days) => resolvePeriod(
      // 起算：日本時間 12/01 00:00
      CyclePeriod(days: days, start: DateTime.utc(2026, 11, 30, 15)),
      now,
      zoneOffset: jst,
    );

    test('每天：重置前後各屬於不同的一期', () {
      final before = at(DateTime.utc(2026, 12, 3, 14, 59), 1);
      expect(before.start.toUtc(), DateTime.utc(2026, 12, 2, 15));
      expect(before.end.toUtc(), DateTime.utc(2026, 12, 3, 15));
      final onReset = at(DateTime.utc(2026, 12, 3, 15), 1);
      expect(onReset.start.toUtc(), DateTime.utc(2026, 12, 3, 15));
    });

    test('每 7 天、跨月', () {
      final p = at(DateTime.utc(2027, 1, 1, 3), 7);
      expect(p.start.toUtc(), DateTime.utc(2026, 12, 28, 15));
      expect(p.end.toUtc(), DateTime.utc(2027, 1, 4, 15));
    });

    test('起算時間不是整點日界：啟用後每 24 小時', () {
      final spec = CyclePeriod(
        days: 1,
        start: DateTime.utc(2026, 12, 1, 5, 30),
      );
      final p = resolvePeriod(
        spec,
        DateTime.utc(2026, 12, 3, 5, 29),
        zoneOffset: Duration.zero,
      );
      expect(p.start.toUtc(), DateTime.utc(2026, 12, 2, 5, 30));
    });

    test('還沒到起算時間：查詢區間是空的', () {
      final now = DateTime.utc(2026, 11, 20);
      final p = at(now, 3);
      expect(p.start.toUtc(), DateTime.utc(2026, 11, 30, 15));
      expect(p.isEmptyAt(now), isTrue);
    });
  });

  group('額度', () {
    test('進位跟著流量單位設定', () {
      expect(quotaBytes('1GB', 1024), 1073741824);
      expect(quotaBytes('1GB', 1000), 1000000000);
      expect(quotaBytes('1.5MB', 1000), 1500000);
    });

    test('不合法的值一律忽略', () {
      for (final bad in ['', '0GB', '-1GB', '1TB', '1', 'GB', '1.234GB', 5]) {
        expect(parseQuota(bad), isNull, reason: '$bad');
      }
    });

    test('設定存讀後保留週期與額度', () {
      final config = WatchConfig(
        id: 'a',
        name: 'trip',
        period: CyclePeriod(days: 2, start: DateTime(2026, 12, 1, 8)),
        quota: '500MB',
      );
      expect(WatchConfig.fromJson(config.toJson()), config);
      expect(
        WatchConfig.fromJson({...config.toJson(), 'quota': 'lots'}).quota,
        isNull,
      );
    });
  });

  group('分享連結', () {
    final now = DateTime.utc(2026, 12, 3, 12);
    WatchConfig? parse(String fragment) =>
        parsePlanLink('$kPlanLinkBase#$fragment', now);

    test('每天 1 GB、日本時間', () {
      final c = parse(
        'v=1&name=Japan%205%20days&every=1&quota=1GB&tz=%2B09:00',
      )!;
      expect(c.name, 'Japan 5 days');
      expect(c.quota, '1GB');
      expect(c.utcOffsetMinutes, 540);
      expect(c.sim.specific, isFalse);
      final period = c.period as CyclePeriod;
      // 現在是日本時間 21:00，起算是今天 00:00。
      expect(period.start.toUtc(), DateTime.utc(2026, 12, 2, 15));
    });

    test('今天的重置時刻還沒到時，從昨天起算', () {
      final c = parse('v=1&every=1&time=23:00&tz=%2B00:00')!;
      expect(
        (c.period as CyclePeriod).start.toUtc(),
        DateTime.utc(2026, 12, 2, 23),
      );
    });

    test('lowbeam:// 也接受', () {
      expect(parsePlanLink('lowbeam://add#v=1&monthly=15', now), isNotNull);
    });

    test('任何看不懂或不合法的內容都整個拒絕', () {
      for (final bad in [
        'every=1', // 沒有版本
        'v=2&every=1',
        'v=1', // 沒有期間
        'v=1&every=1&monthly=1', // 兩種期間
        'v=1&every=0',
        'v=1&every=99999',
        'v=1&monthly=32',
        'v=1&every=1&time=24:00',
        'v=1&every=1&quota=abc',
        'v=1&every=1&network=satellite',
        'v=1&every=1&roaming=',
        'v=1&every=1&source=apps',
        'v=1&every=1&tz=%2B09:17', // 不在時區選單裡
        'v=1&every=1&name=%E0%A4%A',
        'v=1&every=1&name=${'x' * 1100}',
      ]) {
        expect(parse(bad), isNull, reason: bad);
      }
      for (final other in [
        'https://evil.example/add#v=1&every=1',
        'https://lowbeam.limaois.me/other#v=1&every=1',
        'http://lowbeam.limaois.me/add#v=1&every=1',
        'lowbeam://delete#v=1&every=1',
        'not a link',
      ]) {
        expect(parsePlanLink(other, now), isNull, reason: other);
      }
    });

    test('名稱去掉控制字元並限制長度；SIM 之類的多餘欄位不理會', () {
      final c = parse('v=1&every=1&imsi=466920000000000&name=a%0Ab%E2%80%AEc')!;
      expect(c.name, 'abc');
      expect(c.sim.specific, isFalse);
      expect(parse('v=1&every=1&name=${'y' * 60}')!.name, hasLength(40));
    });

    test('產生的連結可以讀回同樣的條件，而且不帶 SIM 和指定應用', () {
      final config = WatchConfig(
        id: 'a',
        name: '日本 5 天 & more',
        period: const BillingPeriod(day: 5, hour: 9, minute: 30),
        roaming: RoamingMode.only,
        source: const SourceSpec(mode: SourceMode.apps, packages: ['a.b']),
        sim: SimSelection.manual('466920123456789'),
        utcOffsetMinutes: -210,
        quota: '2.5GB',
      );
      final link = buildPlanLink(config, now)!;
      expect(link, isNot(contains('466920')));
      expect(link, isNot(contains('a.b')));
      expect(planLinkDropsConditions(config), isTrue);
      final back = parsePlanLink(link, now)!;
      expect(back.name, config.name);
      expect(back.period, config.period);
      expect(back.roaming, config.roaming);
      expect(back.utcOffsetMinutes, -210);
      expect(back.quota, '2.5GB');
      expect(back.id, isNot(config.id));
    });

    test('固定區間不能分享', () {
      final config = WatchConfig(
        id: 'a',
        name: '',
        period: FixedPeriod(start: now, end: now.add(const Duration(days: 1))),
      );
      expect(buildPlanLink(config, now), isNull);
    });
  });
}
