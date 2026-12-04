import 'package:core/core.dart';

import 'card_details_module.dart';

abstract final class CardDetailsComponent {
  static String scope(String characterId) => 'card:$characterId';

  static void register(Registrar r) {
    CardDetailsModule(r);
  }
}
