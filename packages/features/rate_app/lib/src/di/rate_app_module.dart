import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:survey/survey.dart';

import '../rate_app_inputs.dart';
import '../rate_app_survey_definition.dart';
import '../repository/rate_app_repository.dart';
import '../usecase/open_email_composer_use_case.dart';
import '../usecase/rate_app_prompter.dart';

class RateAppModule {
  RateAppModule(this._r) {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r
      ..singleton<InAppReview>((_) => InAppReview.instance)
      ..singleton<RateAppRepository>((r) => RateAppRepository(r.get<SharedPreferencesProvider>()))
      ..factory<OpenEmailComposerUseCase>((_) => const OpenEmailComposerUseCase())
      ..singleton<RateAppSurveyDefinition>(
        (r) => RateAppSurveyDefinition(
          r.get<AssetBundle>(),
          r.get<LocalizedConfigSelector>(),
          r.get<InAppReview>(),
          r.get<RateAppRepository>(),
          r.get<OpenEmailComposerUseCase>(),
          r.get<AnalyticsService>(),
          r.get<Logger>(),
        ),
      )
      ..singleton<RateAppInputs>(
        (r) =>
            RateAppPrompter(r.get<RateAppRepository>(), r.get<SurveyLauncher>(), r.get<Logger>()),
      );
  }
}
