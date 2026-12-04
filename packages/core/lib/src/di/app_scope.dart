import 'package:flutter/widgets.dart';

import 'dependency_scope.dart';
import 'route_scope.dart';

/// Exposes the root [DependencyScope] of the app to the widget tree. [RouteScope] reads it to
/// create the scope of a route.
class AppScope extends InheritedWidget {
  const AppScope({required this.scope, required super.child, super.key});

  final DependencyScope scope;

  @override
  bool updateShouldNotify(AppScope oldWidget) => scope != oldWidget.scope;
}
