import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/src/bloc/app_settings_cubit.dart';
import 'package:profile/src/bloc/app_settings_cubit_state.dart';
import 'package:profile/src/profile_exits.dart';
import 'package:settings_api/settings_api.dart';

class _MockThemeSettingsRepository extends Mock implements ThemeSettingsRepository {}

class _MockProfileExits extends Mock implements ProfileExits {}

void main() {
  late _MockThemeSettingsRepository repository;
  late _MockProfileExits exits;
  late StreamController<AppThemeMode> modes;
  late AppSettingsCubit cubit;

  setUpAll(() => registerFallbackValue(AppThemeMode.system));

  setUp(() {
    repository = _MockThemeSettingsRepository();
    exits = _MockProfileExits();
    modes = StreamController<AppThemeMode>();
    when(() => repository.watchThemeMode()).thenAnswer((_) => modes.stream);
    when(() => repository.setThemeMode(any())).thenAnswer((_) async => const Ok(null));
    cubit = AppSettingsCubit(repository, exits);
  });

  tearDown(() async {
    await cubit.close();
    unawaited(modes.close());
  });

  test('stream values drive the state after onOpened', () async {
    cubit.onOpened();
    modes.add(AppThemeMode.light);
    await pumpEventQueue();
    expect(cubit.state.themeMode, AppThemeMode.light);
    modes.add(AppThemeMode.dark);
    await pumpEventQueue();
    expect(cubit.state.themeMode, AppThemeMode.dark);
  });

  test('a second onOpened does not subscribe again', () {
    cubit
      ..onOpened()
      ..onOpened();
    verify(() => repository.watchThemeMode()).called(1);
  });

  test('setThemeMode calls the repository and does not emit by itself', () async {
    final states = <AppSettingsState>[];
    final sub = cubit.stream.listen(states.add);
    await cubit.onThemeModeSelected(AppThemeMode.dark);
    await pumpEventQueue();
    await sub.cancel();
    verify(() => repository.setThemeMode(AppThemeMode.dark)).called(1);
    expect(states, isEmpty);
  });

  test('a failed save shows the toast until it is shown', () async {
    when(
      () => repository.setThemeMode(any()),
    ).thenAnswer((_) async => const Err(SettingsError.storageFailed));

    await cubit.onThemeModeSelected(AppThemeMode.dark);
    expect(cubit.state.toastType, AppSettingsToastType.saveFailed);

    cubit.onToastShown();
    expect(cubit.state.toastType, AppSettingsToastType.none);
  });

  test('onRateTap requests rate app through the exits', () {
    cubit.onRateTap();
    verify(() => exits.rateAppRequested()).called(1);
  });
}
