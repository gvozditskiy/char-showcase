import 'package:core/core.dart';

import '../model/survey_base_screen_models.dart';
import '../route/survey_navigator.dart';
import 'rating_survey_module.dart';

abstract final class RatingSurveyComponent {
  static String scope(String screenKey) => 'survey.screen:$screenKey';

  static void register(
    Registrar r, {
    required SurveyNavigator navigator,
    required RatingSurveyScreenModel screenModel,
  }) {
    RatingSurveyModule(r, navigator: navigator, screenModel: screenModel);
  }
}
