import 'package:core/core.dart';

import 'settings_module.dart';

abstract final class SettingsComponent {
  static const scope = 'settings';

  static void register(Registrar r) {
    SettingsModule(r);
  }
}
