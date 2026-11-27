import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/data/config_store.dart';
import 'package:lowbeam/models/watch_config.dart';

void main() {
  final full = WatchConfig(
    id: 'abc',
    name: '旅遊漫遊',
    period: FixedPeriod(
      start: DateTime(2026, 11, 1, 8),
      end: DateTime(2026, 11, 10, 18, 30),
    ),
    roaming: RoamingMode.only,
    source: const SourceSpec(
      mode: SourceMode.apps,
      packages: ['com.a', 'com.b'],
      tethering: true,
      removed: true,
    ),
    sim: const SimSelection.specific(
      key: '8981100000000000001',
      label: 'SIM 1 · Docomo',
    ),
  );

  test('JSON 往返後內容相同', () {
    final decoded = decodeConfigs(encodeConfigs([full]));
    expect(decoded, [full]);
  });

  test('三種期間都能往返', () {
    for (final spec in <PeriodSpec>[
      FixedPeriod(start: DateTime(2026, 1, 1), end: DateTime(2026, 2, 1)),
      const BillingPeriod(day: 31, hour: 23, minute: 59),
      const RecentPeriod(days: 30),
    ]) {
      final c = WatchConfig(id: 'x', name: 'n', period: spec);
      expect(decodeConfigs(encodeConfigs([c])).single.period, spec);
    }
  });

  test('指定應用以 package name 儲存，不含 UID', () {
    final json = jsonEncode(full.toJson());
    expect(json, contains('com.a'));
    expect(json.toLowerCase(), isNot(contains('uid')));
    expect(full.source.toJson()['packages'], ['com.a', 'com.b']);
  });

  test('SIM 同時儲存識別碼與顯示名稱', () {
    final sim = full.toJson()['sim']! as Map;
    expect(sim['key'], '8981100000000000001');
    expect(sim['label'], 'SIM 1 · Docomo');
    expect(sim['mode'], 'specific');
  });

  test('全部 SIM 不帶識別碼', () {
    const c = SimSelection.all();
    expect(c.toJson(), {'mode': 'all'});
    expect(c.specific, isFalse);
  });

  test('指定 SIM 但識別碼遺失時，不會被悄悄當成全部 SIM 以外的東西（退回 all 並重新選擇）', () {
    final sim = SimSelection.fromJson({'mode': 'specific', 'label': 'x'});
    expect(sim.specific, isFalse);
  });

  test('壞掉的 JSON 或空值回傳空清單', () {
    expect(decodeConfigs(null), isEmpty);
    expect(decodeConfigs(''), isEmpty);
    expect(decodeConfigs('{not json'), isEmpty);
    expect(decodeConfigs('[1,2,3]'), isEmpty);
    expect(decodeConfigs('{"configs": 5}'), isEmpty);
  });

  test('缺欄位或未知值使用預設值，不會丟例外', () {
    final decoded = decodeConfigs(
      jsonEncode({
        'version': 1,
        'configs': [
          {
            'name': '舊資料',
            'roaming': '???',
            'period': {'type': 'wat'},
            'source': {
              'mode': 'wat',
              'packages': ['ok', 3, null],
            },
          },
          'garbage',
        ],
      }),
    );
    expect(decoded, hasLength(1));
    final c = decoded.single;
    expect(c.id, isNotEmpty);
    expect(c.roaming, RoamingMode.all);
    expect(c.period, const BillingPeriod(day: 1, hour: 0, minute: 0));
    expect(c.source.mode, SourceMode.all);
    expect(c.source.packages, ['ok']);
  });

  test('帳單週期的數字會被限制在合法範圍', () {
    final p = PeriodSpec.fromJson({
      'type': 'billing',
      'day': 99,
      'hour': -3,
      'minute': 70,
    }) as BillingPeriod;
    expect([p.day, p.hour, p.minute], [31, 0, 59]);
    final r =
        PeriodSpec.fromJson({'type': 'recent', 'days': 0}) as RecentPeriod;
    expect(r.days, 1);
  });

  test('id 不重複', () {
    final ids = {for (var i = 0; i < 200; i++) WatchConfig.newId()};
    expect(ids, hasLength(200));
  });

  test('copyWith 保留沒改的欄位', () {
    final c = full.copyWith(name: '新名字');
    expect(c.name, '新名字');
    expect(c.source, full.source);
    expect(c.sim, full.sim);
    expect(c.id, full.id);
  });
}
