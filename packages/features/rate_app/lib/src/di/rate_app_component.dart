import 'package:core/core.dart';

import 'rate_app_module.dart';

abstract final class RateAppComponent {
  static const scope = 'rate_app';

  static void register(Registrar r) {
    RateAppModule(r);
  }
}
