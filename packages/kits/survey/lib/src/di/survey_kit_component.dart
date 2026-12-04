import 'package:core/core.dart';

import 'survey_kit_module.dart';

abstract final class SurveyKitComponent {
  static const scope = 'survey_kit';

  static void register(Registrar r) {
    SurveyKitModule(r);
  }
}
