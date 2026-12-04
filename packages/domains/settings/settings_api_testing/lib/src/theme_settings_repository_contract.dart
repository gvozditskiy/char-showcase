import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settings_api/settings_api.dart';

abstract final class ThemeSettingsRepositoryContract {
  static void run(
    ThemeSettingsRepository Function() create, {
    ThemeSettingsRepository Function()? failingCreate,
  }) {
    group('ThemeSettingsRepository contract', () {
      late ThemeSettingsRepository repository;

      setUp(() => repository = create());

      test('watch emits the current value on subscribe', () async {
        expect(await repository.watchThemeMode().first, repository.themeMode);
      });

      test('setThemeMode updates themeMode and watch emits it', () async {
        final emitted = <AppThemeMode>[];
        final sub = repository.watchThemeMode().listen(emitted.add);
        await pumpEventQueue();
        await repository.setThemeMode(AppThemeMode.dark);
        await pumpEventQueue();
        await sub.cancel();
        expect(repository.themeMode, AppThemeMode.dark);
        expect(emitted.last, AppThemeMode.dark);
      });

      test('setThemeMode returns Ok', () async {
        expect(
          await repository.setThemeMode(AppThemeMode.dark),
          const Ok<void, SettingsError>(null),
        );
      });

      test('setting the same mode twice emits once', () async {
        await repository.setThemeMode(AppThemeMode.light);
        final emitted = <AppThemeMode>[];
        final sub = repository.watchThemeMode().listen(emitted.add);
        await pumpEventQueue();
        await repository.setThemeMode(AppThemeMode.dark);
        await repository.setThemeMode(AppThemeMode.dark);
        await pumpEventQueue();
        await sub.cancel();
        expect(emitted, [AppThemeMode.light, AppThemeMode.dark]);
      });

      test('two subscribers get the current value', () async {
        await repository.setThemeMode(AppThemeMode.light);
        final first = await repository.watchThemeMode().first;
        final second = await repository.watchThemeMode().first;
        expect(first, AppThemeMode.light);
        expect(second, AppThemeMode.light);
      });

      if (failingCreate != null) {
        test('a failing write returns storageFailed and emits nothing', () async {
          final failing = failingCreate();
          final initial = failing.themeMode;
          final emitted = <AppThemeMode>[];
          final sub = failing.watchThemeMode().listen(emitted.add);
          await pumpEventQueue();

          final result = await failing.setThemeMode(
            initial == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark,
          );
          await pumpEventQueue();
          await sub.cancel();

          expect(result, const Err<void, SettingsError>(SettingsError.storageFailed));
          expect(emitted, [initial]);
          expect(failing.themeMode, initial);
        });
      }
    });
  }
}
