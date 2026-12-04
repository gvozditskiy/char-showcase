import 'package:flutter/widgets.dart';

import 'app_scope.dart';
import 'dependency_scope.dart';

/// A route declares by [T] the one object it needs; dependencies reach widgets only through
/// constructors. [T] is resolved once from the route's own scope, which is disposed with the route.
/// Pass [register] only for a page tied to an entity id; without it [T] comes from the parent
/// chain, usually the feature's [FeatureScope].
/// Must be placed under an [AppScope], a [FeatureScope] or another [RouteScope], whose scope
/// becomes its parent.
class RouteScope<T extends Object> extends StatefulWidget {
  const RouteScope({required this.name, required this.builder, this.register, super.key});

  final String name;
  final void Function(Registrar r)? register;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<RouteScope<T>> createState() => _RouteScopeState<T>();
}

class _RouteScopeState<T extends Object> extends State<RouteScope<T>> {
  late final DependencyScope _scope;
  late final T _value;

  static void _noRegistrations(Registrar r) {}

  @override
  void initState() {
    super.initState();
    _scope = _Parent.scope(context).child(widget.name, widget.register ?? _noRegistrations);
    _value = _scope.get<T>();
  }

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _RouteScopeInherited(
    scope: _scope,
    child: Builder(builder: (context) => widget.builder(context, _value)),
  );
}

class _RouteScopeInherited extends InheritedWidget {
  const _RouteScopeInherited({required this.scope, required super.child});

  final DependencyScope scope;

  @override
  bool updateShouldNotify(_RouteScopeInherited oldWidget) => scope != oldWidget.scope;
}

/// The one scope of a feature, placed at the feature's root route. Its registrations are shared
/// by every [RouteScope] below it; it is disposed with the feature's root route.
/// Must be placed under an [AppScope], another [FeatureScope] or a [RouteScope].
class FeatureScope extends StatefulWidget {
  const FeatureScope({required this.name, required this.register, required this.child, super.key});

  final String name;
  final void Function(Registrar r) register;
  final Widget child;

  @override
  State<FeatureScope> createState() => _FeatureScopeState();
}

class _FeatureScopeState extends State<FeatureScope> {
  late final DependencyScope _scope;

  @override
  void initState() {
    super.initState();
    _scope = _Parent.scope(context).child(widget.name, widget.register);
  }

  @override
  void dispose() {
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _RouteScopeInherited(scope: _scope, child: widget.child);
}

abstract final class _Parent {
  static DependencyScope scope(BuildContext context) {
    final inherited = context.getInheritedWidgetOfExactType<_RouteScopeInherited>();
    if (inherited != null) return inherited.scope;
    final app = context.getInheritedWidgetOfExactType<AppScope>();
    if (app == null) throw StateError('Scope must be placed under an AppScope');
    return app.scope;
  }
}
