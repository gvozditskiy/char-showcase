import 'package:navigation/navigation.dart';

class SurveyPath extends PathInfo {
  const SurveyPath(super.path, super.name);

  static const surveyIdParam = 'surveyId';
  static const screen = SurveyPath('/survey/:surveyId', 'survey_screen');
}
