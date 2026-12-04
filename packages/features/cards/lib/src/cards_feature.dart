import 'package:go_router/go_router.dart';
import 'package:navigation/navigation.dart';

import 'route/cards_paths.dart';
import 'route/cards_routes.dart';

abstract final class CardsFeature {
  static RouteBase getFeatureGraph() => CardsRoutes.featureRoute();

  static void openFeature(AppNavigator navigator) => navigator.goNamed(CardsPath.cardsMain);
}
