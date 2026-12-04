import 'package:core/core.dart';

import 'characters_module.dart';

abstract final class CharactersComponent {
  static const scope = 'characters';

  static void register(Registrar r) {
    CharactersModule(r);
  }
}
