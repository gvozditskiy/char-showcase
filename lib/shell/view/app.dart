import 'package:cards/l10n/l10n.dart' as cards_l10n;
import 'package:common_ui/common_ui.dart';
import 'package:common_ui/l10n/l10n.dart' as common_ui_l10n;
import 'package:core/core.dart';
import 'package:cyoc/l10n/l10n.dart' as cyoc_l10n;
import 'package:flutter/material.dart';
import 'package:profile/l10n/l10n.dart' as profile_l10n;
import 'package:settings_api/settings_api.dart';
import 'package:survey/l10n/l10n.dart' as survey_l10n;

import '../../l10n/l10n.dart';
import '../routing/app_router.dart';

class App extends StatefulWidget {
  const App({
    required this.router,
    required this.localeSettings,
    required this.themeSettings,
    super.key,
  });

  final AppRouter router;
  final LocaleSettingsProvider localeSettings;
  final ThemeSettingsRepository themeSettings;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final Stream<AppThemeMode> _themeMode = widget.themeSettings.watchThemeMode();

  @override
  Widget build(BuildContext context) {
    return AppStyle(
      child: StreamBuilder<AppThemeMode>(
        stream: _themeMode,
        initialData: widget.themeSettings.themeMode,
        builder: (context, snapshot) => ValueListenableBuilder<Locale>(
          valueListenable: widget.localeSettings.locale,
          builder: (context, locale, _) => MaterialApp.router(
            routerConfig: widget.router.router,
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            localizationsDelegates: const [
              ...AppLocalizations.localizationsDelegates,
              common_ui_l10n.AppLocalizations.delegate,
              cards_l10n.AppLocalizations.delegate,
              cyoc_l10n.AppLocalizations.delegate,
              profile_l10n.AppLocalizations.delegate,
              survey_l10n.AppLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: const CharPalette().toThemeData(),
            darkTheme: const CharPalette().toThemeData(isDark: true),
            themeMode: snapshot.data!.materialThemeMode,
          ),
        ),
      ),
    );
  }
}
