import 'package:cards/cards.dart';
import 'package:cyoc/cyoc.dart';
import 'package:navigation/navigation.dart';
import 'package:rate_app/rate_app.dart';

class CardsExitsImpl implements CardsExits {
  const CardsExitsImpl(this._navigator, this._rateApp);

  final AppNavigator _navigator;
  final RateAppInputs _rateApp;

  @override
  void createCharacterRequested() =>
      CyocFeature.openCreateCharacter(_navigator, CyocNavigationSource.feedPromoCard);

  @override
  void characterLiked(String characterId) => _rateApp.offerAfterFirstLike();
}
