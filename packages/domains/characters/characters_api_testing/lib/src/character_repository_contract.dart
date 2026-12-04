import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

abstract final class CharacterRepositoryContract {
  static void run(CharacterRepository Function() create) {
    group('CharacterRepository contract', () {
      late CharacterRepository repository;

      setUp(() => repository = create());

      Future<List<CharacterModel>> current() => repository.watchCharacters().first;

      test('watchCharacters emits the current list on subscribe', () async {
        final characters = await current();

        expect(characters, isNotEmpty);
      });

      test('like and unlike are reflected in watchCharacters', () async {
        final id = (await current()).first.id;
        final lists = <List<CharacterModel>>[];
        final subscription = repository.watchCharacters().listen(lists.add);
        await pumpEventQueue();

        await repository.likeFeedCharacter(id);
        await pumpEventQueue();
        expect(lists.last.firstWhere((c) => c.id == id).hasFeedLike, isTrue);

        await repository.unlikeFeedCharacter(id);
        await pumpEventQueue();
        expect(lists.last.firstWhere((c) => c.id == id).hasFeedLike, isFalse);
        await subscription.cancel();
      });

      test('created character appears in watchCharacters', () async {
        final template = (await current()).first;
        final lists = <List<CharacterModel>>[];
        final subscription = repository.watchCharacters().listen(lists.add);
        await pumpEventQueue();

        final result = await repository.createCharacterFromGeneration(
          template.copyWith(id: 'contract-created'),
        );
        await pumpEventQueue();
        await subscription.cancel();

        expect(result, const Ok<String, CharacterError>('contract-created'));
        expect(lists.last.map((c) => c.id), contains('contract-created'));
      });

      test('like of a known id returns Ok', () async {
        final id = (await current()).first.id;

        expect(await repository.likeFeedCharacter(id), const Ok<void, CharacterError>(null));
      });

      test('like and unlike of an unknown id return notFound and emit nothing', () async {
        final lists = <List<CharacterModel>>[];
        final subscription = repository.watchCharacters().listen(lists.add);
        await pumpEventQueue();
        final count = lists.length;

        final liked = await repository.likeFeedCharacter('unknown-id');
        final unliked = await repository.unlikeFeedCharacter('unknown-id');
        await pumpEventQueue();
        await subscription.cancel();

        expect(liked, const Err<void, CharacterError>(CharacterError.notFound));
        expect(unliked, const Err<void, CharacterError>(CharacterError.notFound));
        expect(lists, hasLength(count));
      });

      test('watchCharacter emits the current and the liked character', () async {
        final id = (await current()).first.id;
        final values = <CharacterModel?>[];
        final subscription = repository.watchCharacter(id).listen(values.add);
        await pumpEventQueue();
        expect(values.single?.id, id);

        await repository.likeFeedCharacter(id);
        await pumpEventQueue();
        await subscription.cancel();

        expect(values.last?.hasFeedLike, isTrue);
      });

      test('watchCharacter emits null for an unknown id', () async {
        expect(await repository.watchCharacter('unknown-id').first, isNull);
      });

      test('liking an already liked character emits nothing new', () async {
        final id = (await current()).first.id;
        await repository.likeFeedCharacter(id);
        final lists = <List<CharacterModel>>[];
        final subscription = repository.watchCharacters().listen(lists.add);
        await pumpEventQueue();
        final count = lists.length;

        await repository.likeFeedCharacter(id);
        await pumpEventQueue();
        await subscription.cancel();

        expect(lists, hasLength(count));
      });

      test('two subscribers each get the same non-empty current list', () async {
        final first = repository.watchCharacters().first;
        final second = repository.watchCharacters().first;
        final firstList = await first;

        expect(firstList, isNotEmpty);
        expect(await second, firstList);
      });

      test('watchCharacter emits after like and does not re-emit an equal value', () async {
        final id = (await current()).first.id;
        final values = <CharacterModel?>[];
        final subscription = repository.watchCharacter(id).listen(values.add);
        await pumpEventQueue();
        final initial = values.length;

        await repository.likeFeedCharacter(id);
        await pumpEventQueue();
        final afterLike = values.length;
        await repository.likeFeedCharacter(id);
        await pumpEventQueue();
        await subscription.cancel();

        expect(afterLike, initial + 1);
        expect(values.last?.hasFeedLike, isTrue);
        expect(values, hasLength(afterLike));
      });

      test('unlike of a known id returns Ok', () async {
        final id = (await current()).first.id;

        expect(await repository.unlikeFeedCharacter(id), const Ok<void, CharacterError>(null));
      });

      test('fetchCharacterFeed returns a non-empty first page and a next cursor', () async {
        final result = await repository.fetchCharacterFeed(limit: 1);

        expect(result, isA<Ok<CharacterFeedModel, CharacterError>>());
        final feed = (result as Ok<CharacterFeedModel, CharacterError>).value;
        expect(feed.characters, isNotEmpty);
        expect(feed.nextCursor, isNotNull);
      });

      test('after like then unlike the last emitted value has hasFeedLike false', () async {
        final id = (await current()).first.id;
        final values = <CharacterModel?>[];
        final subscription = repository.watchCharacter(id).listen(values.add);
        await pumpEventQueue();

        await repository.likeFeedCharacter(id);
        await repository.unlikeFeedCharacter(id);
        await pumpEventQueue();
        await subscription.cancel();

        expect(values.last?.hasFeedLike, isFalse);
      });
    });
  }
}
