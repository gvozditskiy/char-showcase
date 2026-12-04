import 'package:core/core.dart';
import 'package:rate_app/rate_app.dart';
import 'package:survey/survey.dart';

class SurveyCatalogModule {
  SurveyCatalogModule(Registrar r) : _r = r {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r.singleton<SurveyCatalog>((r) => SurveyCatalog([r.get<RateAppSurveyDefinition>()]));
  }
}
