import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rate_app/src/repository/rate_app_repository.dart';
import 'package:rate_app/src/usecase/rate_app_prompter.dart';
import 'package:survey/survey.dart';

class _MockSurveyLauncher extends Mock implements SurveyLauncher {}

class _MockLogger extends Mock implements Logger {}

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

void main() {
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('RateAppPrompter', () {
    late RateAppRepository repository;
    late _MockSurveyLauncher launcher;
    late RateAppPrompter prompter;

    setUp(() {
      repository = RateAppRepository(_InMemoryPreferences());
      launcher = _MockSurveyLauncher();
      when(() => launcher.open('rate_app')).thenAnswer((_) async => true);
      prompter = RateAppPrompter(repository, launcher, _MockLogger());
    });

    test('first like opens the survey', () async {
      prompter.offerAfterFirstLike();
      await settle();

      verify(() => launcher.open('rate_app')).called(1);
    });

    test('second like does not open the survey again', () async {
      prompter.offerAfterFirstLike();
      await settle();
      prompter.offerAfterFirstLike();
      await settle();

      verify(() => launcher.open('rate_app')).called(1);
    });

    test('two quick likes open the survey once', () async {
      prompter
        ..offerAfterFirstLike()
        ..offerAfterFirstLike();
      await settle();

      verify(() => launcher.open('rate_app')).called(1);
    });

    test('like opens the survey again if it did not open', () async {
      when(() => launcher.open('rate_app')).thenAnswer((_) async => false);
      prompter.offerAfterFirstLike();
      await settle();
      prompter.offerAfterFirstLike();
      await settle();

      verify(() => launcher.open('rate_app')).called(2);
    });

    test('like after rating was set does not open the survey', () async {
      await repository.setRatingWasSet();

      prompter.offerAfterFirstLike();
      await settle();

      verifyNever(() => launcher.open('rate_app'));
    });

    test('rate request always opens the survey', () async {
      prompter
        ..showRatePrompt()
        ..showRatePrompt();
      await settle();

      verify(() => launcher.open('rate_app')).called(2);
    });
  });
}
