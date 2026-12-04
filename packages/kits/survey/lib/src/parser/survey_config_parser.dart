import '../model/survey_flow_config.dart';
import '../model/survey_screen_model.dart';

abstract interface class SurveyConfigParser<T extends SurveyScreenModel> {
  Future<SurveyFlowConfig<T>?> parse(Map<String, dynamic> json);
}
