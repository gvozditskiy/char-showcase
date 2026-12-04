import 'dart:async';

import 'package:core/core.dart';
import 'package:navigation/navigation.dart';

import '../bloc/root_bloc.dart';
import '../flow/flow_host.dart';
import '../handler/completion_handler_provider.dart';
import '../handler/event_handler_provider.dart';
import '../model/survey_screen_model.dart';
import '../repository/survey_config_registry.dart';
import '../repository/survey_repository.dart';

class SurveyBlocModule {
  SurveyBlocModule(this._r, {required String surveyId}) : _surveyId = surveyId {
    _setup();
  }

  final Registrar _r;
  final String _surveyId;

  void _setup() {
    _r
      ..singleton<FlowHostController<SurveyScreenModel>>(
        (_) => FlowHostController<SurveyScreenModel>(),
        dispose: (controller) => controller.dispose(),
      )
      ..singleton<BaseSurveyRootBloc<SurveyScreenModel>>(
        (r) => BaseSurveyRootBloc<SurveyScreenModel>(
          r.get<AppNavigator>(),
          r.get<Logger>(),
          _surveyId,
          r.get<SurveyConfigRegistry>(),
          r.get<FlowHostController<SurveyScreenModel>>(),
          r.get<SurveyRepository>(),
          r.get<CompletionHandlerProvider>(),
          r.get<EventHandlerProvider>(),
        ),
        dispose: (bloc) => unawaited(bloc.close()),
      );
  }
}
