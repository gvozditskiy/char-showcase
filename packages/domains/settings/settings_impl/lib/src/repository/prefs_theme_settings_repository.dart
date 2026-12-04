import 'dart:async';

import 'package:core/core.dart';
import 'package:settings_api/settings_api.dart';

class PrefsThemeSettingsRepository implements ThemeSettingsRepository {
  PrefsThemeSettingsRepository(this._prefs);

  static const _key = 'app_settings_theme_mode';

  final SharedPreferencesProvider _prefs;
  final _changes = StreamController<AppThemeMode>.broadcast();
  AppThemeMode? _cached;

  AppThemeMode get _current => _cached ??= AppThemeMode.safeValueOf(_prefs.getString(_key));

  @override
  AppThemeMode get themeMode => _current;

  @override
  Stream<AppThemeMode> watchThemeMode() => Stream<AppThemeMode>.multi((listener) {
    final updates = _changes.stream.listen(
      listener.add,
      onError: listener.addError,
      onDone: listener.close,
    );
    listener
      ..onCancel = updates.cancel
      ..add(_current);
  });

  @override
  Future<Result<void, SettingsError>> setThemeMode(AppThemeMode mode) async {
    if (mode == _current) return const Ok(null);
    try {
      if (!await _prefs.setString(_key, mode.name)) {
        return const Err(SettingsError.storageFailed);
      }
    } on Object {
      return const Err(SettingsError.storageFailed);
    }
    _cached = mode;
    _changes.add(mode);
    return const Ok(null);
  }

  Future<void> dispose() => _changes.close();
}
