import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

import '../bloc/rating_survey_cubit.dart';
import '../bloc/survey_cover_cubit.dart';
import '../di/rating_survey_component.dart';
import '../di/survey_cover_component.dart';
import '../model/survey_base_screen_models.dart';
import '../model/survey_flow_config.dart';
import '../model/survey_screen_model.dart';
import '../model/survey_screen_models.dart';
import '../pages/rating_survey_page.dart';
import '../pages/survey_intro_page.dart';
import '../route/survey_navigator.dart';

class BaseSurveyScreenFactory {
  const BaseSurveyScreenFactory();

  Widget build(
    BuildContext context,
    SurveyScreenModel screenModel,
    SurveyFlowConfig<SurveyScreenModel> config,
    SurveyNavigator navigator,
  ) {
    return switch (screenModel) {
      RatingSurveyScreenModel() => RouteScope<RatingSurveyCubit>(
        key: ValueKey('survey.screen:${screenModel.key}'),
        name: RatingSurveyComponent.scope(screenModel.key),
        register: (r) =>
            RatingSurveyComponent.register(r, navigator: navigator, screenModel: screenModel),
        builder: (context, cubit) => RatingSurveyPage(screenModel: screenModel, cubit: cubit),
      ),
      SurveyCoverScreenModel() => RouteScope<SurveyCoverCubit>(
        key: ValueKey('survey.screen:${screenModel.key}'),
        name: SurveyCoverComponent.scope(screenModel.key),
        register: (r) =>
            SurveyCoverComponent.register(r, navigator: navigator, screenModel: screenModel),
        builder: (context, cubit) => SurveyIntroPage(
          screenModel: screenModel,
          cubit: cubit,
          buttonText: screenModel.continueButtonText ?? config.introButtonText,
        ),
      ),
      _ => throw UnimplementedError('Screen type ${screenModel.runtimeType} not supported'),
    };
  }
}
