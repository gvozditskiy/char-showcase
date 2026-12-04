import '../definition/survey_definition.dart';
import 'survey_event_handler.dart';

class SurveyHandlerRegistry {
  SurveyHandlerRegistry(this._factories);

  final Map<String, SurveyEventHandler Function(SurveyHandlerContext context)> _factories;

  SurveyEventHandler? create(String type, SurveyHandlerContext context) {
    return _factories[type]?.call(context);
  }
}
