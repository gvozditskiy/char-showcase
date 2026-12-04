import 'dart:async';

import 'package:core/core.dart';

import '../bloc/rating_survey_cubit.dart';
import '../model/survey_base_screen_models.dart';
import '../route/survey_navigator.dart';

class RatingSurveyModule {
  RatingSurveyModule(
    this._r, {
    required SurveyNavigator navigator,
    required RatingSurveyScreenModel screenModel,
  }) : _navigator = navigator,
       _screenModel = screenModel {
    _setup();
  }

  final Registrar _r;
  final SurveyNavigator _navigator;
  final RatingSurveyScreenModel _screenModel;

  void _setup() {
    _r.singleton<RatingSurveyCubit>(
      (_) => RatingSurveyCubit(_navigator, _screenModel),
      dispose: (c) => unawaited(c.close()),
    );
  }
}
