import 'dart:convert';
import 'dart:io';

import 'package:characters_api/characters_api.dart';
import 'package:characters_api_testing/characters_api_testing.dart';
import 'package:characters_impl/src/mapper/character_json_mapper.dart';
import 'package:characters_impl/src/repository/fake_character_repository.dart';
import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingOnceBundle extends _FileBundle {
  bool _failed = false;

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    if (!_failed) {
      _failed = true;
      throw StateError('asset not ready');
    }
    return super.loadString(key, cache: cache);
  }
}

class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File('assets/characters/characters.json').readAsBytes();
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      utf8.decode((await load(key)).buffer.asUint8List());
}

void main() {
  Future<CharacterFeedModel> feed(
    CharacterRepository repository, {
    required int limit,
    String? cursor,
  }) async {
    final result = await repository.fetchCharacterFeed(limit: limit, cursor: cursor);
    return (result as Ok<CharacterFeedModel, CharacterError>).value;
  }

  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCharacterRepository repository;

  setUp(() {
    repository = FakeCharacterRepository(
      const CharacterJsonMapper(),
      bundle: _FileBundle(),
      fetchDelay: Duration.zero,
    );
  });

  CharacterRepositoryContract.run(
    () => FakeCharacterRepository(
      const CharacterJsonMapper(),
      bundle: _FileBundle(),
      fetchDelay: Duration.zero,
    ),
  );

  test('paging returns all 8 characters in order', () async {
    final ids = <String>[];
    String? cursor;
    do {
      final page = await feed(repository, limit: 3, cursor: cursor);
      ids.addAll(page.characters.map((character) => character.id));
      cursor = page.nextCursor;
    } while (cursor != null);

    final all = await repository.watchCharacters().first;
    expect(ids, hasLength(8));
    expect(ids, all.map((character) => character.id));
  });

  test('like and unlike flip hasFeedLike and emit', () async {
    final lists = <List<CharacterModel>>[];
    final subscription = repository.watchCharacters().listen(lists.add);
    await pumpEventQueue();
    final id = lists.first.first.id;

    await repository.likeFeedCharacter(id);
    await repository.unlikeFeedCharacter(id);
    await pumpEventQueue();
    await subscription.cancel();

    expect(lists[1].first.hasFeedLike, isTrue);
    expect(lists.last.first.hasFeedLike, isFalse);
  });

  test('created character comes first in the feed', () async {
    const created = CharacterModel(
      id: 'new',
      name: 'New',
      fullName: 'New One',
      age: 20,
      gender: [CharacterGender.female],
      cyoc: false,
      photos: [],
      publicBio: '',
    );

    final result = await repository.createCharacterFromGeneration(created);
    final page = await feed(repository, limit: 20);

    final stored = (await repository.watchCharacters().first).first;
    expect(result, const Ok<String, CharacterError>('new'));
    expect(stored.cyoc, isTrue);
    expect(page.characters.first.id, 'new');
    expect(page.characters, hasLength(9));
  });

  test('a created character does not shift later pages', () async {
    final firstPage = await feed(repository, limit: 3);
    await repository.createCharacterFromGeneration(
      const CharacterModel(
        id: 'new',
        name: 'New',
        fullName: 'New One',
        age: 20,
        gender: [CharacterGender.female],
        cyoc: false,
        photos: [],
        publicBio: '',
      ),
    );
    final secondPage = await feed(repository, limit: 3, cursor: firstPage.nextCursor);

    final all = await repository.watchCharacters().first;
    final baseIds = all.where((character) => !character.cyoc).map((character) => character.id);
    expect(secondPage.characters.map((character) => character.id), baseIds.skip(3).take(3));
  });

  test('a failed first load is retried on the next call', () async {
    final flaky = FakeCharacterRepository(
      const CharacterJsonMapper(),
      bundle: _FailingOnceBundle(),
      fetchDelay: Duration.zero,
    );

    final failed = await flaky.fetchCharacterFeed(limit: 3);
    final page = await feed(flaky, limit: 3);

    expect(failed, const Err<CharacterFeedModel, CharacterError>(CharacterError.failed));
    expect(page.characters, hasLength(3));
  });

  test('a failed load returns Err(failed) instead of throwing', () async {
    final flaky = FakeCharacterRepository(
      const CharacterJsonMapper(),
      bundle: _FailingOnceBundle(),
      fetchDelay: Duration.zero,
    );

    final result = await flaky.likeFeedCharacter('any');

    expect(result, const Err<void, CharacterError>(CharacterError.failed));
  });
}
