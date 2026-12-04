import 'package:cards/cards.dart';
import 'package:char/shell/di/main_component.dart';
import 'package:char/shell/launch/app_launcher.dart';
import 'package:char/shell/nav_bar/controller/nav_bar_controller.dart';
import 'package:char/shell/nav_bar/di/nav_bar_root_component.dart';
import 'package:char/shell/routing/app_router.dart';
import 'package:core/core.dart';
import 'package:cyoc/cyoc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navigation/navigation.dart';
import 'package:profile/profile.dart';
import 'package:settings_api/settings_api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:survey/survey.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every app singleton resolves to one shared instance and disposes cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final container = DependencyScope.root(MainComponent.register);
    await container.get<SharedPreferencesProvider>().init();

    void expectSingleton<T extends Object>() {
      expect(container.get<T>(), same(container.get<T>()), reason: '$T');
    }

    expectSingleton<AssetBundle>();
    expectSingleton<Logger>();
    expectSingleton<SharedPreferencesProvider>();
    expectSingleton<AnalyticsService>();
    expectSingleton<LocaleSettingsProvider>();
    expectSingleton<LocalizedConfigSelector>();
    expectSingleton<AppRouter>();
    expectSingleton<AppNavigator>();
    expectSingleton<AppLauncher>();
    expectSingleton<CardsExits>();
    expectSingleton<CyocExits>();
    expectSingleton<ProfileExits>();
    expectSingleton<SurveyCatalog>();
    expectSingleton<ThemeSettingsRepository>();

    final navBar = container.child(NavBarRootComponent.scope, NavBarRootComponent.register);
    expect(navBar.get<NavBarController>(), same(navBar.get<NavBarController>()));

    navBar.dispose();
    container.dispose();
  });
}
