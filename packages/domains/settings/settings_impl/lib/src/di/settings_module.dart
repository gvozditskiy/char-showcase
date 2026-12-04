import 'dart:async';

import 'package:core/core.dart';
import 'package:settings_api/settings_api.dart';

import '../repository/prefs_theme_settings_repository.dart';

class SettingsModule {
  SettingsModule(this._r) {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r
      ..singleton<PrefsThemeSettingsRepository>(
        (r) => PrefsThemeSettingsRepository(r.get<SharedPreferencesProvider>()),
        dispose: (repo) => unawaited(repo.dispose()),
      )
      ..singleton<ThemeSettingsRepository>((r) => r.get<PrefsThemeSettingsRepository>());
  }
}
