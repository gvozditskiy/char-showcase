import 'package:char/l10n/l10n.dart';
import 'package:char/shell/launch/app_launcher.dart';
import 'package:char/shell/routing/app_router.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:settings_api/settings_api.dart';

class _MockLogger extends Mock implements Logger {}

class _MockPreferences extends Mock implements SharedPreferencesProvider {}

class _MockAppRouter extends Mock implements AppRouter {}

class _MockThemeSettings extends Mock implements ThemeSettingsRepository {}

class _RecordingLocaleSettings extends LocaleSettingsProvider {
  List<Locale>? initializedWith;

  @override
  void init(List<Locale> supportedLocales) {
    initializedWith = supportedLocales;
    super.init(supportedLocales);
  }
}

void main() {
  test('initialize loads preferences and resolves the locale against the supported ones', () async {
    final preferences = _MockPreferences();
    when(preferences.init).thenAnswer((_) async {});
    final localeSettings = _RecordingLocaleSettings();
    final launcher = AppLauncher(
      _MockLogger(),
      preferences,
      localeSettings,
      _MockAppRouter(),
      _MockThemeSettings(),
    );

    await launcher.initialize();

    verify(preferences.init).called(1);
    expect(localeSettings.initializedWith, AppLocalizations.supportedLocales);
  });
}
