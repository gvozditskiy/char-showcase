import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:settings_api/settings_api.dart';

import '../profile_exits.dart';
import 'app_settings_cubit_state.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> with SafeCubit<AppSettingsState> {
  AppSettingsCubit(this._repository, this._exits) : super(const AppSettingsState.initial());

  final ThemeSettingsRepository _repository;
  final ProfileExits _exits;
  StreamSubscription<AppThemeMode>? _subscription;

  void onOpened() {
    if (_subscription != null) {
      return;
    }
    _subscription = _repository.watchThemeMode().listen(
      (mode) => safeEmit(state.copyWith(themeMode: mode)),
    );
  }

  Future<void> onThemeModeSelected(AppThemeMode mode) async {
    final result = await _repository.setThemeMode(mode);
    if (result is Err) {
      safeEmit(state.copyWith(toastType: AppSettingsToastType.saveFailed));
    }
  }

  void onToastShown() {
    if (state.toastType == AppSettingsToastType.none) {
      return;
    }
    safeEmit(state.copyWith(toastType: AppSettingsToastType.none));
  }

  void onRateTap() => _exits.rateAppRequested();

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
