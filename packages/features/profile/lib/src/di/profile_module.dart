import 'dart:async';

import 'package:core/core.dart';
import 'package:settings_api/settings_api.dart';

import '../bloc/app_settings_cubit.dart';
import '../profile_exits.dart';

class ProfileModule {
  ProfileModule(this._r) {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r.singleton<AppSettingsCubit>(
      (r) => AppSettingsCubit(r.get<ThemeSettingsRepository>(), r.get<ProfileExits>()),
      dispose: (c) => unawaited(c.close()),
    );
  }
}
