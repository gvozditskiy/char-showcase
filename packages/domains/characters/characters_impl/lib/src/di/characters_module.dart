import 'dart:async';

import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';

import '../mapper/character_json_mapper.dart';
import '../repository/fake_character_repository.dart';

class CharactersModule {
  CharactersModule(this._r) {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r
      ..singleton<FakeCharacterRepository>(
        (r) => FakeCharacterRepository(const CharacterJsonMapper()),
        dispose: (repo) => unawaited(repo.dispose()),
      )
      ..singleton<CharacterRepository>((r) => r.get<FakeCharacterRepository>());
  }
}
