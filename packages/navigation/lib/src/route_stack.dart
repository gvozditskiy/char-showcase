import 'package:go_router/go_router.dart';

/// Queries a go_router match list, including shell and imperatively pushed routes.
abstract final class RouteStack {
  /// Whether a route named [routeName] is anywhere in [matches].
  static bool contains(RouteMatchList matches, String routeName) =>
      _anyNamed(matches.matches, routeName);

  static bool _anyNamed(List<RouteMatchBase> matches, String routeName) {
    for (final match in matches) {
      final route = match.route;
      if (route is GoRoute && route.name == routeName) return true;
      final nested = switch (match) {
        ShellRouteMatch() => match.matches,
        ImperativeRouteMatch() => match.matches.matches,
        _ => const <RouteMatchBase>[],
      };
      if (_anyNamed(nested, routeName)) return true;
    }
    return false;
  }
}
