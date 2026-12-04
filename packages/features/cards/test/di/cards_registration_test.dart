import 'package:cards/src/bloc/card_details/card_details_cubit.dart';
import 'package:cards/src/bloc/cards_feed/cards_feed_cubit.dart';
import 'package:cards/src/cards_exits.dart';
import 'package:cards/src/di/card_details_component.dart';
import 'package:cards/src/di/cards_component.dart';
import 'package:cards/src/usecase/like_character_use_case.dart';
import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';

class _MockCharacterRepository extends Mock implements CharacterRepository {}

class _MockCardsExits extends Mock implements CardsExits {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockLogger extends Mock implements Logger {}

void main() {
  late DependencyScope root;

  setUp(() {
    root = DependencyScope.root((r) {
      r
        ..singleton<CharacterRepository>((_) => _MockCharacterRepository())
        ..singleton<CardsExits>((_) => _MockCardsExits())
        ..singleton<AppNavigator>((_) => _MockAppNavigator())
        ..singleton<AnalyticsService>((_) => _MockAnalyticsService())
        ..singleton<Logger>((_) => _MockLogger());
    });
  });

  tearDown(() => root.dispose());

  test('feature scope resolves the feed cubit and closes it on dispose', () async {
    final feature = root.child(CardsComponent.scope, CardsComponent.register);
    final cubit = feature.get<CardsFeedCubit>();

    expect(feature.get<CardsFeedCubit>(), same(cubit));
    feature.dispose();
    await pumpEventQueue();
    expect(cubit.isClosed, isTrue);
  });

  test('details scope resolves its cubit, closes it on dispose and shares the use case', () async {
    final feature = root.child(CardsComponent.scope, CardsComponent.register);
    final details = feature.child(CardDetailsComponent.scope('1'), CardDetailsComponent.register);
    final cubit = details.get<CardDetailsCubit>();

    expect(details.get<CardDetailsCubit>(), same(cubit));
    expect(details.get<LikeCharacterUseCase>(), same(feature.get<LikeCharacterUseCase>()));
    details.dispose();
    await pumpEventQueue();
    expect(cubit.isClosed, isTrue);
    feature.dispose();
  });
}
