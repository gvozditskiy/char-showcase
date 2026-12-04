import 'package:core/core.dart';

import 'nav_bar_root_module.dart';

abstract final class NavBarRootComponent {
  static const scope = 'nav_bar';

  static void register(Registrar r) {
    NavBarRootModule(r);
  }
}
