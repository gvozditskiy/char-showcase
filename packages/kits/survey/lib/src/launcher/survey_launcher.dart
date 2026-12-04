import 'package:core/core.dart';
import 'package:navigation/navigation.dart';

import '../repository/survey_config_registry.dart';
import '../route/survey_paths.dart';

class SurveyLauncher {
  SurveyLauncher(this._navigator, this._registry, this._logger);

  final AppNavigator _navigator;
  final SurveyConfigRegistry _registry;
  final Logger _logger;

  Future<bool> open(String surveyId) async {
    if (_isSurveyOpen(surveyId)) {
      return false;
    }
    if (await _registry.load(surveyId) == null) {
      return false;
    }
    if (_isSurveyOpen(surveyId)) {
      return false;
    }
    _navigator.push(SurveyPath.screen, params: {SurveyPath.surveyIdParam: surveyId});
    return true;
  }

  bool _isSurveyOpen(String surveyId) {
    final isOpen = _navigator.contains(SurveyPath.screen);
    if (isOpen) {
      _logger.w('[SurveyLauncher] Survey $surveyId skipped, another survey is already open');
    }
    return isOpen;
  }
}
