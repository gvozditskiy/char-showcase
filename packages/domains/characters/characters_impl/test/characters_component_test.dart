import 'package:characters_api/characters_api.dart';
import 'package:characters_impl/characters_impl.dart';
import 'package:characters_impl/src/repository/fake_character_repository.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('registers one FakeCharacterRepository', () {
    final scope = DependencyScope.root(CharactersComponent.register);
    addTearDown(scope.dispose);

    final first = scope.get<CharacterRepository>();

    expect(first, isA<FakeCharacterRepository>());
    expect(scope.get<CharacterRepository>(), same(first));
  });

  test('disposing the scope closes the repository', () async {
    final scope = DependencyScope.root(CharactersComponent.register);
    final repository = scope.get<CharacterRepository>();
    final done = repository.watchCharacters().handleError((Object _) {}).drain<void>();

    scope.dispose();

    await done.timeout(const Duration(seconds: 5));
  });
}
