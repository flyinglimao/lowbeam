import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/l10n/l10n.dart';
import 'package:lowbeam/logic/format.dart';
import 'package:lowbeam/logic/period_calculator.dart';
import 'package:lowbeam/models/watch_config.dart';

void main() {
  final zh = lookupAppLocalizations(const Locale('zh', 'TW'));
  final en = lookupAppLocalizations(const Locale('en'));
  final ja = lookupAppLocalizations(const Locale('ja'));

  group('formatBytes', () {
    test('1000 進位', () {
      String f(num n) => formatBytes(n, base: 1000);
      expect(f(0), '0 B');
      expect(f(999), '999 B');
      expect(f(1000), '1.00 KB');
      expect(f(12345), '12.3 KB');
      expect(f(456789), '457 KB');
      expect(f(1500000), '1.50 MB');
      expect(f(123456789), '123 MB');
      expect(f(12345678901), '12.3 GB');
      expect(f(1000000), '1.00 MB');
      expect(f(5000000000000), '5.00 TB');
    });

    test('1024 進位（預設）', () {
      expect(formatBytes(0), '0 B');
      expect(formatBytes(1023), '1023 B');
      expect(formatBytes(1024), '1.00 KB');
      expect(formatBytes(1024 * 1024), '1.00 MB');
      expect(formatBytes(1024 * 1024 * 1024), '1.00 GB');
      expect(formatBytes(3500000000), '3.26 GB');
      expect(formatBytes(500000000), '477 MB');
    });

    test('同一個數字，兩種進位顯示不同', () {
      expect(formatBytes(1000000000, base: 1000), '1.00 GB');
      expect(formatBytes(1000000000), '954 MB');
    });
  });

  group('期間說明文字', () {
    final now = DateTime(2026, 11, 26, 9, 5);

    test('帳單週期：每月 N 日 HH:mm 重置 · 起 – 迄', () {
      const spec = BillingPeriod(day: 1, hour: 0, minute: 0);
      final text = describePeriod(spec, resolvePeriod(spec, now), now, zh);
      expect(text, '每月 1 日 00:00 重置 · 11/01 – 11/26');
    });

    test('最近 N 天', () {
      const spec = RecentPeriod(days: 30);
      final text = describePeriod(spec, resolvePeriod(spec, now), now, zh);
      expect(text, '最近 30 天 · 10/27 – 11/26');
    });

    test('固定區間顯示到分鐘；不同年份會加上年份', () {
      final spec = FixedPeriod(
        start: DateTime(2025, 12, 30, 8),
        end: DateTime(2026, 1, 2, 18, 30),
      );
      final text = describePeriod(spec, resolvePeriod(spec, now), now, zh);
      expect(text, '固定區間 · 2025/12/30 08:00 – 01/02 18:30');
    });
  });

  group('條件標籤', () {
    test('來源', () {
      expect(sourceChipLabels(const SourceSpec(), zh), isEmpty);
      expect(
        sourceChipLabels(const SourceSpec(mode: SourceMode.onlyTethering), zh),
        ['僅熱點分享'],
      );
      expect(
        sourceChipLabels(
          const SourceSpec(mode: SourceMode.excludeTethering),
          zh,
        ),
        ['排除熱點分享'],
      );
      const apps = SourceSpec(
        mode: SourceMode.apps,
        packages: ['a', 'b', 'c'],
        tethering: true,
      );
      expect(sourceChipLabels(apps, zh), ['3 個應用', '熱點分享']);
      expect(sourceChipLabels(const SourceSpec(mode: SourceMode.apps), zh), [
        '未選擇應用',
      ]);
    });

    test('熱點分享相關的標籤用熱點分享的配色', () {
      bool tether(SourceSpec s) => sourceChips(s, zh).every((c) => c.tether);
      expect(tether(const SourceSpec(mode: SourceMode.onlyTethering)), isTrue);
      expect(
        tether(const SourceSpec(mode: SourceMode.excludeTethering)),
        isTrue,
      );
      final chips = sourceChips(
        const SourceSpec(
          mode: SourceMode.apps,
          packages: ['a'],
          tethering: true,
        ),
        zh,
      );
      expect(chips.map((c) => c.tether), [false, true]);
    });

    test('漫遊', () {
      expect(roamingChipLabel(RoamingMode.all, zh), isNull);
      expect(roamingChipLabel(RoamingMode.only, zh), '僅漫遊');
      expect(roamingChipLabel(RoamingMode.none, zh), '僅非漫遊');
    });
  });

  group('其他語言', () {
    final now = DateTime(2026, 11, 26, 9, 5);
    const billing = BillingPeriod(day: 1, hour: 0, minute: 0);
    const recent = RecentPeriod(days: 30);

    test('英文', () {
      expect(
        describePeriod(billing, resolvePeriod(billing, now), now, en),
        'Resets on day 1 at 00:00 · 11/01 – 11/26',
      );
      expect(
        describePeriod(recent, resolvePeriod(recent, now), now, en),
        'Last 30 days · 10/27 – 11/26',
      );
      expect(roamingChipLabel(RoamingMode.only, en), 'Roaming only');
    });

    test('英文的單複數', () {
      expect(en.sourceAppCount(1), '1 app');
      expect(en.sourceAppCount(3), '3 apps');
      expect(en.simDialogDeleteUsed(1), startsWith('1 watch is using'));
      expect(en.simDialogDeleteUsed(2), startsWith('2 watches are using'));
    });

    test('日文', () {
      expect(
        describePeriod(billing, resolvePeriod(billing, now), now, ja),
        '毎月 1 日 00:00 にリセット · 11/01 – 11/26',
      );
      expect(
        describePeriod(recent, resolvePeriod(recent, now), now, ja),
        '直近 30 日間 · 10/27 – 11/26',
      );
      expect(roamingChipLabel(RoamingMode.none, ja), 'ローミング以外のみ');
    });

    test('三種語言的訊息 key 與 placeholder 一致（缺譯會讓 gen-l10n 報錯）', () {
      for (final l in [zh, en, ja]) {
        expect(l.homeFootnote, isNotEmpty);
        expect(l.simVerifyOk('1 GB'), contains('1 GB'));
        expect(l.failSimMissingBody('X'), contains('X'));
      }
    });
  });
}
