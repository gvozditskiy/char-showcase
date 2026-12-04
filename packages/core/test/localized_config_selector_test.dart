import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const supportedLocales = [Locale('en'), Locale('es')];

  const config = <String, dynamic>{
    'en': {'title': 'Rate Char'},
    'es': {'title': 'Valora Char'},
  };

  LocalizedConfigSelector selectorFor(List<Locale> deviceLocales) {
    final provider = LocaleSettingsProvider(preferredLocalesProvider: () => deviceLocales)
      ..init(supportedLocales);
    return LocalizedConfigSelector(provider);
  }

  group('LocalizedConfigSelector', () {
    test('selects the map of the resolved device locale', () {
      final selector = selectorFor(const [Locale('es', 'MX')]);

      expect(selector.selectMap(config), {'title': 'Valora Char'});
    });

    test('falls back to en when the device locale is not supported', () {
      final selector = selectorFor(const [Locale('ja')]);

      expect(selector.selectMap(config), {'title': 'Rate Char'});
    });

    test('falls back to en when the config has no key for the resolved locale', () {
      final selector = selectorFor(const [Locale('es')]);

      expect(
        selector.selectList<String>(const <String, dynamic>{
          'en': ['Ava', 'Emma'],
        }),
        ['Ava', 'Emma'],
      );
    });
  });
}
