import 'package:core/core.dart';

import 'profile_module.dart';

abstract final class ProfileComponent {
  static const scope = 'profile';

  static void register(Registrar r) {
    ProfileModule(r);
  }
}
