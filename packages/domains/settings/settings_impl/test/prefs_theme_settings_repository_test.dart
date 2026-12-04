import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settings_api/settings_api.dart';
import 'package:settings_api_testing/settings_api_testing.dart';
import 'package:settings_impl/src/repository/prefs_theme_settings_repository.dart';

class _FakePrefs implements SharedPreferencesProvider {
  _FakePrefs({this.failure});

  final Object? failure;
  final strings = <String, String>{};
  int getStringCalls = 0;

  @override
  Future<void> init() async {}

  @override
  String? getString(String key) {
    getStringCalls++;
    return strings[key];
  }

  @override
  Future<bool> setString(String key, String value) async {
    final failure = this.failure;
    if (failure is Exception) throw failure;
    if (failure != null) return false;
    strings[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => null;

  @override
  Future<bool> setBool(String key, {required bool value}) async => true;
}

void main() {
  ThemeSettingsRepositoryContract.run(
    () => PrefsThemeSettingsRepository(_FakePrefs()),
    failingCreate: () => PrefsThemeSettingsRepository(_FakePrefs(failure: false)),
  );

  test('persists the mode under the settings key', () async {
    final prefs = _FakePrefs();
    await PrefsThemeSettingsRepository(prefs).setThemeMode(AppThemeMode.dark);
    expect(prefs.strings['app_settings_theme_mode'], 'dark');
    expect(PrefsThemeSettingsRepository(prefs).themeMode, AppThemeMode.dark);
  });

  test('constructor does not touch prefs and first read hits prefs once', () {
    final prefs = _FakePrefs();
    final repository = PrefsThemeSettingsRepository(prefs);
    expect(prefs.getStringCalls, 0);
    repository
      ..themeMode
      ..themeMode;
    expect(prefs.getStringCalls, 1);
  });

  for (final failure in <Object>[Exception('disk'), false]) {
    test('write failure ($failure) returns storageFailed and emits nothing', () async {
      final repository = PrefsThemeSettingsRepository(_FakePrefs(failure: failure));
      final emitted = <AppThemeMode>[];
      final sub = repository.watchThemeMode().listen(emitted.add);
      await pumpEventQueue();

      final result = await repository.setThemeMode(AppThemeMode.dark);
      await pumpEventQueue();
      await sub.cancel();

      expect(result, const Err<void, SettingsError>(SettingsError.storageFailed));
      expect(emitted, [repository.themeMode]);
      expect(repository.themeMode, isNot(AppThemeMode.dark));
    });
  }
}
