import 'package:common_ui/common_ui.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:survey/l10n/l10n.dart';
import 'package:survey/src/bloc/rating_survey_cubit.dart';
import 'package:survey/src/bloc/survey_cover_cubit.dart';
import 'package:survey/src/di/rating_survey_component.dart';
import 'package:survey/src/di/survey_cover_component.dart';
import 'package:survey/src/factory/base_survey_screen_factory.dart';
import 'package:survey/src/model/survey_base_screen_models.dart';
import 'package:survey/src/model/survey_flow_config.dart';
import 'package:survey/src/model/survey_screen_model.dart';
import 'package:survey/src/model/survey_screen_models.dart';
import 'package:survey/src/pages/survey_intro_page.dart';
import 'package:survey/src/route/survey_navigator.dart';

class _MockSurveyNavigator extends Mock implements SurveyNavigator {}

void main() {
  final navigator = _MockSurveyNavigator();
  final cover = SurveyCoverScreenModel(key: 'cover', title: 'T', subtitle: 'S');
  final rating = RatingSurveyScreenModel(key: 'rating', title: 'T', subtitle: 'S', options: []);

  test('cover cubit is cached and closed on dispose', () async {
    final scope = DependencyScope.root(
      (r) => SurveyCoverComponent.register(r, navigator: navigator, screenModel: cover),
    );
    final cubit = scope.get<SurveyCoverCubit>();
    expect(scope.get<SurveyCoverCubit>(), same(cubit));
    scope.dispose();
    await pumpEventQueue();
    expect(cubit.isClosed, isTrue);
  });

  test('rating cubit is cached and closed on dispose', () async {
    final scope = DependencyScope.root(
      (r) => RatingSurveyComponent.register(r, navigator: navigator, screenModel: rating),
    );
    final cubit = scope.get<RatingSurveyCubit>();
    expect(scope.get<RatingSurveyCubit>(), same(cubit));
    scope.dispose();
    await pumpEventQueue();
    expect(cubit.isClosed, isTrue);
  });

  testWidgets('factory builds the intro page under a route scope', (tester) async {
    final root = DependencyScope.root((_) {});
    addTearDown(root.dispose);
    final SurveyScreenModel model = cover;
    await tester.pumpWidget(
      AppScope(
        scope: root,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AppStyle(child: CharPadding(EdgeInsets.zero, child: child!)),
          home: Builder(
            builder: (context) => const BaseSurveyScreenFactory().build(
              context,
              model,
              SurveyFlowConfig<SurveyScreenModel>([model]),
              navigator,
            ),
          ),
        ),
      ),
    );
    expect(find.byType(SurveyIntroPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
