import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:settings_api/settings_api.dart';

import '../routing/app_router.dart';
import 'app.dart';

class AppRoot extends StatelessWidget {
  const AppRoot({
    required this.scope,
    required this.router,
    required this.localeSettings,
    required this.themeSettings,
    super.key,
  });

  final DependencyScope scope;
  final AppRouter router;
  final LocaleSettingsProvider localeSettings;
  final ThemeSettingsRepository themeSettings;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      scope: scope,
      child: App(router: router, localeSettings: localeSettings, themeSettings: themeSettings),
    );
  }
}
