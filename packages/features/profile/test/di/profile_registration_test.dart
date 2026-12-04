import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/src/bloc/app_settings_cubit.dart';
import 'package:profile/src/di/profile_component.dart';
import 'package:profile/src/profile_exits.dart';
import 'package:settings_api/settings_api.dart';

class _FakeThemeSettingsRepository implements ThemeSettingsRepository {
  @override
  AppThemeMode get themeMode => AppThemeMode.system;

  @override
  Stream<AppThemeMode> watchThemeMode() => const Stream.empty();

  @override
  Future<Result<void, SettingsError>> setThemeMode(AppThemeMode mode) async => const Ok(null);
}

class _MockProfileExits extends Mock implements ProfileExits {}

void main() {
  test('registers one AppSettingsCubit per container and closes it on dispose', () async {
    final root = DependencyScope.root((r) {
      r
        ..singleton<ThemeSettingsRepository>((_) => _FakeThemeSettingsRepository())
        ..singleton<ProfileExits>((_) => _MockProfileExits());
    });
    final page = root.child(ProfileComponent.scope, ProfileComponent.register);
    final cubit = page.get<AppSettingsCubit>();
    expect(page.get<AppSettingsCubit>(), same(cubit));
    page.dispose();
    await pumpEventQueue();
    expect(cubit.isClosed, isTrue);
    root.dispose();
  });
}
