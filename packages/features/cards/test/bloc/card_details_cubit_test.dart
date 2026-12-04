import 'dart:async';

import 'package:cards/src/bloc/card_details/card_details_cubit.dart';
import 'package:cards/src/bloc/card_details/card_details_state.dart';
import 'package:cards/src/cards_exits.dart';
import 'package:cards/src/usecase/like_character_use_case.dart';
import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';

class _MockLogger extends Mock implements Logger {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockCardsExits extends Mock implements CardsExits {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockCharacterRepository extends Mock implements CharacterRepository {}

class _FakeAnalyticsEvent extends Fake implements AnalyticsEvent {}

void main() {
  late _MockCardsExits exits;
  late _MockCharacterRepository characterRepository;
  late _MockAnalyticsService analyticsService;
  late StreamController<CharacterModel?> controller;
  late CardDetailsCubit cubit;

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

  setUpAll(() {
    registerFallbackValue(_FakeAnalyticsEvent());
    registerFallbackValue(character);
  });

  setUp(() {
    controller = StreamController<CharacterModel?>.broadcast();
    exits = _MockCardsExits();
    characterRepository = _MockCharacterRepository();
    analyticsService = _MockAnalyticsService();
    when(() => analyticsService.trackEvent(any())).thenReturn(null);
    when(() => exits.characterLiked(any())).thenReturn(null);
    cubit = CardDetailsCubit(
      _MockLogger(),
      _MockAppNavigator(),
      analyticsService,
      characterRepository,
      LikeCharacterUseCase(characterRepository, exits, analyticsService),
    );
  });

  tearDown(() async {
    await cubit.close();
    await controller.close();
  });

  group('CardDetailsCubit', () {
    void stubWatch(CharacterModel? initial) {
      when(() => characterRepository.watchCharacter(any())).thenAnswer((_) {
        if (initial != null) {
          Timer.run(() => controller.add(initial));
        }
        return controller.stream;
      });
    }

    test('loads the character by id', () async {
      stubWatch(character);

      cubit.onOpened(character.id);
      await pumpEventQueue();

      expect(cubit.state.character, character);
      expect(cubit.state.loadingInfo, isFalse);
      verify(() => analyticsService.trackEvent(any())).called(1);
    });

    test('stays empty when the character is not found', () async {
      when(() => characterRepository.watchCharacter('missing')).thenAnswer((_) {
        Timer.run(() => controller.add(null));
        return controller.stream;
      });

      cubit.onOpened('missing');
      await pumpEventQueue();

      expect(cubit.state.character, isNull);
      expect(cubit.state.loadingInfo, isFalse);
    });

    test('like keeps the character until the stream emits and notifies the exits', () async {
      stubWatch(character);
      when(
        () => characterRepository.likeFeedCharacter(character.id),
      ).thenAnswer((_) async => const Ok(null));
      cubit.onOpened(character.id);
      await pumpEventQueue();

      await cubit.onLike();

      expect(cubit.state.character?.hasFeedLike, isFalse);
      verify(() => exits.characterLiked(character.id)).called(1);

      controller.add(character.copyWith(hasFeedLike: true));
      await pumpEventQueue();

      expect(cubit.state.character?.hasFeedLike, isTrue);
    });

    test('like failure keeps like error toast until it is shown', () async {
      stubWatch(character);
      when(
        () => characterRepository.likeFeedCharacter(character.id),
      ).thenAnswer((_) async => const Err(CharacterError.failed));
      cubit.onOpened(character.id);
      await pumpEventQueue();

      await cubit.onLike();

      expect(cubit.state.toastType, CardDetailsToastType.likeError);
      expect(cubit.state.processing, isFalse);
      expect(cubit.state.character?.hasFeedLike, isFalse);

      cubit.onToastShown();

      expect(cubit.state.toastType, CardDetailsToastType.none);
    });

    test('unlike failure emits like error toast', () async {
      stubWatch(character.copyWith(hasFeedLike: true));
      when(
        () => characterRepository.unlikeFeedCharacter(character.id),
      ).thenAnswer((_) async => const Err(CharacterError.failed));
      cubit.onOpened(character.id);
      await pumpEventQueue();

      await cubit.onUnlike();

      expect(cubit.state.toastType, CardDetailsToastType.likeError);
      expect(cubit.state.character?.hasFeedLike, isTrue);
    });
  });
}
