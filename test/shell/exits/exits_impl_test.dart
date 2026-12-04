import 'package:cards/cards.dart';
import 'package:char/shell/exits/cards_exits_impl.dart';
import 'package:char/shell/exits/cyoc_exits_impl.dart';
import 'package:char/shell/exits/profile_exits_impl.dart';
import 'package:cyoc/cyoc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:rate_app/rate_app.dart';

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockRateAppInputs extends Mock implements RateAppInputs {}

void main() {
  late _MockAppNavigator navigator;
  late _MockRateAppInputs rateApp;

  setUpAll(() => registerFallbackValue(CardsPath.cardsMain));

  setUp(() {
    navigator = _MockAppNavigator();
    rateApp = _MockRateAppInputs();
  });

  test('cards createCharacterRequested pushes the creation flow from the feed promo', () {
    CardsExitsImpl(navigator, rateApp).createCharacterRequested();

    verify(
      () => navigator.push(
        any(),
        queryParams: {'cyocSourceParam': CyocNavigationSource.feedPromoCard.analyticsName},
      ),
    ).called(1);
  });

  test('cards characterLiked offers the rate app after the first like', () {
    CardsExitsImpl(navigator, rateApp).characterLiked('id');

    verify(() => rateApp.offerAfterFirstLike()).called(1);
  });

  test('cyoc characterCreated opens the cards feed', () {
    CyocExitsImpl(navigator).characterCreated('id');

    verify(() => navigator.goNamed(CardsPath.cardsMain)).called(1);
  });

  test('profile rateAppRequested shows the rate prompt', () {
    ProfileExitsImpl(rateApp).rateAppRequested();

    verify(() => rateApp.showRatePrompt()).called(1);
  });
}
