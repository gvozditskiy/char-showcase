import 'package:core/core.dart';

import '../model/survey_screen_model.dart';
import '../route/survey_navigator.dart';
import 'survey_cover_module.dart';

abstract final class SurveyCoverComponent {
  static String scope(String screenKey) => 'survey.screen:$screenKey';

  static void register(
    Registrar r, {
    required SurveyNavigator navigator,
    required BaseSurveyScreenModel screenModel,
  }) {
    SurveyCoverModule(r, navigator: navigator, screenModel: screenModel);
  }
}
