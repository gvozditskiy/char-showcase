import 'package:cards/cards.dart';
import 'package:common_ui/common_ui.dart';
import 'package:core/core.dart';
import 'package:cyoc/cyoc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:navigation/navigation.dart';
import 'package:profile/profile.dart';
import 'package:survey/survey.dart';

import '../constants/shell_durations.dart';
import '../nav_bar/controller/nav_bar_controller.dart';
import '../nav_bar/di/nav_bar_root_component.dart';
import '../nav_bar/widget/nav_bar_host.dart';

class AppRouter {
  final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final _shellKey = GlobalKey<NavigatorState>(debugLabel: 'shell');
  final _navBarShellKey = GlobalKey<NavigatorState>(debugLabel: 'navBarShell');

  late final GoRouter router = _buildRouter();

  GoRouter _buildRouter() {
    final shellNavigatorCardsKey = GlobalKey<NavigatorState>(debugLabel: 'shellCards');
    final shellNavigatorProfileKey = GlobalKey<NavigatorState>(debugLabel: 'shellProfile');

    return GoRouter(
      debugLogDiagnostics: kDebugMode,
      navigatorKey: _rootKey,
      initialLocation: CardsPath.cardsMain.path,
      routes: [
        CharShellRoute(
          key: _shellKey,
          screenBuilder: (shellContext, state, child) => AppScaffold(body: child),
          routes: [
            CharShellRoute(
              key: _navBarShellKey,
              restorationScopeId: 'navBarShell',
              transitionType: const TransitionTypeFade(
                transitionDuration: ShellDurations.navBarRouteFade,
              ),
              screenBuilder: (shellContext, state, child) => child,
              routes: [
                StatefulShellRoute.indexedStack(
                  pageBuilder: (context, state, navigationShell) => NoTransitionPage(
                    child: RouteScope<NavBarController>(
                      name: NavBarRootComponent.scope,
                      register: NavBarRootComponent.register,
                      builder: (context, controller) =>
                          NavBarHost(controller: controller, navigationShell: navigationShell),
                    ),
                  ),
                  branches: [
                    StatefulShellBranch(
                      navigatorKey: shellNavigatorCardsKey,
                      routes: [CardsFeature.getFeatureGraph()],
                    ),
                    StatefulShellBranch(
                      navigatorKey: shellNavigatorProfileKey,
                      routes: [ProfileFeature.getFeatureGraph()],
                    ),
                  ],
                ),
              ],
            ),
            ...CyocFeature.getFeatureGraph(),
            SurveyFeature.getSurveyRoute(parentNavigatorKey: _shellKey),
          ],
        ),
      ],
    );
  }
}
