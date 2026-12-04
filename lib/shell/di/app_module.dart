import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:navigation/navigation.dart';
import 'package:settings_api/settings_api.dart';

import '../launch/app_launcher.dart';
import '../routing/app_router.dart';
import '../routing/go_router_navigator.dart';

class AppModule {
  AppModule(Registrar r) : _r = r {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r
      ..singleton<AssetBundle>((_) => rootBundle)
      ..singleton<Logger>((_) => LoggerImpl())
      ..singleton<SharedPreferencesProvider>((_) => SharedPreferencesProviderImpl())
      ..singleton<AnalyticsService>(
        (r) => AnalyticsService(
          trackers: <AnalyticsTracker>{LogAnalyticsTracker(r.get<Logger>())},
          interceptors: {LogInterceptor(r.get<Logger>())},
        ),
      )
      ..singleton<LocaleSettingsProvider>((_) => LocaleSettingsProvider())
      ..singleton<LocalizedConfigSelector>(
        (r) => LocalizedConfigSelector(r.get<LocaleSettingsProvider>()),
      )
      ..singleton<AppRouter>((_) => AppRouter())
      ..singleton<MainAppNavigator>(
        (r) => MainAppNavigator(r.get<AppRouter>().router, r.get<Logger>()),
        dispose: (navigator) => navigator.dispose(),
      )
      ..singleton<AppNavigator>((r) => r.get<MainAppNavigator>())
      ..singleton<AppLauncher>(
        (r) => AppLauncher(
          r.get<Logger>(),
          r.get<SharedPreferencesProvider>(),
          r.get<LocaleSettingsProvider>(),
          r.get<AppRouter>(),
          r.get<ThemeSettingsRepository>(),
        ),
      );
  }
}
