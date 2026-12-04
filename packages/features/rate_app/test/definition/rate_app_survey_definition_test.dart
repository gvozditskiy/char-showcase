import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rate_app/rate_app.dart';
import 'package:rate_app/src/handler/rate_app_negative_feedback_handler.dart';
import 'package:rate_app/src/handler/rate_app_system_rating_handler.dart';
import 'package:rate_app/src/repository/rate_app_repository.dart';
import 'package:rate_app/src/usecase/open_email_composer_use_case.dart';
import 'package:survey/survey.dart';

class _FakeAssetBundle extends Fake implements AssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async => '{"en":{"a":1}}';
}

class _MockSelector extends Mock implements LocalizedConfigSelector {}

class _MockInAppReview extends Mock implements InAppReview {}

class _MockRepository extends Mock implements RateAppRepository {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockLogger extends Mock implements Logger {}

void main() {
  late _MockSelector selector;
  late RateAppSurveyDefinition definition;

  setUp(() {
    selector = _MockSelector();
    definition = RateAppSurveyDefinition(
      _FakeAssetBundle(),
      selector,
      _MockInAppReview(),
      _MockRepository(),
      const OpenEmailComposerUseCase(),
      _MockAnalyticsService(),
      _MockLogger(),
    );
  });

  test('loadConfig returns the localized map from the bundle', () async {
    when(() => selector.selectMap(any<dynamic>())).thenReturn({'a': 1});

    expect(await definition.loadConfig(), {'a': 1});
    verify(
      () => selector.selectMap({
        'en': {'a': 1},
      }),
    ).called(1);
  });

  test('eventHandlers builds the matching handler types', () {
    final context = SurveyHandlerContext(surveyId: 'rate_app', answers: SurveyRepository());
    final handlers = definition.eventHandlers;

    expect(handlers.keys, {'rate_app_positive', 'rate_app_negative_feedback'});
    expect(handlers['rate_app_positive']!(context), isA<RateAppSystemRatingHandler>());
    expect(handlers['rate_app_negative_feedback']!(context), isA<RateAppNegativeFeedbackHandler>());
  });
}
