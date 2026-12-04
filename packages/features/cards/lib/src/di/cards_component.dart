import 'package:core/core.dart';

import 'cards_module.dart';

abstract final class CardsComponent {
  static const scope = 'cards';

  static void register(Registrar r) {
    CardsModule(r);
  }
}
