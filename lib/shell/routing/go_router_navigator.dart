import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:navigation/navigation.dart';

class MainAppNavigator implements AppNavigator {
  MainAppNavigator(this._router, this._logger) {
    _router.routerDelegate.addListener(_onRouteChanged);
  }

  final GoRouter _router;
  final Logger _logger;

  void _onRouteChanged() {
    if (kDebugMode) {
      _logger.i('[AppRouter] : Current path ${_router.location}');
    }
  }

  void dispose() {
    _router.routerDelegate.removeListener(_onRouteChanged);
  }

  @override
  String get currentPath => _router.location;

  @override
  String get currentPathName => _router.state.name ?? '';

  @override
  void goNamed(
    PathInfo info, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
  }) {
    _logger.i('[AppRouter] : goNamed ${info.name}');
    _router.goNamed(info.name, pathParameters: params, queryParameters: queryParams);
  }

  @override
  void push(
    PathInfo info, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
  }) {
    if (currentPathName == info.name) {
      _logger.i('[AppRouter] : push ${info.name} skipped, already on top');
      return;
    }
    _logger.i('[AppRouter] : push ${info.name}');
    unawaited(_router.pushNamed(info.name, pathParameters: params, queryParameters: queryParams));
  }

  @override
  bool contains(PathInfo info) =>
      RouteStack.contains(_router.routerDelegate.currentConfiguration, info.name);

  @override
  void goBack() {
    _logger.i('[AppRouter] : goBack from ${_router.location}');
    _router.pop();
  }
}

extension LocationExtension on GoRouter {
  String get location {
    final RouteMatch lastMatch = routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : routerDelegate.currentConfiguration;
    return matchList.uri.toString();
  }
}
