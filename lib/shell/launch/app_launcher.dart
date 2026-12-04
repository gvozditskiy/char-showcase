import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:settings_api/settings_api.dart';

import '../../l10n/l10n.dart';
import '../routing/app_router.dart';
import '../view/app_root.dart';

class AppLauncher {
  AppLauncher(
    this._logger,
    this._preferences,
    this._localeSettings,
    this._router,
    this._themeSettings,
  );

  final Logger _logger;
  final SharedPreferencesProvider _preferences;
  final LocaleSettingsProvider _localeSettings;
  final AppRouter _router;
  final ThemeSettingsRepository _themeSettings;

  Future<void> initialize() async {
    await _preferences.init();
    _localeSettings.init(AppLocalizations.supportedLocales);
  }

  void run(DependencyScope scope) {
    runZonedGuarded(
      () async {
        WidgetsFlutterBinding.ensureInitialized();
        FlutterError.onError = (details) {
          _logger.e(
            details.exceptionAsString(),
            error: details,
            stackTrace: details.stack,
            fatal: true,
          );
        };
        await initialize();
        runApp(
          AppRoot(
            scope: scope,
            router: _router,
            localeSettings: _localeSettings,
            themeSettings: _themeSettings,
          ),
        );
      },
      (error, stackTrace) {
        _logger.e(error.toString(), stackTrace: stackTrace);
      },
    );
  }
}
