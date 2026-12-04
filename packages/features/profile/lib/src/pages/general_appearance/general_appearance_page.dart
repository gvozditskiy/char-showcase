import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:settings_api/settings_api.dart';

import '../../../l10n/l10n.dart' as profile;
import '../../bloc/app_settings_cubit.dart';
import '../../bloc/app_settings_cubit_state.dart';
import '../../constants/profile_constants.dart';
import '../../constants/profile_dimens.dart';
import '../../widgets/settings_menu_row.dart';
import '../../widgets/settings_section.dart';

class GeneralAppearancePage extends StatefulWidget {
  const GeneralAppearancePage({required this.cubit, super.key});

  final AppSettingsCubit cubit;

  @override
  State<GeneralAppearancePage> createState() => _GeneralAppearancePageState();
}

class _GeneralAppearancePageState extends State<GeneralAppearancePage> {
  AppSettingsCubit get _cubit => widget.cubit;

  @override
  void initState() {
    super.initState();
    widget.cubit.onOpened();
  }

  void _handleToast(BuildContext context, AppSettingsState state) {
    if (state.toastType == AppSettingsToastType.none) return;
    context.showToast(profile.AppLocalizations.of(context).profileSettingsSaveFailed);
    _cubit.onToastShown();
  }

  @override
  Widget build(BuildContext context) {
    final strings = profile.AppLocalizations.of(context);
    return PageScaffold(
      toolbar: CharToolbar(title: strings.profileSettingsAppearance),
      builder: (context, {required keyboardOpened}) => SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: ProfileConstants.mainHorizontalPadding),
        child: BlocConsumer<AppSettingsCubit, AppSettingsState>(
          bloc: _cubit,
          listenWhen: (previous, current) => previous.toastType != current.toastType,
          listener: _handleToast,
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: context.appStyle.spacing.space5),
              SettingsSection(
                title: strings.profileSettingsAppMode,
                description: strings.profileSettingsAppearanceDescription,
                children: [
                  SettingsToggleTile(
                    title: strings.profileSettingsThemeSystem,
                    value: state.themeMode == AppThemeMode.system,
                    onChanged: (_) => _cubit.onThemeModeSelected(AppThemeMode.system),
                    semanticsIdentifier: 'settings_theme_system_toggle',
                  ),
                  SettingsToggleTile(
                    title: strings.profileSettingsThemeLight,
                    value: state.themeMode == AppThemeMode.light,
                    onChanged: (_) => _cubit.onThemeModeSelected(AppThemeMode.light),
                    semanticsIdentifier: 'settings_theme_light_toggle',
                  ),
                  SettingsToggleTile(
                    title: strings.profileSettingsThemeDark,
                    value: state.themeMode == AppThemeMode.dark,
                    onChanged: (_) => _cubit.onThemeModeSelected(AppThemeMode.dark),
                    semanticsIdentifier: 'settings_theme_dark_toggle',
                  ),
                ],
              ),
              SizedBox(height: context.appStyle.spacing.space5),
              SettingsMenuRow(
                label: strings.profileRate,
                iconAssetPath: ProfileConstants.icRateApp,
                onPressed: _cubit.onRateTap,
                semanticsIdentifier: 'settings_rate_button',
              ),
              const SizedBox(height: ProfileDimens.pageBottomPadding),
            ],
          ),
        ),
      ),
    );
  }
}
