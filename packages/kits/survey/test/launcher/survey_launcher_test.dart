import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:survey/src/launcher/survey_launcher.dart';
import 'package:survey/src/model/survey_flow_config.dart';
import 'package:survey/src/model/survey_screen_model.dart';
import 'package:survey/src/repository/survey_config_registry.dart';
import 'package:survey/src/route/survey_paths.dart';

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockLogger extends Mock implements Logger {}

class _MockSurveyConfigRegistry extends Mock implements SurveyConfigRegistry {}

class _MockSurveyFlowConfig extends Mock implements SurveyFlowConfig<SurveyScreenModel> {}

class _FakePathInfo extends Fake implements PathInfo {}

void main() {
  late _MockAppNavigator navigator;
  late _MockSurveyConfigRegistry registry;
  late SurveyLauncher launcher;

  setUpAll(() => registerFallbackValue(_FakePathInfo()));

  setUp(() {
    navigator = _MockAppNavigator();
    registry = _MockSurveyConfigRegistry();
    launcher = SurveyLauncher(navigator, registry, _MockLogger());
    when(() => navigator.contains(SurveyPath.screen)).thenReturn(false);
    when(() => registry.load('x')).thenAnswer((_) async => _MockSurveyFlowConfig());
  });

  test('does not open while another survey is open', () async {
    when(() => navigator.contains(SurveyPath.screen)).thenReturn(true);

    expect(await launcher.open('x'), isFalse);
    verifyNever(() => navigator.push(any(), params: any(named: 'params')));
  });

  test('does not open when the config is missing', () async {
    when(() => registry.load('x')).thenAnswer((_) async => null);

    expect(await launcher.open('x'), isFalse);
    verifyNever(() => navigator.push(any(), params: any(named: 'params')));
  });

  test('pushes the survey screen with its id', () async {
    expect(await launcher.open('x'), isTrue);
    verify(() => navigator.push(SurveyPath.screen, params: {'surveyId': 'x'})).called(1);
  });
}
