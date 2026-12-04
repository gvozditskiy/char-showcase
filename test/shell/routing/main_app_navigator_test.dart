import 'dart:async';

import 'package:char/shell/routing/go_router_navigator.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';

class _MockLogger extends Mock implements Logger {}

class _TestPath extends PathInfo {
  const _TestPath(super.path, super.name);
}

void main() {
  const home = _TestPath('/', 'home');
  const details = _TestPath('/details', 'details');

  testWidgets('push skips a route that is already on top', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(name: home.name, path: home.path, builder: (_, _) => const Text('home')),
        GoRoute(name: details.name, path: details.path, builder: (_, _) => const Text('details')),
      ],
    );
    final navigator = MainAppNavigator(router, _MockLogger());
    addTearDown(() {
      navigator.dispose();
      router.dispose();
    });
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    navigator.push(details);
    await tester.pumpAndSettle();
    expect(navigator.currentPathName, details.name);

    navigator.push(details);
    await tester.pumpAndSettle();
    navigator.goBack();
    await tester.pumpAndSettle();

    expect(navigator.currentPathName, home.name);
    expect(navigator.contains(details), isFalse);
  });

  testWidgets('contains finds a pushed route anywhere in the stack', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(name: home.name, path: home.path, builder: (_, _) => const Text('home')),
        GoRoute(name: details.name, path: details.path, builder: (_, _) => const Text('details')),
      ],
    );
    final navigator = MainAppNavigator(router, _MockLogger());
    addTearDown(() {
      navigator.dispose();
      router.dispose();
    });
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    unawaited(router.push(details.path));
    await tester.pumpAndSettle();

    expect(navigator.contains(details), isTrue);
  });
}
