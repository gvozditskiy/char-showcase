import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class A {}

class B {
  B(this.a);

  final A a;
}

void main() {
  testWidgets('RouteScope<A> receives its own A', (tester) async {
    final app = DependencyScope.root((r) {});
    final own = A();
    A? seen;
    await tester.pumpWidget(
      AppScope(
        scope: app,
        child: RouteScope<A>(
          name: 'r',
          register: (r) => r.singleton<A>((_) => own),
          builder: (context, a) {
            seen = a;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, same(own));
  });

  testWidgets('removing RouteScope disposes its singleton', (tester) async {
    final app = DependencyScope.root((r) {});
    var disposed = false;
    await tester.pumpWidget(
      AppScope(
        scope: app,
        child: RouteScope<A>(
          name: 'r',
          register: (r) => r.singleton<A>((_) => A(), dispose: (_) => disposed = true),
          builder: (context, a) => const SizedBox(),
        ),
      ),
    );
    expect(disposed, isFalse);
    await tester.pumpWidget(AppScope(scope: app, child: const SizedBox()));
    expect(disposed, isTrue);
  });

  testWidgets('nested RouteScope<B> gets the outer A', (tester) async {
    final app = DependencyScope.root((r) {});
    final outerA = A();
    B? seen;
    await tester.pumpWidget(
      AppScope(
        scope: app,
        child: RouteScope<A>(
          name: 'outer',
          register: (r) => r.singleton<A>((_) => outerA),
          builder: (context, a) => RouteScope<B>(
            name: 'inner',
            register: (r) => r.singleton<B>((r) => B(r.get<A>())),
            builder: (context, b) {
              seen = b;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(seen!.a, same(outerA));
  });

  testWidgets('T is resolved once across parent rebuilds', (tester) async {
    final app = DependencyScope.root((r) {});
    var calls = 0;
    Widget tree() => AppScope(
      scope: app,
      child: RouteScope<A>(
        name: 'r',
        register: (r) => r.factory<A>((_) {
          calls++;
          return A();
        }),
        builder: (context, a) => const SizedBox(),
      ),
    );
    await tester.pumpWidget(tree());
    await tester.pumpWidget(tree());
    expect(calls, 1);
  });

  testWidgets('removing FeatureScope disposes its singleton', (tester) async {
    final app = DependencyScope.root((r) {});
    var disposed = false;
    await tester.pumpWidget(
      AppScope(
        scope: app,
        child: FeatureScope(
          name: 'f',
          register: (r) => r.singleton<A>((_) => A(), dispose: (_) => disposed = true),
          child: RouteScope<A>(name: 'p', builder: (context, a) => const SizedBox()),
        ),
      ),
    );
    expect(disposed, isFalse);
    await tester.pumpWidget(AppScope(scope: app, child: const SizedBox()));
    expect(disposed, isTrue);
  });

  testWidgets('RouteScope without register shares the FeatureScope instance', (tester) async {
    final app = DependencyScope.root((r) {});
    final seen = <A>[];
    Widget page(String name) => RouteScope<A>(
      name: name,
      builder: (context, a) {
        seen.add(a);
        return const SizedBox();
      },
    );
    await tester.pumpWidget(
      AppScope(
        scope: app,
        child: FeatureScope(
          name: 'f',
          register: (r) => r.singleton<A>((_) => A()),
          child: Column(children: [page('p1'), page('p2')]),
        ),
      ),
    );
    expect(seen, hasLength(2));
    expect(seen[0], same(seen[1]));
  });

  testWidgets('nested lookup through FeatureScope reaches its A', (tester) async {
    final app = DependencyScope.root((r) {});
    final featureA = A();
    B? seen;
    await tester.pumpWidget(
      AppScope(
        scope: app,
        child: FeatureScope(
          name: 'f',
          register: (r) => r.singleton<A>((_) => featureA),
          child: RouteScope<B>(
            name: 'p',
            register: (r) => r.singleton<B>((r) => B(r.get<A>())),
            builder: (context, b) {
              seen = b;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(seen!.a, same(featureA));
  });
}
