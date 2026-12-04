import 'package:core/core.dart';

import '../model/survey_flow_config.dart';
import '../model/survey_screen_model.dart';
import '../parser/survey_config_parser.dart';

typedef SurveyConfigJsonLoader = Future<Map<String, dynamic>?> Function();

class SurveyConfigRegistry {
  SurveyConfigRegistry(this._parser, this._logger, this._loaders);

  final SurveyConfigParser<SurveyScreenModel> _parser;
  final Logger _logger;
  final Map<String, SurveyConfigJsonLoader> _loaders;

  Future<SurveyFlowConfig<SurveyScreenModel>?> load(String surveyId) async {
    final loader = _loaders[surveyId];
    if (loader == null) {
      _logger.w('[SurveyConfigRegistry] no config registered for $surveyId');
      return null;
    }
    try {
      final json = await loader();
      if (json == null) {
        _logger.w('[SurveyConfigRegistry] config json for $surveyId is empty');
        return null;
      }
      final config = await _parser.parse(json);
      if (config == null) {
        _logger.w('[SurveyConfigRegistry] config for $surveyId failed to parse');
      }
      return config;
    } catch (e, stackTrace) {
      _logger.e(
        '[SurveyConfigRegistry] failed to load config for $surveyId',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}
