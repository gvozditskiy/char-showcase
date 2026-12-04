import 'package:core/core.dart';
import 'package:navigation/navigation.dart';

import '../definition/survey_catalog.dart';
import '../definition/survey_definition.dart';
import '../handler/survey_analytics_event_handler.dart';
import '../handler/survey_event_handler.dart';
import '../handler/survey_handler_registry.dart';
import '../launcher/survey_launcher.dart';
import '../model/survey_screen_model.dart';
import '../parser/base_survey_config_parser_impl.dart';
import '../parser/survey_config_parser.dart';
import '../repository/survey_config_registry.dart';

class SurveyKitModule {
  SurveyKitModule(this._r) {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r
      ..singleton<SurveyConfigParser<SurveyScreenModel>>(
        (r) => BaseSurveyConfigParserImpl(r.get<Logger>()),
      )
      ..singleton<SurveyConfigRegistry>(
        (r) => SurveyConfigRegistry(
          r.get<SurveyConfigParser<SurveyScreenModel>>(),
          r.get<Logger>(),
          {for (final def in r.get<SurveyCatalog>().surveys) def.surveyId: def.loadConfig},
        ),
      )
      ..singleton<SurveyHandlerRegistry>((r) {
        final factories = <String, SurveyEventHandler Function(SurveyHandlerContext context)>{
          SurveyAnalyticsEventHandler.type: (ctx) =>
              SurveyAnalyticsEventHandler(r.get<AnalyticsService>(), surveyId: ctx.surveyId),
        };
        for (final def in r.get<SurveyCatalog>().surveys) {
          for (final entry in def.eventHandlers.entries) {
            assert(!factories.containsKey(entry.key), 'Handler ${entry.key} is already registered');
            factories[entry.key] = entry.value;
          }
        }
        return SurveyHandlerRegistry(factories);
      })
      ..singleton<SurveyLauncher>(
        (r) =>
            SurveyLauncher(r.get<AppNavigator>(), r.get<SurveyConfigRegistry>(), r.get<Logger>()),
      );
  }
}
