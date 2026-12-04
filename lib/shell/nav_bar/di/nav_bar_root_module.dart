import 'package:core/core.dart';
import 'package:navigation/navigation.dart';

import '../controller/nav_bar_controller.dart';

class NavBarRootModule {
  NavBarRootModule(Registrar r) : _r = r {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r.singleton<NavBarController>(
      (r) => NavBarController(r.get<AppNavigator>(), r.get<AnalyticsService>(), r.get<Logger>()),
    );
  }
}
