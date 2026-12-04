import 'package:core/core.dart';

import 'survey_bloc_module.dart';
import 'survey_use_case_module.dart';

abstract final class SurveyComponent {
  static String scope(String surveyId) => 'survey:$surveyId';

  static void register(Registrar r, {required String surveyId}) {
    SurveyUseCaseModule(r);
    SurveyBlocModule(r, surveyId: surveyId);
  }
}
