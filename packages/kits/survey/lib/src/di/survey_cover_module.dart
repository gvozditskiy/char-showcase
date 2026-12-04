import 'dart:async';

import 'package:core/core.dart';

import '../bloc/survey_cover_cubit.dart';
import '../model/survey_screen_model.dart';
import '../route/survey_navigator.dart';

class SurveyCoverModule {
  SurveyCoverModule(
    this._r, {
    required SurveyNavigator navigator,
    required BaseSurveyScreenModel screenModel,
  }) : _navigator = navigator,
       _screenModel = screenModel {
    _setup();
  }

  final Registrar _r;
  final SurveyNavigator _navigator;
  final BaseSurveyScreenModel _screenModel;

  void _setup() {
    _r.singleton<SurveyCoverCubit>(
      (_) => SurveyCoverCubit(_navigator, _screenModel),
      dispose: (c) => unawaited(c.close()),
    );
  }
}
