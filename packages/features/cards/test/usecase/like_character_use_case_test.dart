import 'package:cards/src/cards_exits.dart';
import 'package:cards/src/model/event/card_events.dart';
import 'package:cards/src/usecase/like_character_use_case.dart';
import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCharacterRepository extends Mock implements CharacterRepository {}

class _MockCardsExits extends Mock implements CardsExits {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _FakeAnalyticsEvent extends Fake implements AnalyticsEvent {}

void main() {
  const character = CharacterModel(
    id: 'character-1',
    name: 'Anna',
    fullName: 'Anna',
    age: 25,
    gender: [CharacterGender.female],
    cyoc: false,
    photos: [],
    publicBio: 'Bio',
  );

  late _MockCharacterRepository repository;
  late _MockCardsExits exits;
  late _MockAnalyticsService analytics;
  late LikeCharacterUseCase useCase;

  setUpAll(() => registerFallbackValue(_FakeAnalyticsEvent()));

  setUp(() {
    repository = _MockCharacterRepository();
    exits = _MockCardsExits();
    analytics = _MockAnalyticsService();
    when(() => analytics.trackEvent(any())).thenReturn(null);
    when(() => exits.characterLiked(any())).thenReturn(null);
    useCase = LikeCharacterUseCase(repository, exits, analytics);
  });

  group('LikeCharacterUseCase', () {
    test('like tracks the event and notifies the exits on success', () async {
      when(
        () => repository.likeFeedCharacter(character.id),
      ).thenAnswer((_) async => const Ok(null));

      final result = await useCase.like(character);

      expect(result, isA<Ok<void, CharacterError>>());
      verify(() => analytics.trackEvent(any(that: isA<CharacterLikedEvent>()))).called(1);
      verify(() => exits.characterLiked(character.id)).called(1);
    });

    test('like does not track or notify on failure', () async {
      when(
        () => repository.likeFeedCharacter(character.id),
      ).thenAnswer((_) async => const Err(CharacterError.failed));

      final result = await useCase.like(character);

      expect(result, isA<Err<void, CharacterError>>());
      verifyNever(() => analytics.trackEvent(any()));
      verifyNever(() => exits.characterLiked(any()));
    });

    test('unlike tracks the event on success without notifying the exits', () async {
      when(
        () => repository.unlikeFeedCharacter(character.id),
      ).thenAnswer((_) async => const Ok(null));

      await useCase.unlike(character);

      verify(() => analytics.trackEvent(any(that: isA<CharacterUnlikedEvent>()))).called(1);
      verifyNever(() => exits.characterLiked(any()));
    });

    test('unlike does not track on failure', () async {
      when(
        () => repository.unlikeFeedCharacter(character.id),
      ).thenAnswer((_) async => const Err(CharacterError.failed));

      await useCase.unlike(character);

      verifyNever(() => analytics.trackEvent(any()));
    });
  });
}
