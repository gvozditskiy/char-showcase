import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:navigation/navigation.dart';

import 'bloc/root_bloc.dart';
import 'di/survey_component.dart';
import 'factory/base_survey_screen_factory.dart';
import 'model/survey_screen_model.dart';
import 'pages/survey_root_page.dart';
import 'route/survey_paths.dart';

abstract final class SurveyFeature {
  static CharRoute getSurveyRoute({required GlobalKey<NavigatorState> parentNavigatorKey}) {
    return CharRoute(
      pathInfo: SurveyPath.screen,
      parentNavigatorKey: parentNavigatorKey,
      pageKeyBuilder: (state) => ValueKey('survey:${_surveyId(state)}'),
      screenBuilder: (context, state) {
        final id = _surveyId(state);
        return RouteScope<BaseSurveyRootBloc<SurveyScreenModel>>(
          name: SurveyComponent.scope(id),
          register: (r) => SurveyComponent.register(r, surveyId: id),
          builder: (context, bloc) => SurveyRootPage(
            bloc: bloc,
            flowController: bloc.flowController,
            screenFactory: const BaseSurveyScreenFactory().build,
          ),
        );
      },
    );
  }

  static String _surveyId(GoRouterState state) =>
      state.pathParameters[SurveyPath.surveyIdParam] ?? '';
}
