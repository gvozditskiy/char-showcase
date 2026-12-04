import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../locale/locale_defaults.dart';
import 'locale_resolver.dart';

/// Holds the locale the app resolved from the device and the supported locales.
///
/// [init] must run exactly once, by the app launcher, before any other member is used.
class LocaleSettingsProvider {
  LocaleSettingsProvider({List<Locale> Function()? preferredLocalesProvider})
    : _preferredLocalesProvider = preferredLocalesProvider ?? _platformLocales;

  final List<Locale> Function() _preferredLocalesProvider;
  final ValueNotifier<Locale> _locale = ValueNotifier(LocaleDefaults.fallbackLocale);

  static List<Locale> _platformLocales() => PlatformDispatcher.instance.locales;

  ValueListenable<Locale> get locale => _locale;

  Locale get resolvedLocale => _locale.value;

  String get resolvedLocaleTag => _locale.value.toLanguageTag();

  String get resolvedLanguageCode => _locale.value.languageCode.toLowerCase();

  /// Resolves the device locale against [supportedLocales]. Must run once before use.
  void init(List<Locale> supportedLocales) {
    _locale.value = LocaleResolver.resolve(
      preferredLocales: _preferredLocalesProvider(),
      supportedLocales: supportedLocales,
    );
  }
}
