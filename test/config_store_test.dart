import 'package:flutter_test/flutter_test.dart';
import 'package:lowbeam/data/config_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('新增設定預設用精靈；使用者切過就照他的選擇', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SharedPrefsConfigStore();
    expect(await store.loadWizardMode(), isTrue);
    await store.saveWizardMode(false);
    expect(await store.loadWizardMode(), isFalse);
  });
}
