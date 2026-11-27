import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('額外的授權（Shizuku MIT、專案本身的 GPL）有被收進授權頁', () async {
    registerExtraLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    String textOf(LicenseEntry e) => e.paragraphs.map((p) => p.text).join('\n');
    final shizuku = entries.firstWhere(
      (e) => e.packages.any((p) => p.contains('Shizuku')),
    );
    expect(textOf(shizuku), contains('MIT License'));
    expect(textOf(shizuku), contains('RikkaW'));

    final own = entries.firstWhere((e) => e.packages.contains('Lowbeam'));
    expect(textOf(own), contains('GNU GENERAL PUBLIC LICENSE'));
    expect(textOf(own), contains('Version 3, 29 June 2007'));
  });
}
