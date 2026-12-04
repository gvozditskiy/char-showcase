import '../handler/survey_event_handler.dart';
import '../repository/survey_repository.dart';

class SurveyHandlerContext {
  const SurveyHandlerContext({required this.surveyId, required this.answers});

  final String surveyId;
  final SurveyRepository answers;
}

abstract interface class SurveyDefinition {
  String get surveyId;

  Future<Map<String, dynamic>?> loadConfig();

  Map<String, SurveyEventHandler Function(SurveyHandlerContext context)> get eventHandlers;
}
