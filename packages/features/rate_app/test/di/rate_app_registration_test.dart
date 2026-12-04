import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:rate_app/rate_app.dart';
import 'package:survey/src/handler/survey_handler_registry.dart';
import 'package:survey/survey.dart';

class _MockSharedPreferencesProvider extends Mock implements SharedPreferencesProvider {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockLogger extends Mock implements Logger {}

class _MockSurveyLauncher extends Mock implements SurveyLauncher {}

class _MockLocalizedConfigSelector extends Mock implements LocalizedConfigSelector {}

class _FakeAssetBundle extends Fake implements AssetBundle {}

class _MockAppNavigator extends Mock implements AppNavigator {}

void main() {
  test('registers the inputs', () {
    final root = DependencyScope.root((r) {
      r
        ..singleton<SharedPreferencesProvider>((_) => _MockSharedPreferencesProvider())
        ..singleton<AnalyticsService>((_) => _MockAnalyticsService())
        ..singleton<Logger>((_) => _MockLogger())
        ..singleton<SurveyLauncher>((_) => _MockSurveyLauncher())
        ..singleton<LocalizedConfigSelector>((_) => _MockLocalizedConfigSelector())
        ..singleton<AssetBundle>((_) => _FakeAssetBundle());
      RateAppComponent.register(r);
    });

    expect(root.get<RateAppInputs>(), isA<RateAppInputs>());
    expect(root.get<RateAppSurveyDefinition>().surveyId, 'rate_app');
    root.dispose();
  });

  test('survey handlers resolve through the registry', () {
    final root = DependencyScope.root((r) {
      r
        ..singleton<SharedPreferencesProvider>((_) => _MockSharedPreferencesProvider())
        ..singleton<AnalyticsService>((_) => _MockAnalyticsService())
        ..singleton<Logger>((_) => _MockLogger())
        ..singleton<AppNavigator>((_) => _MockAppNavigator())
        ..singleton<LocalizedConfigSelector>((_) => _MockLocalizedConfigSelector())
        ..singleton<AssetBundle>((_) => _FakeAssetBundle());
      RateAppComponent.register(r);
      r.singleton<SurveyCatalog>((r) => SurveyCatalog([r.get<RateAppSurveyDefinition>()]));
      SurveyKitComponent.register(r);
    });
    final registry = root.get<SurveyHandlerRegistry>();
    final context = SurveyHandlerContext(surveyId: 'rate_app', answers: SurveyRepository());

    expect(registry.create('rate_app_positive', context), isNotNull);
    expect(registry.create('rate_app_negative_feedback', context), isNotNull);
    root.dispose();
  });
}
