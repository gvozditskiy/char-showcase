import 'package:characters_impl/characters_impl.dart';
import 'package:core/core.dart';
import 'package:rate_app/rate_app.dart';
import 'package:settings_impl/settings_impl.dart';
import 'package:survey/survey.dart';

import 'app_module.dart';
import 'exits_module.dart';
import 'survey_catalog_module.dart';

abstract final class MainComponent {
  static void register(Registrar r) {
    AppModule(r);
    CharactersComponent.register(r);
    SettingsComponent.register(r);
    RateAppComponent.register(r);
    SurveyCatalogModule(r);
    SurveyKitComponent.register(r);
    ExitsModule(r);
  }
}
