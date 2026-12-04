import 'dart:async';

import 'package:core/core.dart';
import 'package:survey/survey.dart';

import '../model/rate_app_source.dart';
import '../rate_app_inputs.dart';
import '../rate_app_survey_definition.dart';
import '../repository/rate_app_repository.dart';

class RateAppPrompter implements RateAppInputs {
  RateAppPrompter(this._repository, this._launcher, this._logger);

  final RateAppRepository _repository;
  final SurveyLauncher _launcher;
  final Logger _logger;

  @override
  void offerAfterFirstLike() => unawaited(_offerAfterFirstLike());

  @override
  void showRatePrompt() => unawaited(_launcher.open(RateAppSurveyDefinition.id));

  Future<void> _offerAfterFirstLike() async {
    const source = RateAppPopUpSource.firstCharacterLike;
    if (!_repository.tryStartShow(source)) {
      return;
    }
    var shown = false;
    try {
      shown = await _launcher.open(RateAppSurveyDefinition.id);
    } finally {
      try {
        await _repository.finishShow(source, shown: shown);
      } on Object catch (e, stackTrace) {
        _logger.e(
          '[RateAppPrompter] Failed to save rate app state',
          error: e,
          stackTrace: stackTrace,
        );
      }
    }
  }
}
