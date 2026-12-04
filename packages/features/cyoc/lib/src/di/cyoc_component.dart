import 'package:core/core.dart';

import '../route/cyoc_navigation_source.dart';
import 'cyoc_module.dart';

abstract final class CyocComponent {
  static const scope = 'cyoc';

  static void register(Registrar r, {required CyocNavigationSource source}) {
    CyocModule(r, source: source);
  }
}
