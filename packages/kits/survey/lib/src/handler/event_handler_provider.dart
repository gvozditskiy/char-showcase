import 'package:core/core.dart';

import '../definition/survey_definition.dart';
import '../repository/survey_repository.dart';
import 'survey_event_handler.dart';
import 'survey_handler_registry.dart';

class EventHandlerProvider {
  EventHandlerProvider(this._registry, this._answers, this._logger);

  final SurveyHandlerRegistry _registry;
  final SurveyRepository _answers;
  final Logger _logger;

  SurveyEventHandler? getHandler(String type, {String? surveyId}) {
    try {
      final handler = _registry.create(
        type,
        SurveyHandlerContext(surveyId: surveyId ?? '', answers: _answers),
      );
      if (handler == null) {
        _logger.w('[EventHandlerProvider] Handler $type could not be resolved');
      }
      return handler;
    } catch (e, stackTrace) {
      _logger.w('[EventHandlerProvider] Handler $type could not be resolved', e, stackTrace);
      return null;
    }
  }
}
