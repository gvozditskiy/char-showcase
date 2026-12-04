import 'package:core/core.dart';
import 'package:go_router/go_router.dart';
import 'package:navigation/navigation.dart';

import '../bloc/app_settings_cubit.dart';
import '../di/profile_component.dart';
import '../pages/general_appearance/general_appearance_page.dart';
import 'profile_paths.dart';

class ProfileRoutes {
  const ProfileRoutes();

  RouteBase generalAppearance() => CharRoute(
    pathInfo: ProfilePath.generalAppearance,
    screenBuilder: (context, state) => RouteScope<AppSettingsCubit>(
      name: ProfileComponent.scope,
      register: ProfileComponent.register,
      builder: (context, cubit) => GeneralAppearancePage(cubit: cubit),
    ),
  );
}
