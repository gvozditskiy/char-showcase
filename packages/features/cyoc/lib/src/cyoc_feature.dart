import 'package:go_router/go_router.dart';
import 'package:navigation/navigation.dart';

import 'route/cyoc_navigation_source.dart';
import 'route/cyoc_paths.dart';
import 'route/cyoc_routes.dart';

abstract final class CyocFeature {
  static const _routes = CyocRoutes();

  static List<RouteBase> getFeatureGraph() => [_routes.creationRoute()];

  static void openCreateCharacter(AppNavigator navigator, CyocNavigationSource source) => navigator
      .push(CyocPath.creationPath, queryParams: {CyocPath.cyocSourceParam: source.analyticsName});
}
