import 'package:equatable/equatable.dart';
import 'package:settings_api/settings_api.dart';

enum AppSettingsToastType { none, saveFailed }

class AppSettingsState extends Equatable {
  const AppSettingsState({required this.themeMode, this.toastType = AppSettingsToastType.none});

  const AppSettingsState.initial()
    : themeMode = AppThemeMode.system,
      toastType = AppSettingsToastType.none;

  final AppThemeMode themeMode;
  final AppSettingsToastType toastType;

  AppSettingsState copyWith({AppThemeMode? themeMode, AppSettingsToastType? toastType}) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      toastType: toastType ?? this.toastType,
    );
  }

  @override
  List<Object?> get props => [themeMode, toastType];
}
