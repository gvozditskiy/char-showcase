import 'package:go_router/go_router.dart';

import 'route/profile_routes.dart';

abstract final class ProfileFeature {
  static const _routes = ProfileRoutes();

  static RouteBase getFeatureGraph() => _routes.generalAppearance();
}
