import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/data/config_store.dart';
import 'package:lowbeam/logic/imsi.dart';
import 'package:lowbeam/models/watch_config.dart';

void main() {
  test('normalizeImsi 去掉空白與連字號', () {
    expect(normalizeImsi(' 440-10 1234567890\n'), '440101234567890');
  });

  test('isPlausibleImsi 需要 14–15 位數字', () {
    expect(isPlausibleImsi('440101234567890'), isTrue);
    expect(isPlausibleImsi('46692123456789'), isTrue);
    expect(isPlausibleImsi('4401012345678'), isFalse);
    expect(isPlausibleImsi('4401012345678901'), isFalse);
    expect(isPlausibleImsi('44010123456789a'), isFalse);
    expect(isPlausibleImsi(''), isFalse);
  });

  test('標示只露出最後 4 碼', () {
    expect(imsiLabel('440101234567890'), 'IMSI …7890');
  });

  test('手動輸入的 SIM 設定可以存取，並保留 IMSI', () {
    final c = WatchConfig(
      id: 'x',
      name: 'n',
      period: const RecentPeriod(days: 30),
      sim: SimSelection.manual('440101234567890'),
    );
    final back = decodeConfigs(encodeConfigs([c])).single;
    expect(back.sim.specific, isTrue);
    expect(back.sim.isManual, isTrue);
    expect(back.sim.imsi, '440101234567890');
    expect(back.sim, c.sim);
  });

  test('Shizuku 選的 SIM 不帶 IMSI 原值', () {
    const sim = SimSelection.specific(key: 'imsi-sha256:abc', label: 'SIM 1');
    expect(sim.toJson().containsKey('imsi'), isFalse);
    expect(sim.isManual, isFalse);
  });
}
