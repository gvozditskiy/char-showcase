import 'package:navigation/navigation.dart';

class CardsPath extends PathInfo {
  const CardsPath(super.path, super.name);

  static const characterIdParam = 'characterId';

  static const cardsMain = CardsPath('/cards', 'cards_deck');
  static const cardDetails = CardsPath(':characterId', 'card_details');
}
