import 'dart:async';

import 'package:get_it/get_it.dart';

/// Read side of a container. Lookup goes to the parent only, never to children.
abstract interface class Resolver {
  /// Returns the registered `T` or throws [StateError].
  T get<T extends Object>();
}

/// Write side of a container. One type per container; a duplicate asserts.
abstract interface class Registrar {
  /// Registers a lazily created, cached [T]. `dispose` runs when the container is disposed.
  void singleton<T extends Object>(
    T Function(Resolver r) create, {
    void Function(T value)? dispose,
  });

  /// Registers a [T] built anew on every lookup.
  void factory<T extends Object>(T Function(Resolver r) create);
}

/// A node in a tree of containers. Lookup goes to the parent only, one type per
/// container, and the creator disposes: whoever calls `root` or `child` must call `dispose`.
final class DependencyScope implements Resolver, Registrar {
  DependencyScope.root(void Function(Registrar r) register) : name = 'app', _parent = null {
    register(this);
  }

  DependencyScope._child(
    this.name,
    DependencyScope this._parent,
    void Function(Registrar r) register,
  ) {
    register(this);
  }

  final String name;
  final DependencyScope? _parent;
  final GetIt _getIt = GetIt.asNewInstance();
  bool _disposed = false;

  /// Creates a child container that falls back to this one on lookup. The caller disposes it.
  DependencyScope child(String name, void Function(Registrar r) register) {
    assert(!_disposed, '$this is disposed');
    return DependencyScope._child(name, this, register);
  }

  @override
  void singleton<T extends Object>(
    T Function(Resolver r) create, {
    void Function(T value)? dispose,
  }) {
    _assertFree<T>();
    _getIt.registerLazySingleton<T>(() => create(this), dispose: dispose);
  }

  @override
  void factory<T extends Object>(T Function(Resolver r) create) {
    _assertFree<T>();
    _getIt.registerFactory<T>(() => create(this));
  }

  @override
  T get<T extends Object>() => _find<T>() ?? (throw StateError('$T not found from $name'));

  T? _find<T extends Object>() {
    assert(!_disposed, '$this is disposed');
    return _getIt.isRegistered<T>() ? _getIt.get<T>() : _parent?._find<T>();
  }

  /// Releases every singleton registered here. Must be called once by whoever created the scope.
  void dispose() {
    assert(!_disposed, '$this is disposed');
    _disposed = true;
    unawaited(_getIt.reset());
  }

  void _assertFree<T extends Object>() {
    assert(!_disposed, '$this is disposed');
    assert(!_getIt.isRegistered<T>(), '$T is already registered in $name');
  }

  @override
  String toString() => 'DependencyScope($name)';
}
