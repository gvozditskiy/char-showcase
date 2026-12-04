import '../model/survey_screen_model.dart';

abstract interface class SurveyNavigator {
  Future<void> goNext(SurveyScreenModel currentScreen, {Object? answer});
}
