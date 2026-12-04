import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:survey/src/bloc/root_bloc.dart';
import 'package:survey/src/definition/survey_catalog.dart';
import 'package:survey/src/definition/survey_definition.dart';
import 'package:survey/src/di/survey_component.dart';
import 'package:survey/src/di/survey_kit_component.dart';
import 'package:survey/src/handler/survey_event_handler.dart';
import 'package:survey/src/handler/survey_handler_registry.dart';
import 'package:survey/src/launcher/survey_launcher.dart';
import 'package:survey/src/model/survey_screen_model.dart';
import 'package:survey/src/repository/survey_repository.dart';

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockLogger extends Mock implements Logger {}

class _MockSurveyEventHandler extends Mock implements SurveyEventHandler {}

class _TestDefinition implements SurveyDefinition {
  _TestDefinition(this.handler);

  final SurveyEventHandler handler;

  @override
  String get surveyId => 'x';

  @override
  Future<Map<String, dynamic>?> loadConfig() async => null;

  @override
  Map<String, SurveyEventHandler Function(SurveyHandlerContext context)> get eventHandlers => {
    'custom': (_) => handler,
  };
}

void main() {
  late DependencyScope root;
  late SurveyEventHandler handler;

  setUp(() {
    handler = _MockSurveyEventHandler();
    root = DependencyScope.root((r) {
      r
        ..singleton<AppNavigator>((_) => _MockAppNavigator())
        ..singleton<AnalyticsService>((_) => _MockAnalyticsService())
        ..singleton<Logger>((_) => _MockLogger())
        ..singleton<SurveyCatalog>((_) => SurveyCatalog([_TestDefinition(handler)]));
      SurveyKitComponent.register(r);
    });
  });

  tearDown(() => root.dispose());

  test('resolves the launcher', () {
    expect(root.get<SurveyLauncher>(), isA<SurveyLauncher>());
  });

  test('creates definition and analytics handlers by type', () {
    final registry = root.get<SurveyHandlerRegistry>();
    final context = SurveyHandlerContext(surveyId: 'x', answers: SurveyRepository());

    expect(registry.create('custom', context), same(handler));
    expect(registry.create('analytics', context), isNotNull);
    expect(registry.create('unknown', context), isNull);
  });

  test('page container resolves the bloc and closes it on dispose', () async {
    final page = root.child('survey', (r) => SurveyComponent.register(r, surveyId: 'x'));
    final bloc = page.get<BaseSurveyRootBloc<SurveyScreenModel>>();

    page.dispose();
    await Future<void>.delayed(Duration.zero);

    expect(bloc.isClosed, isTrue);
  });
}
