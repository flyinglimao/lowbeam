import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/data/native_api.dart';
import 'package:lowbeam/l10n/l10n.dart';
import 'package:lowbeam/models/watch_config.dart';
import 'package:lowbeam/state/app_controller.dart';

import 'fakes.dart';

void main() {
  final zh = lookupAppLocalizations(const Locale('zh', 'TW'));
  final now = DateTime(2026, 11, 26, 12);

  WatchConfig config(
    String id, {
    SimSelection sim = const SimSelection.all(),
  }) => WatchConfig(
    id: id,
    name: id,
    period: const BillingPeriod(day: 1, hour: 0, minute: 0),
    sim: sim,
  );

  AppController make(FakeNativeApi api, MemoryConfigStore store) =>
      AppController(api: api, store: store, clock: () => now);

  test('啟動時載入設定並查詢每一組', () async {
    final api = FakeNativeApi();
    final c = make(
      api,
      MemoryConfigStore(configs: [config('a'), config('b')], onboarded: true),
    );
    await c.init();

    expect(api.queries, hasLength(2));
    final q = api.queries.first;
    expect(q.start, DateTime(2026, 11, 1));
    expect(q.end, now); // 尚未結束的區間只查到現在
    final result = c.cardFor(c.configs.first).result;
    expect(result, isA<UsageOk>());
    expect((result! as UsageOk).total, 3500000000);
    expect(c.lastUpdated, now);
    expect(c.needsPermissionGate, isFalse);
  });

  test('第一次打開要顯示權限引導，完成後不再顯示', () async {
    final api = FakeNativeApi();
    final store = MemoryConfigStore();
    final c = make(api, store);
    await c.init();
    expect(c.needsPermissionGate, isTrue);

    await c.completeOnboarding();
    expect(c.needsPermissionGate, isFalse);
    expect(store.onboarded, isTrue);
  });

  test('缺少必要權限時，就算以前引導過也要再顯示', () async {
    final api = FakeNativeApi()
      ..permissions = const PermissionState(
        usageAccess: false,
        phoneState: true,
        shizuku: ShizukuStatus.notInstalled,
      );
    final c = make(api, MemoryConfigStore(onboarded: true));
    await c.init();
    expect(c.needsPermissionGate, isTrue);
    expect(api.queries, isEmpty, reason: '沒有權限時不查詢');
  });

  test('原生回報錯誤時，卡片保留原因', () async {
    final api = FakeNativeApi()
      ..onQuery = ((_) => const UsageFailure(
        code: UsageErrorCode.shizukuRequired,
        shizuku: ShizukuStatus.notRunning,
      ));
    final sim = config(
      'a',
      sim: const SimSelection.specific(key: 'k', label: 'SIM 1'),
    );
    final c = make(api, MemoryConfigStore(configs: [sim], onboarded: true));
    await c.init();

    final result = c.cardFor(sim).result;
    expect(result, isA<UsageFailure>());
    expect((result! as UsageFailure).code, UsageErrorCode.shizukuRequired);
    // 查詢條件原封不動送到原生：指定 SIM 就是指定 SIM，不會被改成全部。
    expect(api.queries.single.sim.specific, isTrue);
    expect(api.queries.single.sim.key, 'k');
  });

  test('查詢丟出例外時轉成失敗結果，不會讓整個重新整理壞掉', () async {
    final api = FakeNativeApi()..onQuery = ((_) => throw StateError('boom'));
    final c = make(
      api,
      MemoryConfigStore(configs: [config('a')], onboarded: true),
    );
    await c.init();
    final result = c.cardFor(c.configs.single).result;
    expect(result, isA<UsageFailure>());
    expect(c.refreshing, isFalse);
  });

  test('固定區間還沒開始就不用查詢，直接是 0', () async {
    final api = FakeNativeApi();
    final future = WatchConfig(
      id: 'f',
      name: 'f',
      period: FixedPeriod(
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 5),
      ),
    );
    final c = make(api, MemoryConfigStore(configs: [future], onboarded: true));
    await c.init();
    expect(api.queries, isEmpty);
    expect((c.cardFor(future).result! as UsageOk).total, 0);
  });

  test('新增、修改、複製、刪除都會存起來', () async {
    final api = FakeNativeApi();
    final store = MemoryConfigStore(onboarded: true);
    final c = make(api, store);
    await c.init();

    await c.upsert(config('a'));
    expect(store.configs.map((e) => e.id), ['a']);

    await c.upsert(config('a').copyWith(name: '改名'));
    expect(store.configs.single.name, '改名');

    final copy = await c.duplicate('a', copyName: (n) => '$n 複本');
    expect(copy, isNotNull);
    expect(copy!.id, isNot('a'));
    expect(copy.name, '改名 複本');
    expect(store.configs.map((e) => e.id), ['a', copy.id]);

    await c.remove('a');
    expect(store.configs.map((e) => e.id), [copy.id]);
  });

  test('重新整理進行中又被呼叫，會補跑一次且不會同時跑兩輪', () async {
    final api = FakeNativeApi();
    final c = make(
      api,
      MemoryConfigStore(configs: [config('a')], onboarded: true),
    );
    await c.init();
    api.queries.clear();

    final first = c.refresh();
    final second = c.refresh();
    await Future.wait([first, second]);
    await Future<void>.delayed(Duration.zero);
    expect(api.queries.length, 2);
    expect(c.refreshing, isFalse);
  });

  group('已儲存的 SIM', () {
    const sim = SavedSim(id: 's1', name: '日本主卡', imsi: '440101234567890');
    WatchConfig withSim(String id) => config(id, sim: SimSelection.saved(sim));

    test('設定參照 SIM 清單，查詢時才換成 IMSI', () async {
      final api = FakeNativeApi();
      final store = MemoryConfigStore(
        configs: [withSim('a'), withSim('b')],
        sims: [sim],
        onboarded: true,
      );
      final c = make(api, store);
      await c.init();
      expect(api.queries, hasLength(2));
      expect(api.queries.every((q) => q.sim.imsi == '440101234567890'), isTrue);
      // 設定檔裡沒有 IMSI。
      expect(store.configs.every((e) => e.sim.imsi == null), isTrue);
    });

    test('改 SIM 清單裡的 IMSI，所有參照它的設定一起生效', () async {
      final api = FakeNativeApi();
      final c = make(
        api,
        MemoryConfigStore(
          configs: [withSim('a'), withSim('b')],
          sims: [sim],
          onboarded: true,
        ),
      );
      await c.init();
      api.queries.clear();
      await c.updateSavedSim(
        sim.copyWith(name: '新名字', imsi: '440109999999999'),
      );
      await c.refresh();
      expect(api.queries.every((q) => q.sim.imsi == '440109999999999'), isTrue);
      expect(c.simLabel(c.configs.first.sim, zh), '新名字');
    });

    test('SIM 被刪掉：顯示已刪除，而且不會退回全部 SIM 去查', () async {
      final api = FakeNativeApi();
      final c = make(
        api,
        MemoryConfigStore(
          configs: [withSim('a')],
          sims: [sim],
          onboarded: true,
        ),
      );
      await c.init();
      api.queries.clear();
      await c.removeSavedSim('s1');
      await c.refresh();
      final result = c.cardFor(c.configs.single).result;
      expect(result, isA<UsageFailure>());
      expect((result! as UsageFailure).detail, kSavedSimDeleted);
      expect(api.queries, isEmpty);
    });

    test('相同 IMSI 不會重複新增', () async {
      final c = make(
        FakeNativeApi(),
        MemoryConfigStore(sims: [sim], onboarded: true),
      );
      await c.init();
      final again = await c.addSavedSim(name: '別名', imsi: '440101234567890');
      expect(again.id, 's1');
      expect(c.savedSims, hasLength(1));
    });

    test('舊版直接存在設定裡的 IMSI 會搬進 SIM 清單', () async {
      final legacy = config('a', sim: SimSelection.manual('440101234567890'));
      final store = MemoryConfigStore(
        configs: [
          legacy,
          config('b', sim: SimSelection.manual('440101234567890')),
        ],
        onboarded: true,
      );
      final c = make(FakeNativeApi(), store);
      await c.init();
      expect(c.savedSims, hasLength(1), reason: '相同 IMSI 只存一份');
      expect(c.savedSims.single.imsi, '440101234567890');
      expect(
        store.configs.every(
          (e) => e.sim.savedId == c.savedSims.single.id && e.sim.imsi == null,
        ),
        isTrue,
      );
      expect(store.sims, hasLength(1));
    });
  });

  test('設定指定了時區：查詢區間依該時區的帳單週期計算', () async {
    final api = FakeNativeApi();
    final tokyo = config('t').copyWith(utcOffsetMinutes: 540);
    final c = AppController(
      api: api,
      store: MemoryConfigStore(configs: [tokyo], onboarded: true),
      clock: () => DateTime.utc(2026, 11, 26, 15, 30), // 日本時間 11/27 00:30
    );
    await c.init();
    final q = api.queries.single;
    expect(q.start.toUtc(), DateTime.utc(2026, 10, 31, 15)); // 日本時間 11/01 00:00
    expect(q.end.toUtc(), DateTime.utc(2026, 11, 26, 15, 30));
  });

  test('流量單位預設 1024，切換後會存起來', () async {
    final store = MemoryConfigStore(onboarded: true);
    final c = make(FakeNativeApi(), store);
    await c.init();
    expect(c.unitBase, 1024);
    await c.setUnitBase(1000);
    expect(store.unitBase, 1000);
    final again = make(FakeNativeApi(), store);
    await again.init();
    expect(again.unitBase, 1000);
  });

  test('重新整理與刪除設定後會通知桌面 widget', () async {
    final api = FakeNativeApi();
    final c = make(
      api,
      MemoryConfigStore(configs: [config('a')], onboarded: true),
    );
    await c.init();
    expect(api.widgetUpdates, greaterThanOrEqualTo(1));
    final before = api.widgetUpdates;
    await c.remove('a');
    expect(api.widgetUpdates, before + 1);
  });

  test('重新整理與刪除設定後會通知原生端同步額度提醒', () async {
    final api = FakeNativeApi();
    final c = make(
      api,
      MemoryConfigStore(configs: [config('a')], onboarded: true),
    );
    await c.init();
    expect(api.alertSyncs, greaterThanOrEqualTo(1));
    var before = api.alertSyncs;
    await c.remove('a');
    expect(api.alertSyncs, before + 1);
    before = api.alertSyncs;
    await c.upsert(config('b'));
    await pumpEventQueue();
    expect(api.alertSyncs, greaterThan(before));
  });

  test('Wi-Fi 設定不帶漫遊與 SIM 條件，查詢指定 Wi-Fi', () async {
    const config = WatchConfig(
      id: 'w',
      name: 'wifi',
      period: RecentPeriod(days: 7),
      network: NetworkKind.wifi,
      roaming: RoamingMode.only,
      sim: SimSelection.specific(key: 'saved:s', label: 'x', savedId: 's'),
    );
    expect(config.roaming, RoamingMode.all);
    expect(config.sim, const SimSelection.all());
    expect(WatchConfig.fromJson(config.toJson()), config);

    final api = FakeNativeApi();
    final c = AppController(
      api: api,
      store: MemoryConfigStore(configs: [config], onboarded: true),
    );
    await c.init();
    expect(api.queries.single.toArgs()['network'], 'wifi');
    expect(c.configsUsingSim('s'), 0);
  });

  test('舊版沒有 network 欄位的設定當成行動網路', () {
    final old = const WatchConfig(
      id: 'o',
      name: 'old',
      period: RecentPeriod(days: 7),
      roaming: RoamingMode.only,
    ).toJson()..remove('network');
    final parsed = WatchConfig.fromJson(old);
    expect(parsed.network, NetworkKind.mobile);
    expect(parsed.roaming, RoamingMode.only);
  });
}
