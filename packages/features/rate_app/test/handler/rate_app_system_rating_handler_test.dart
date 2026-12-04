import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rate_app/src/handler/rate_app_system_rating_handler.dart';
import 'package:rate_app/src/repository/rate_app_repository.dart';
import 'package:survey/survey.dart';

class _InMemoryPreferences implements SharedPreferencesProvider {
  final Map<String, Object> _values = {};

  @override
  Future<void> init() async {}

  @override
  String? getString(String key) => _values[key] as String?;

  @override
  Future<bool> setString(String key, String value) async {
    _values[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _values[key] as bool?;

  @override
  Future<bool> setBool(String key, {required bool value}) async {
    _values[key] = value;
    return true;
  }
}

class _FakeScreen extends Fake implements SurveyScreenModel {
  _FakeScreen(this.key);

  @override
  final String key;
}

class _MockInAppReview extends Mock implements InAppReview {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockLogger extends Mock implements Logger {}

class _FakeAnalyticsEvent extends Fake implements AnalyticsEvent {}

void main() {
  late _MockInAppReview inAppReview;
  late RateAppRepository repository;
  late RateAppSystemRatingHandler handler;

  setUpAll(() => registerFallbackValue(_FakeAnalyticsEvent()));

  setUp(() {
    inAppReview = _MockInAppReview();
    repository = RateAppRepository(_InMemoryPreferences());
    handler = RateAppSystemRatingHandler(
      inAppReview,
      repository,
      _MockAnalyticsService(),
      _MockLogger(),
    );
    when(() => inAppReview.isAvailable()).thenAnswer((_) async => true);
    when(() => inAppReview.requestReview()).thenAnswer((_) async {});
    when(() => inAppReview.openStoreListing()).thenAnswer((_) async {});
  });

  test('requests native review first time on store_rating', () async {
    final outcome = await handler.handle(_FakeScreen('store_rating'), null);

    expect(outcome, SurveyHandlerOutcome.finish);
    verify(() => inAppReview.requestReview()).called(1);
    verifyNever(() => inAppReview.openStoreListing());
    expect(await repository.isNativeRateOrStoreShown(), isTrue);
  });

  test('opens store listing when native was already shown', () async {
    await repository.setNativeRateOrStoreShown();

    final outcome = await handler.handle(_FakeScreen('store_rating'), null);

    expect(outcome, SurveyHandlerOutcome.finish);
    verify(() => inAppReview.openStoreListing()).called(1);
    verifyNever(() => inAppReview.requestReview());
  });

  test('proceeds without calls on other screen keys', () async {
    final outcome = await handler.handle(_FakeScreen('other'), null);

    expect(outcome, SurveyHandlerOutcome.proceed);
    verifyZeroInteractions(inAppReview);
  });
}
