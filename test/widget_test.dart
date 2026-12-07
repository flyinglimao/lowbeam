import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/app.dart';
import 'package:lowbeam/app_info.dart';
import 'package:lowbeam/data/native_api.dart';
import 'package:lowbeam/l10n/l10n.dart';
import 'package:lowbeam/logic/plan_link.dart';
import 'package:lowbeam/models/watch_config.dart';
import 'package:lowbeam/state/app_controller.dart';
import 'package:lowbeam/ui/widgets/usage_card.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  final now = DateTime(2026, 11, 26, 12);
  final dialogFields = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(TextField),
  );
  final nameField = dialogFields.first;
  final imsiField = dialogFields.last;

  Future<AppController> pump(
    WidgetTester tester, {
    FakeNativeApi? api,
    List<WatchConfig> configs = const [],
    List<SavedSim> sims = const [],
    bool onboarded = true,
    Locale? locale = kTraditionalChinese,
  }) async {
    // 夠高的螢幕，ListView 才會把整頁都建出來。
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    final controller = AppController(
      api: api ?? FakeNativeApi(),
      store: MemoryConfigStore(
        configs: configs,
        sims: sims,
        onboarded: onboarded,
      ),
      clock: () => now,
    );
    await tester.pumpWidget(LowbeamApp(controller: controller, locale: locale));
    await tester.pumpAndSettle();
    return controller;
  }

  Future<void> openAdvanced(WidgetTester tester) async {
    final tile = find.byType(ExpansionTile);
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }

  const monthly = WatchConfig(
    id: 'm',
    name: '本月帳單',
    period: BillingPeriod(day: 1, hour: 0, minute: 0),
  );

  testWidgets('第一次打開顯示權限引導', (tester) async {
    await pump(tester, onboarded: false);
    expect(find.text('開始之前'), findsOneWidget);
    expect(find.text('查看使用情況'), findsOneWidget);
    expect(find.text('電話'), findsOneWidget);
    expect(find.textContaining('Shizuku'), findsWidgets);
    // 引導頁不寫 API 名稱或權限代碼
    expect(find.textContaining('READ_PHONE_STATE'), findsNothing);
    expect(find.textContaining('PACKAGE_USAGE_STATS'), findsNothing);
    expect(find.textContaining('NetworkStats'), findsNothing);
    expect(find.text('開始使用'), findsOneWidget);
  });

  testWidgets('主畫面顯示卡片：名稱、期間、合計與上下傳、條件標籤', (tester) async {
    await pump(
      tester,
      configs: [
        monthly.copyWith(
          roaming: RoamingMode.only,
          source: const SourceSpec(
            mode: SourceMode.apps,
            packages: ['a', 'b', 'c'],
          ),
        ),
      ],
    );
    expect(find.text('本月帳單'), findsOneWidget);
    expect(find.text('每月 1 日 00:00 重置 · 11/01 – 11/26'), findsOneWidget);
    expect(find.text('3.26 GB'), findsOneWidget);
    expect(find.text('下載 2.79 GB'), findsOneWidget);
    expect(find.text('上傳 477 MB'), findsOneWidget);
    expect(find.text('全部 SIM'), findsOneWidget);
    expect(find.text('僅漫遊'), findsOneWidget);
    expect(find.text('3 個應用'), findsOneWidget);
    expect(find.text('新增設定'), findsOneWidget);
    expect(find.textContaining('最後更新'), findsOneWidget);
  });

  testWidgets('查不到時卡片顯示原因：需要 Shizuku', (tester) async {
    final api = FakeNativeApi()
      ..onQuery = ((_) => const UsageFailure(
        code: UsageErrorCode.shizukuRequired,
        shizuku: ShizukuStatus.notRunning,
      ));
    await pump(
      tester,
      api: api,
      configs: [
        monthly.copyWith(
          sim: const SimSelection.specific(key: 'k', label: 'SIM 2 · Mobile'),
        ),
      ],
    );
    expect(find.text('需要 Shizuku'), findsOneWidget);
    expect(find.textContaining('Shizuku 目前沒有在執行'), findsOneWidget);
    expect(find.text('SIM 2 · Mobile'), findsOneWidget);
    // 不會顯示任何流量數字（沒有偷偷退回全部 SIM）
    expect(find.textContaining('GB'), findsNothing);
  });

  testWidgets('查不到時卡片顯示原因：SIM 不在', (tester) async {
    final api = FakeNativeApi()
      ..onQuery = ((_) => const UsageFailure(code: UsageErrorCode.simMissing));
    await pump(
      tester,
      api: api,
      configs: [
        monthly.copyWith(
          sim: const SimSelection.specific(key: 'k', label: 'SIM 2 · Mobile'),
        ),
      ],
    );
    expect(find.text('找不到這張 SIM'), findsOneWidget);
  });

  testWidgets('開始時間早於 90 天前會標示資料可能不完整', (tester) async {
    await pump(
      tester,
      configs: [
        const WatchConfig(id: 'r', name: '半年', period: RecentPeriod(days: 180)),
      ],
    );
    expect(find.textContaining('資料可能不完整'), findsOneWidget);
  });

  testWidgets('空清單顯示引導文字', (tester) async {
    await pump(tester);
    expect(find.text('還沒有觀察設定'), findsOneWidget);
  });

  testWidgets('長按卡片可以複製或刪除', (tester) async {
    final controller = await pump(tester, configs: [monthly]);
    await tester.longPress(find.text('本月帳單'));
    await tester.pumpAndSettle();
    expect(find.text('複製'), findsOneWidget);
    expect(find.text('刪除'), findsOneWidget);

    await tester.tap(find.text('複製'));
    await tester.pumpAndSettle();
    expect(controller.configs, hasLength(2));

    await tester.longPress(find.text('本月帳單').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('刪除'));
    await tester.pumpAndSettle();
    expect(find.text('刪除這組設定？'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '刪除'));
    await tester.pumpAndSettle();
    expect(controller.configs, hasLength(1));
  });

  testWidgets('新增設定：沒有 Shizuku 時，指定 SIM 的選項停用並說明原因', (tester) async {
    final api = FakeNativeApi()
      ..sims = const [
        SimInfo(
          subscriptionId: 1,
          slotIndex: 0,
          displayName: 'Docomo',
          carrierName: 'NTT DOCOMO',
          key: null,
        ),
      ];
    await pump(tester, api: api);
    await tester.tap(find.text('新增設定').last);
    await tester.pumpAndSettle();
    await openAdvanced(tester);

    expect(find.text('流量來源'), findsOneWidget);
    expect(find.text('SIM 1 · Docomo'), findsOneWidget);
    expect(find.text('需要 Shizuku'), findsOneWidget);
    expect(find.textContaining('指定單一 SIM 需要 Shizuku'), findsOneWidget);

    final tile = tester.widget<RadioListTile<String>>(
      find.widgetWithText(RadioListTile<String>, 'SIM 1 · Docomo'),
    );
    expect(tile.enabled, isFalse);
  });

  testWidgets('新增設定：預設只有精簡欄位，名稱可以留空', (tester) async {
    final controller = await pump(tester);
    await tester.tap(find.text('新增設定').last);
    await tester.pumpAndSettle();
    expect(find.text('進階設定'), findsOneWidget);
    expect(find.text('流量來源'), findsNothing);
    expect(find.text('僅漫遊'), findsNothing);
    expect(find.textContaining('裝置時區'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, '儲存'));
    await tester.pumpAndSettle();
    expect(controller.configs.single.name, isEmpty);
    expect(find.text('未命名'), findsOneWidget);
  });

  testWidgets('編輯有進階條件的設定時，進階區塊自動展開', (tester) async {
    await pump(tester, configs: [monthly.copyWith(roaming: RoamingMode.only)]);
    await tester.tap(find.text('本月帳單'));
    await tester.pumpAndSettle();
    expect(find.text('流量來源'), findsOneWidget);
  });

  testWidgets('第一次通過權限引導會開精簡編輯器，返回就是略過', (tester) async {
    final controller = await pump(tester, onboarded: false);
    await tester.tap(find.text('開始使用'));
    await tester.pumpAndSettle();
    expect(find.text('進階設定'), findsOneWidget);
    expect(controller.onboarded, isTrue);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('還沒有觀察設定'), findsOneWidget);
    expect(controller.configs, isEmpty);
  });

  testWidgets('已經有設定時，通過權限引導直接回主畫面', (tester) async {
    await pump(tester, onboarded: false, configs: [monthly]);
    await tester.tap(find.text('開始使用'));
    await tester.pumpAndSettle();
    expect(find.text('本月帳單'), findsOneWidget);
    expect(find.text('進階設定'), findsNothing);
  });

  testWidgets('可以在選單切換語言，也能改回跟隨系統', (tester) async {
    final api = FakeNativeApi();
    final controller = await pump(
      tester,
      api: api,
      configs: [monthly],
      locale: null,
    );
    tester.platformDispatcher.localesTestValue = const [Locale('zh', 'TW')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpAndSettle();

    Future<void> choose(String menu, String option) async {
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
    }

    final updates = api.widgetUpdates;
    await choose('語言', 'English');
    expect(api.language, 'en');
    expect(find.text('New watch'), findsOneWidget);
    expect(api.widgetUpdates, greaterThan(updates), reason: 'widget 要跟著換語言');

    await choose('Language', '正體中文');
    expect(api.language, 'zh-TW');
    expect(find.text('新增設定'), findsOneWidget);

    await choose('語言', '跟隨系統');
    expect(api.language, '');
    expect(controller.language, '');
  });

  testWidgets('選擇應用：特殊項目固定在最上方，依用量排序，可以勾選', (tester) async {
    final api = FakeNativeApi()
      ..appUsage = const AppUsageResult(
        apps: [
          AppUsageEntry(
            uid: 10001,
            packages: [PackageRef(packageName: 'com.small', label: 'Small')],
            traffic: Traffic(rx: 1000, tx: 0),
          ),
          AppUsageEntry(
            uid: 10002,
            packages: [PackageRef(packageName: 'com.big', label: 'Big')],
            traffic: Traffic(rx: 900000000, tx: 100000000),
          ),
        ],
        tethering: Traffic(rx: 2000000),
        removed: Traffic(),
      );
    final controller = await pump(tester, api: api);
    await tester.tap(find.text('新增設定').last);
    await tester.pumpAndSettle();
    await openAdvanced(tester);
    await tester.tap(find.text('指定應用'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('尚未選擇應用'));
    await tester.pumpAndSettle();

    expect(find.text('熱點分享'), findsOneWidget);
    expect(find.text('已移除的應用'), findsOneWidget);
    expect(find.text('系統服務'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Big')).dy,
      lessThan(tester.getTopLeft(find.text('Small')).dy),
    );
    expect(find.text('954 MB'), findsOneWidget);

    await tester.tap(find.text('Big'));
    await tester.tap(find.text('熱點分享'));
    await tester.pump();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    expect(find.text('已選 1 個應用'), findsOneWidget);
    expect(find.text('另含：熱點分享'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'apps');
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    final saved = controller.configs.single.source;
    expect(saved.mode, SourceMode.apps);
    expect(saved.packages, ['com.big']);
    expect(saved.tethering, isTrue);
    expect(saved.removed, isFalse);
  });

  testWidgets('鍵盤彈出時，儲存按鈕仍在鍵盤上方', (tester) async {
    await pump(tester);
    await tester.tap(find.text('新增設定').last);
    await tester.pumpAndSettle();

    // 模擬 800 px 高的虛擬鍵盤。
    tester.view.viewInsets = const FakeViewPadding(bottom: 800);
    await tester.pumpAndSettle();

    final screenHeight = tester.view.physicalSize.height;
    final saveBottom =
        tester.getBottomLeft(find.widgetWithText(FilledButton, '儲存')).dy *
        tester.view.devicePixelRatio;
    expect(saveBottom, lessThanOrEqualTo(screenHeight - 800));
    addTearDown(tester.view.resetViewInsets);
  });

  testWidgets('新增 SIM（手動輸入 IMSI）：不需要 Shizuku，可驗證、儲存，設定只參照它', (tester) async {
    final api = FakeNativeApi();
    final controller = await pump(tester, api: api);
    await tester.tap(find.text('新增設定').last);
    await tester.pumpAndSettle();
    await openAdvanced(tester);

    await tester.tap(find.text('新增 SIM（手動輸入 IMSI）'));
    await tester.pumpAndSettle();
    expect(find.text('怎麼找到 IMSI？'), findsOneWidget);

    // 格式不對時不能按確定。
    await tester.enterText(imsiField, '12345');
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '確定'))
          .onPressed,
      isNull,
    );

    await tester.enterText(nameField, '日本主卡');
    await tester.enterText(imsiField, '440 10-1234567890');
    await tester.pump();
    await tester.tap(find.text('驗證（查近 90 天）'));
    await tester.pumpAndSettle();
    expect(find.textContaining('看起來正確'), findsOneWidget);
    expect(api.queries.last.sim.imsi, '440101234567890');
    expect(api.queries.last.end.difference(api.queries.last.start).inDays, 90);

    await tester.tap(find.widgetWithText(FilledButton, '確定'));
    await tester.pumpAndSettle();
    expect(find.text('日本主卡'), findsOneWidget);
    expect(controller.savedSims.single.imsi, '440101234567890');

    await tester.enterText(find.byType(TextFormField).first, '手動 SIM');
    await tester.tap(find.widgetWithText(FilledButton, '儲存'));
    await tester.pumpAndSettle();

    final sim = controller.configs.single.sim;
    expect(sim.specific, isTrue);
    expect(sim.savedId, controller.savedSims.single.id);
    // 設定檔裡不重複存 IMSI。
    expect(sim.imsi, isNull);
    // 實際查詢時才換成 IMSI。
    expect(api.queries.last.sim.imsi, '440101234567890');
  });

  testWidgets('輸入過的 SIM 在其他設定直接選，不用再輸入一次', (tester) async {
    final api = FakeNativeApi();
    final controller = await pump(
      tester,
      api: api,
      sims: const [SavedSim(id: 's1', name: '日本主卡', imsi: '440101234567890')],
    );
    await tester.tap(find.text('新增設定').last);
    await tester.pumpAndSettle();
    await openAdvanced(tester);

    expect(find.text('日本主卡'), findsOneWidget);
    await tester.tap(find.text('日本主卡'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '第二組');
    await tester.tap(find.widgetWithText(FilledButton, '儲存'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing, reason: '不需要再輸入 IMSI');
    expect(controller.configs.single.sim.savedId, 's1');
    expect(controller.savedSims, hasLength(1));
    expect(api.queries.last.sim.imsi, '440101234567890');
  });

  testWidgets('刪除已儲存的 SIM 會提醒有幾組設定在用', (tester) async {
    final used = monthly.copyWith(
      sim: SimSelection.saved(
        const SavedSim(id: 's1', name: '日本主卡', imsi: '440101234567890'),
      ),
    );
    final controller = await pump(
      tester,
      configs: [used],
      sims: const [SavedSim(id: 's1', name: '日本主卡', imsi: '440101234567890')],
    );
    await tester.tap(find.text('本月帳單'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('修改或刪除這張 SIM'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '刪除'));
    await tester.pumpAndSettle();
    expect(find.textContaining('有 1 組設定正在使用'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '刪除'));
    await tester.pumpAndSettle();
    expect(controller.savedSims, isEmpty);
  });

  testWidgets('手動輸入 IMSI 查到 0 時提醒可能輸入錯誤', (tester) async {
    final api = FakeNativeApi()..onQuery = ((_) => const UsageOk(rx: 0, tx: 0));
    await pump(tester, api: api);
    await tester.tap(find.text('新增設定').last);
    await tester.pumpAndSettle();
    await openAdvanced(tester);
    await tester.tap(find.text('新增 SIM（手動輸入 IMSI）'));
    await tester.pumpAndSettle();
    await tester.enterText(imsiField, '440101234567890');
    await tester.pump();
    await tester.tap(find.text('驗證（查近 90 天）'));
    await tester.pumpAndSettle();
    expect(find.textContaining('IMSI 可能有誤'), findsOneWidget);
  });

  testWidgets('手動 IMSI 與目前插著的卡電信商不同時，卡片顯示提醒', (tester) async {
    final api = FakeNativeApi()
      ..onQuery = ((_) =>
          const UsageOk(rx: 1000, tx: 0, warning: 'carrier_mismatch'));
    await pump(
      tester,
      api: api,
      configs: [monthly.copyWith(sim: SimSelection.manual('440101234567890'))],
    );
    expect(find.textContaining('可能已換卡'), findsOneWidget);
    expect(find.text('IMSI …7890'), findsOneWidget);
  });

  group('系統導覽列（三顆按鈕）不會蓋住內容', () {
    // 模擬 144 px（2x 螢幕上是 72 dp）的底部系統導覽列。
    void withNavBar(WidgetTester tester) {
      tester.view.padding = const FakeViewPadding(bottom: 144);
      tester.view.viewPadding = const FakeViewPadding(bottom: 144);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
    }

    double bottomOf(WidgetTester tester, Finder f) =>
        tester.getBottomLeft(f).dy * tester.view.devicePixelRatio;

    testWidgets('編輯畫面：儲存按鈕在導覽列上方', (tester) async {
      await pump(tester);
      withNavBar(tester);
      await tester.tap(find.text('新增設定').last);
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, '儲存');
      expect(
        bottomOf(tester, save),
        lessThanOrEqualTo(tester.view.physicalSize.height - 144),
      );
    });

    testWidgets('權限引導：按鈕在導覽列上方', (tester) async {
      withNavBar(tester);
      await pump(tester, onboarded: false);
      final button = find.widgetWithText(FilledButton, '開始使用');
      expect(button, findsOneWidget);
      expect(
        bottomOf(tester, button),
        lessThanOrEqualTo(tester.view.physicalSize.height - 144),
      );
    });
  });

  testWidgets('可以替設定選時區（例如日本時間），並存起來', (tester) async {
    final controller = await pump(tester);
    await tester.tap(find.text('新增設定').last);
    await tester.pumpAndSettle();
    await openAdvanced(tester);

    expect(find.textContaining('裝置時區'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('zone')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('UTC+09:00（日本、韓國）').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('（UTC+09:00）'), findsWidgets);

    await tester.enterText(find.byType(TextFormField).first, '日本門號');
    await tester.tap(find.widgetWithText(FilledButton, '儲存'));
    await tester.pumpAndSettle();
    expect(controller.configs.single.utcOffsetMinutes, 540);
    // 卡片上標示時區。
    expect(find.textContaining('（UTC+09:00）'), findsOneWidget);
  });

  testWidgets('流量單位可以切換 1024 / 1000，並記住', (tester) async {
    final controller = await pump(tester, configs: [monthly]);
    expect(find.text('3.26 GB'), findsOneWidget); // 預設 1024

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('流量單位'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 GB = 1000 MB'));
    await tester.pumpAndSettle();

    expect(controller.unitBase, 1000);
    expect(find.text('3.50 GB'), findsOneWidget);
    expect(find.text('下載 3.00 GB'), findsOneWidget);
  });

  group('多語系', () {
    testWidgets('英文：主畫面與卡片', (tester) async {
      await pump(
        tester,
        locale: const Locale('en'),
        configs: [
          monthly.copyWith(
            roaming: RoamingMode.only,
            source: const SourceSpec(
              mode: SourceMode.apps,
              packages: ['a', 'b', 'c'],
            ),
          ),
        ],
      );
      expect(
        find.text('Resets on day 1 at 00:00 · 11/01 – 11/26'),
        findsOneWidget,
      );
      expect(find.text('Down 2.79 GB'), findsOneWidget);
      expect(find.text('Up 477 MB'), findsOneWidget);
      expect(find.text('All SIMs'), findsOneWidget);
      expect(find.text('Roaming only'), findsOneWidget);
      expect(find.text('3 apps'), findsOneWidget);
      expect(find.text('New watch'), findsOneWidget);
      expect(find.textContaining('Updated'), findsOneWidget);
    });

    testWidgets('日文：權限引導與卡片', (tester) async {
      await pump(tester, locale: const Locale('ja'), onboarded: false);
      expect(find.text('はじめに'), findsOneWidget);
      expect(find.text('使用状況へのアクセス'), findsOneWidget);
      expect(find.text('使い始める'), findsOneWidget);
    });

    testWidgets('日文：編輯畫面', (tester) async {
      await pump(tester, locale: const Locale('ja'));
      await tester.tap(find.text('観察設定を追加').last);
      await tester.pumpAndSettle();
      expect(find.text('観察設定を追加'), findsOneWidget);
      expect(
        find.text(lookupAppLocalizations(const Locale('ja')).periodEveryDays),
        findsOneWidget,
      );
      await openAdvanced(tester);
      expect(find.textContaining('端末のタイムゾーン'), findsOneWidget);
      expect(find.text('保存'), findsOneWidget);
    });

    testWidgets('跟著系統語言：中文（含簡體）→ 正體中文、日文 → 日文、其他 → 英文', (tester) async {
      Future<void> expectHomeSubtitle(Locale system, String text) async {
        tester.platformDispatcher.localesTestValue = [system];
        tester.platformDispatcher.localeTestValue = system;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final controller = AppController(
          api: FakeNativeApi(),
          store: MemoryConfigStore(onboarded: true),
          clock: () => now,
        );
        // 換一個 key，才會重新建立 State（否則會沿用上一個 controller）。
        await tester.pumpWidget(
          LowbeamApp(key: UniqueKey(), controller: controller),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining(text), findsWidgets, reason: '$system');
      }

      await expectHomeSubtitle(const Locale('zh', 'CN'), '最後更新');
      await expectHomeSubtitle(const Locale('ja', 'JP'), '最終更新');
      await expectHomeSubtitle(const Locale('fr', 'FR'), 'Updated');
    });
  });

  group('窄螢幕（360dp）不會溢出', () {
    for (final locale in [
      kTraditionalChinese,
      const Locale('en'),
      const Locale('ja'),
    ]) {
      testWidgets('$locale：主畫面、編輯畫面、SIM 對話框', (tester) async {
        final controller = await pump(
          tester,
          locale: locale,
          configs: [
            monthly.copyWith(
              roaming: RoamingMode.none,
              source: const SourceSpec(
                mode: SourceMode.apps,
                packages: ['a'],
                tethering: true,
                removed: true,
              ),
            ),
          ],
        );
        tester.view.physicalSize = const Size(1080, 2400); // 360 x 800 dp
        tester.view.devicePixelRatio = 3.0;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byType(UsageCard).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 「最近 N 天」那一列的文字最長，英文也要排得下。
        final recent = lookupAppLocalizations(locale).periodTypeRecent;
        await tester.tap(find.text(recent));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(controller.configs, isNotEmpty);
      });
    }
  });

  group('關於', () {
    testWidgets('顯示版本、原始碼、贊助連結，點了會開啟網址', (tester) async {
      final api = FakeNativeApi();
      await pump(tester, api: api, locale: const Locale('en'));
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('About Lowbeam'));
      await tester.pumpAndSettle();

      expect(find.text('Version 1.2.3'), findsOneWidget);
      expect(find.text(kRepoUrl), findsOneWidget);
      // Play 版不能出現贊助連結（用 --dart-define=PLAY_STORE=true 跑一次來驗證）。
      expect(
        find.text('Sponsor the author'),
        kPlayBuild ? findsNothing : findsOneWidget,
      );
      expect(find.text('Open-source licenses'), findsOneWidget);

      await tester.tap(find.text('Privacy policy'));
      await tester.pumpAndSettle();
      if (!kPlayBuild) {
        await tester.tap(find.text('Sponsor the author'));
        await tester.pumpAndSettle();
      }
      expect(api.openedUrls, [kPrivacyUrl, if (!kPlayBuild) kSponsorUrl]);
    });

    testWidgets('網址開不起來時，顯示網址讓使用者自己前往', (tester) async {
      final api = FakeNativeApi()..openUrlResult = false;
      await pump(tester, api: api);
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('關於 Lowbeam'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('原始碼'));
      await tester.pump();
      expect(find.textContaining(kRepoUrl), findsWidgets);
      expect(find.textContaining('開不起來'), findsOneWidget);
    });
  });

  testWidgets('新增 Wi-Fi 設定：隱藏漫遊與 SIM，卡片標示 Wi-Fi', (tester) async {
    final api = FakeNativeApi();
    final controller = await pump(tester, api: api);
    await tester.tap(find.text('新增設定').last);
    await tester.pumpAndSettle();
    await openAdvanced(tester);
    expect(find.text('僅漫遊'), findsOneWidget);
    expect(find.text('全部 SIM'), findsOneWidget);

    await tester.tap(find.text('Wi-Fi（全部）'));
    await tester.pumpAndSettle();
    expect(find.text('僅漫遊'), findsNothing);
    expect(find.text('全部 SIM'), findsNothing);

    await tester.enterText(find.byType(TextFormField).first, '家裡');
    await tester.tap(find.widgetWithText(FilledButton, '儲存'));
    await tester.pumpAndSettle();
    expect(controller.configs.single.network, NetworkKind.wifi);
    expect(api.queries.last.network, NetworkKind.wifi);
    expect(find.text('Wi-Fi'), findsOneWidget);
    expect(find.text('全部 SIM'), findsNothing);
  });

  testWidgets('在前景每 30 秒自動重新整理，離開前景就停止', (tester) async {
    final api = FakeNativeApi();
    await pump(tester, api: api, configs: [monthly]);
    final queries = api.queries.length;
    final widgetUpdates = api.widgetUpdates;

    await tester.pump(const Duration(seconds: 29));
    expect(api.queries.length, queries);
    await tester.pump(const Duration(seconds: 2));
    expect(api.queries.length, queries + 1);
    // 定時更新不通知 widget。
    expect(api.widgetUpdates, widgetUpdates);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(api.widgetUpdates, widgetUpdates + 1);
    await tester.pump(const Duration(minutes: 5));
    expect(api.queries.length, queries + 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(api.queries.length, queries + 2);
    await tester.pump(const Duration(seconds: 31));
    expect(api.queries.length, queries + 3);
  });

  group('方案', () {
    testWidgets('範本「每天 1 GB」：存起來後卡片顯示剩餘量', (tester) async {
      final api = FakeNativeApi()
        ..onQuery = (_) => const UsageOk(rx: 600000000, tx: 100000000);
      final c = await pump(tester, api: api);
      await tester.tap(find.text('新增設定').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('每天 1 GB'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      final saved = c.configs.single;
      expect(saved.period, CyclePeriod(days: 1, start: DateTime(2026, 11, 26)));
      expect(saved.quota, '1GB');
      expect(find.text('剩 356 MB／1.00 GB'), findsOneWidget);
      expect(find.textContaining('每天 00:00 重置'), findsOneWidget);
    });

    testWidgets('超過額度顯示超出多少；清空額度欄位會拿掉額度', (tester) async {
      final c = await pump(tester, configs: [monthly.copyWith(quota: '1GB')]);
      expect(find.text('超出 2.26 GB／1.00 GB'), findsOneWidget);
      await tester.tap(find.text('本月帳單'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('quota')), '');
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(c.configs.single.quota, isNull);
      expect(find.textContaining('超出'), findsNothing);
    });

    testWidgets('分享連結只預先填好，按儲存才新增', (tester) async {
      final api = FakeNativeApi()
        ..link = '$kPlanLinkBase#v=1&name=Trip&every=3&quota=5GB';
      final c = await pump(tester, api: api, configs: [monthly]);
      expect(find.text('來自分享連結，確認內容後再儲存。'), findsOneWidget);
      expect(find.text('Trip'), findsOneWidget);
      expect(c.configs, [monthly]);
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(c.configs, hasLength(2));
      expect(c.configs.first, monthly);
      expect(c.configs.last.quota, '5GB');
    });

    testWidgets('壞掉的連結只提示，不開編輯畫面', (tester) async {
      final api = FakeNativeApi()..link = '$kPlanLinkBase#v=1&every=0';
      final c = await pump(tester, api: api);
      expect(find.textContaining('連結無法使用'), findsOneWidget);
      expect(find.text('儲存'), findsNothing);
      expect(c.configs, isEmpty);
    });

    testWidgets('第一次打開就帶連結：引導完成後開連結的設定', (tester) async {
      final api = FakeNativeApi()..link = 'lowbeam://add#v=1&name=Trip&every=1';
      await pump(tester, api: api, onboarded: false);
      expect(find.text('開始之前'), findsOneWidget);
      await tester.tap(find.text('開始使用'));
      await tester.pumpAndSettle();
      expect(find.text('Trip'), findsOneWidget);
      // 只開一個編輯畫面：返回一次就回到主畫面。
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('還沒有觀察設定'), findsOneWidget);
    });

    testWidgets('長按可以複製分享連結', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await pump(tester, configs: [monthly.copyWith(quota: '3GB')]);
      await tester.longPress(find.text('本月帳單'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('複製分享連結'));
      await tester.pumpAndSettle();
      expect(copied, startsWith('$kPlanLinkBase#v=1&'));
      expect(copied, contains('quota=3GB'));
      expect(find.text('已複製連結'), findsOneWidget);
    });
  });

  group('額度提醒', () {
    final alertSwitch = find.byKey(const ValueKey('alertSwitch'));
    final alertPercent = find.byKey(const ValueKey('alertPercent'));
    final alertPersistent = find.byKey(const ValueKey('alertPersistent'));

    Finder threshold(int v) => find.byKey(ValueKey('threshold-$v'));

    /// 按「新增」，在對話框輸入數字並確定。
    Future<void> addThreshold(WidgetTester tester, String text) async {
      await tester.tap(find.byKey(const ValueKey('alertAdd')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('alertAddField')), text);
      await tester.tap(find.text('確定'));
      await tester.pumpAndSettle();
    }

    Future<AppController> openEditor(
      WidgetTester tester, {
      FakeNativeApi? api,
      String? quota,
    }) async {
      final c = await pump(
        tester,
        api: api,
        configs: [monthly.copyWith(quota: quota)],
      );
      await tester.tap(find.text('本月帳單'));
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('沒填額度就不顯示提醒選項，填了才出現', (tester) async {
      await openEditor(tester);
      expect(alertSwitch, findsNothing);
      await tester.enterText(find.byKey(const ValueKey('quota')), '5');
      await tester.pumpAndSettle();
      expect(alertSwitch, findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('quota')), '');
      await tester.pumpAndSettle();
      expect(alertSwitch, findsNothing);
    });

    testWidgets('開啟提醒會要通知權限；設定門檻與常駐後儲存', (tester) async {
      final api = FakeNativeApi()..notificationsOn = false;
      final c = await openEditor(tester, api: api, quota: '5GB');
      expect(alertPercent, findsNothing);
      await tester.tap(alertSwitch);
      await tester.pumpAndSettle();
      expect(api.notificationRequests, 1);
      expect(find.text('通知門檻'), findsOneWidget);
      // 預設 80%。
      expect(threshold(80), findsOneWidget);
      await addThreshold(tester, '90');
      await tester.tap(find.byTooltip('移除 80%'));
      await tester.tap(alertPersistent);
      await tester.pumpAndSettle();
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(c.configs.single.alertPercents, [90]);
      expect(c.configs.single.alertPersistent, isTrue);
      expect(api.alertSyncs, greaterThan(0));
    });

    testWidgets('已經允許通知就不再詢問', (tester) async {
      final api = FakeNativeApi();
      await openEditor(tester, api: api, quota: '5GB');
      await tester.tap(alertSwitch);
      await tester.pumpAndSettle();
      expect(api.notificationRequests, 0);
    });

    testWidgets('被永久拒絕時提示並可前往設定；設定仍可儲存', (tester) async {
      final api = FakeNativeApi()
        ..notificationsOn = false
        ..notificationRequestResult = const NotificationPermissionResult(
          granted: false,
          permanentlyDenied: true,
        );
      final c = await openEditor(tester, api: api, quota: '5GB');
      await tester.tap(alertSwitch);
      await tester.pumpAndSettle();
      expect(find.text('尚未允許通知，提醒不會顯示。'), findsOneWidget);
      expect(find.text('前往設定'), findsOneWidget);
      await tester.tap(find.text('前往設定'));
      await tester.pumpAndSettle();
      expect(api.appSettingsOpened, 1);
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(c.configs.single.alertPercents, [kAlertPercentDefault]);
    });

    testWidgets('門檻必須是 1 到 100 的整數；不合法時對話框不會關', (tester) async {
      final c = await openEditor(tester, quota: '5GB');
      await tester.tap(alertSwitch);
      await tester.pumpAndSettle();
      for (final bad in ['0', '101', '']) {
        await addThreshold(tester, bad);
        expect(find.text('請輸入 1 到 100 的整數'), findsOneWidget, reason: bad);
        await tester.tap(find.text('取消'));
        await tester.pumpAndSettle();
      }
      await addThreshold(tester, '100');
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(c.configs.single.alertPercents, [80, 100]);
    });

    testWidgets('可以設定多個門檻：重複的合併、由小到大，滿 5 個就不能再加', (tester) async {
      final c = await openEditor(tester, quota: '5GB');
      await tester.tap(alertSwitch);
      await tester.pumpAndSettle();
      for (final v in ['100', '50', '80', '20', '30']) {
        await addThreshold(tester, v);
      }
      expect(find.byKey(const ValueKey('alertAdd')), findsNothing);
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(c.configs.single.alertPercents, [20, 30, 50, 80, 100]);
    });

    testWidgets('只剩一個門檻時不能移除', (tester) async {
      await openEditor(tester, quota: '5GB');
      await tester.tap(alertSwitch);
      await tester.pumpAndSettle();
      expect(find.byTooltip('移除 80%'), findsNothing);
      await addThreshold(tester, '90');
      expect(find.byTooltip('移除 80%'), findsOneWidget);
    });

    testWidgets('已有多個門檻的設定，編輯時會原樣顯示', (tester) async {
      await pump(
        tester,
        configs: [
          monthly.copyWith(quota: '5GB', alertPercents: [50, 80, 100]),
        ],
      );
      await tester.tap(find.text('本月帳單'));
      await tester.pumpAndSettle();
      for (final v in [50, 80, 100]) {
        expect(threshold(v), findsOneWidget);
      }
    });

    testWidgets('清掉額度會一併關掉提醒', (tester) async {
      final c = await pump(
        tester,
        configs: [
          monthly.copyWith(
            quota: '5GB',
            alertPercents: [70],
            alertPersistent: true,
          ),
        ],
      );
      await tester.tap(find.text('本月帳單'));
      await tester.pumpAndSettle();
      expect(alertPercent, findsOneWidget);
      expect(threshold(70), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('quota')), '');
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(c.configs.single.quota, isNull);
      expect(c.configs.single.alertPercents, isEmpty);
      expect(c.configs.single.alertPersistent, isFalse);
    });

    testWidgets('關掉開關就不再提醒', (tester) async {
      final c = await pump(
        tester,
        configs: [
          monthly.copyWith(quota: '5GB', alertPercents: [70]),
        ],
      );
      await tester.tap(find.text('本月帳單'));
      await tester.pumpAndSettle();
      await tester.tap(alertSwitch);
      await tester.pumpAndSettle();
      expect(alertPercent, findsNothing);
      await tester.tap(find.text('儲存'));
      await tester.pumpAndSettle();
      expect(c.configs.single.alertPercents, isEmpty);
    });
  });

  group('精靈', () {
    final modeSwitch = find.byKey(const ValueKey('editMode'));
    Finder inSwitch(String t) =>
        find.descendant(of: modeSwitch, matching: find.text(t));
    final next = find.widgetWithText(FilledButton, '下一步');

    Future<AppController> openNew(WidgetTester tester) async {
      final c = await pump(tester);
      await tester.tap(find.text('新增設定').last);
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('預設是手動；切到精靈會記住，下次新增還是精靈', (tester) async {
      final c = await openNew(tester);
      expect(find.text('進階設定'), findsOneWidget);
      expect(next, findsNothing);
      await tester.tap(inSwitch('精靈'));
      await tester.pumpAndSettle();
      expect(c.wizardMode, isTrue);
      expect(find.text('從哪種方案開始？'), findsOneWidget);
      expect(find.text('1／4'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('新增設定').last);
      await tester.pumpAndSettle();
      expect(find.text('從哪種方案開始？'), findsOneWidget);
    });

    testWidgets('編輯既有設定一律先用手動', (tester) async {
      final c = await pump(tester, configs: [monthly]);
      await c.setWizardMode(true);
      await tester.tap(find.text('本月帳單'));
      await tester.pumpAndSettle();
      expect(find.text('進階設定'), findsOneWidget);
      expect(find.text('從哪種方案開始？'), findsNothing);
    });

    testWidgets('四步走完：範本、名稱、期間、額度，確認後儲存', (tester) async {
      final c = await openNew(tester);
      await tester.tap(inSwitch('精靈'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('每天 1 GB'));
      await tester.enterText(find.byType(TextFormField), 'Trip');
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('什麼時候重置？'), findsOneWidget);
      expect(find.text('2／4'), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('統計哪種網路？額度多少？'), findsOneWidget);
      // 範本帶進來的額度。
      expect(find.widgetWithText(TextFormField, '1'), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('確認設定'), findsOneWidget);
      expect(find.text('Trip'), findsOneWidget);
      expect(find.text('1 GB'), findsOneWidget);
      expect(find.text('皆為預設'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, '儲存'));
      await tester.pumpAndSettle();
      final saved = c.configs.single;
      expect(saved.name, 'Trip');
      expect(saved.quota, '1GB');
      expect(saved.period, CyclePeriod(days: 1, start: DateTime(2026, 11, 26)));
    });

    testWidgets('這一步有欄位填錯就不能往下；上一步會保留已填的內容', (tester) async {
      await openNew(tester);
      await tester.tap(inSwitch('精靈'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'A');
      await tester.tap(next);
      await tester.pumpAndSettle();
      // 帳單日 0 不合法。
      await tester.enterText(find.widgetWithText(TextFormField, '1'), '0');
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('什麼時候重置？'), findsOneWidget);
      await tester.tap(find.text('上一步'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextFormField, 'A'), findsOneWidget);
    });

    testWidgets('確認頁點一列會回到那一步', (tester) async {
      await openNew(tester);
      await tester.tap(inSwitch('精靈'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(find.text('確認設定'), findsOneWidget);
      await tester.tap(find.text('額度'));
      await tester.pumpAndSettle();
      expect(find.text('統計哪種網路？額度多少？'), findsOneWidget);
    });
  });
}
