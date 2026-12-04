import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:navigation/navigation.dart';

void main() {
  testWidgets('RouteStack.contains follows pushes and pops', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(name: 'a', path: '/', builder: (_, _) => const Text('a')),
        GoRoute(name: 'b', path: '/b', builder: (_, _) => const Text('b')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    bool contains() => RouteStack.contains(router.routerDelegate.currentConfiguration, 'b');

    expect(contains(), isFalse);

    unawaited(router.push('/b'));
    await tester.pumpAndSettle();
    expect(contains(), isTrue);

    router.pop();
    await tester.pumpAndSettle();
    expect(contains(), isFalse);
  });
}
