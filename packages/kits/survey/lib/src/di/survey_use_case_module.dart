import 'package:core/core.dart';

import '../handler/completion_handler_provider.dart';
import '../handler/completion_handler_type.dart';
import '../handler/event_handler_provider.dart';
import '../handler/generic_completion_handler.dart';
import '../handler/survey_handler_registry.dart';
import '../repository/survey_repository.dart';

class SurveyUseCaseModule {
  SurveyUseCaseModule(this._r) {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r
      ..singleton<SurveyRepository>((_) => SurveyRepository())
      ..singleton<EventHandlerProvider>(
        (r) => EventHandlerProvider(
          r.get<SurveyHandlerRegistry>(),
          r.get<SurveyRepository>(),
          r.get<Logger>(),
        ),
      )
      ..singleton<CompletionHandlerProvider>(
        (r) => CompletionHandlerProvider({
          CompletionHandlerType.generic: () =>
              GenericCompletionHandler(r.get<AnalyticsService>(), r.get<Logger>()),
        }, r.get<Logger>()),
      );
  }
}
