import 'package:char/shell/di/main_component.dart';
import 'package:char/shell/launch/app_launcher.dart';
import 'package:char/shell/routing/app_router.dart';
import 'package:char/shell/view/app_root.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navigation/navigation.dart';
import 'package:profile/profile.dart';
import 'package:settings_api/settings_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app boots to the feed and opens appearance settings', (tester) async {
    final semantics = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    final container = DependencyScope.root(MainComponent.register);
    final launcher = container.get<AppLauncher>();
    await tester.runAsync(launcher.initialize);
    await tester.pumpWidget(
      AppRoot(
        scope: container,
        router: container.get<AppRouter>(),
        localeSettings: container.get<LocaleSettingsProvider>(),
        themeSettings: container.get<ThemeSettingsRepository>(),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(find.bySemanticsIdentifier('cards_feed_root_screen'), findsOneWidget);
    expect(find.bySemanticsIdentifier('root_tab_cards_button'), findsOneWidget);

    container.get<AppNavigator>().goNamed(ProfilePath.generalAppearance);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(find.text('Appearance'), findsWidgets);
    expect(find.bySemanticsIdentifier('cards_feed_root_screen'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    semantics.dispose();
  });
}
