import 'package:core/core.dart';
import 'package:go_router/go_router.dart';
import 'package:navigation/navigation.dart';

import '../bloc/cyoc_creation/cyoc_creation_cubit.dart';
import '../di/cyoc_component.dart';
import '../pages/cyoc_creation/cyoc_creation_page.dart';
import 'cyoc_navigation_source.dart';
import 'cyoc_paths.dart';

class CyocRoutes {
  const CyocRoutes();

  GoRoute creationRoute() {
    return CharRoute(
      pathInfo: CyocPath.creationPath,
      screenBuilder: (_, state) {
        final source = CyocNavigationSource.safeValueOf(
          state.uri.queryParameters[CyocPath.cyocSourceParam],
        );
        return RouteScope<CyocCreationCubit>(
          name: CyocComponent.scope,
          register: (r) => CyocComponent.register(r, source: source),
          builder: (context, cubit) => CyocCreationPage(cubit: cubit),
        );
      },
    );
  }
}
