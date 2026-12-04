import 'package:core/core.dart';

import '../model/app_theme_mode.dart';
import '../model/settings_error.dart';

/// Stores the app theme mode.
///
/// [watchThemeMode] emits the current value on subscribe, a new value after every
/// [setThemeMode] that changes it, and never two equal values in a row.
abstract interface class ThemeSettingsRepository {
  /// The current theme mode.
  AppThemeMode get themeMode;

  Stream<AppThemeMode> watchThemeMode();

  /// Persists [mode]; [themeMode] and [watchThemeMode] reflect it afterwards.
  /// Returns [SettingsError.storageFailed] and changes nothing when the write
  /// fails. Never throws.
  Future<Result<void, SettingsError>> setThemeMode(AppThemeMode mode);
}
