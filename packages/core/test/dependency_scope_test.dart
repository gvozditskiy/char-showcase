import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

class A {}

class B {}

void main() {
  test('child resolves parent type', () {
    final a = A();
    final root = DependencyScope.root((r) => r.singleton<A>((_) => a));
    final child = root.child('c', (r) {});
    expect(child.get<A>(), same(a));
  });

  test('child registration is invisible to parent and siblings', () {
    final root = DependencyScope.root((r) {});
    final c1 = root.child('c1', (r) => r.singleton<B>((_) => B()));
    final c2 = root.child('c2', (r) {});
    expect(c1.get<B>(), isA<B>());
    expect(() => root.get<B>(), throwsStateError);
    expect(() => c2.get<B>(), throwsStateError);
  });

  test('singleton is created once, in the registering container', () {
    var count = 0;
    Resolver? seen;
    final root = DependencyScope.root(
      (r) => r.singleton<A>((res) {
        count++;
        seen = res;
        return A();
      }),
    );
    final child = root.child('c', (r) {});
    expect(child.get<A>(), same(root.get<A>()));
    expect(count, 1);
    expect(seen, same(root));
  });

  test('duplicate registration asserts', () {
    expect(
      () => DependencyScope.root((r) {
        r
          ..singleton<A>((_) => A())
          ..factory<A>((_) => A());
      }),
      throwsA(isA<AssertionError>()),
    );
  });

  test('dispose runs each disposer once, only for created', () async {
    final log = <String>[];
    DependencyScope.root((r) {
        r
          ..singleton<A>((_) => A(), dispose: (_) => log.add('A'))
          ..singleton<B>((_) => B(), dispose: (_) => log.add('B'))
          ..singleton<String>((_) => 's', dispose: (_) => log.add('S'));
      })
      ..get<B>()
      ..get<A>()
      ..dispose();
    await pumpEventQueue();
    expect(log, unorderedEquals(['A', 'B']));
  });

  test('get after dispose asserts', () {
    final root = DependencyScope.root((r) => r.singleton<A>((_) => A()))..dispose();
    expect(() => root.get<A>(), throwsA(isA<AssertionError>()));
  });

  test('factory returns new instances', () {
    final root = DependencyScope.root((r) => r.factory<A>((_) => A()));
    expect(root.get<A>(), isNot(same(root.get<A>())));
  });
}
