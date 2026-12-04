import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settings_api/settings_api.dart';
import 'package:settings_impl/settings_impl.dart';

class _FakePrefs implements SharedPreferencesProvider {
  final strings = <String, String>{};

  @override
  Future<void> init() async {}

  @override
  String? getString(String key) => strings[key];

  @override
  Future<bool> setString(String key, String value) async {
    strings[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => null;

  @override
  Future<bool> setBool(String key, {required bool value}) async => true;
}

void main() {
  DependencyScope createScope() => DependencyScope.root((r) {
    r.singleton<SharedPreferencesProvider>((_) => _FakePrefs());
    SettingsComponent.register(r);
  });

  test('resolves one ThemeSettingsRepository', () {
    final scope = createScope();
    addTearDown(scope.dispose);

    final first = scope.get<ThemeSettingsRepository>();

    expect(scope.get<ThemeSettingsRepository>(), same(first));
  });

  test('disposing the scope closes the repository', () async {
    final scope = createScope();
    final done = scope.get<ThemeSettingsRepository>().watchThemeMode().drain<void>();

    scope.dispose();

    await done.timeout(const Duration(seconds: 5));
  });
}
