import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../bloc/rating_survey_cubit.dart';
import '../constants/survey_dimens.dart';
import '../helper/survey_text_template.dart';
import '../model/survey_base_screen_models.dart';

class RatingSurveyPage extends StatelessWidget {
  const RatingSurveyPage({required this.screenModel, required this.cubit, super.key});

  final RatingSurveyScreenModel screenModel;
  final RatingSurveyCubit cubit;

  @override
  Widget build(BuildContext context) {
    final title = screenModel.title;
    final subtitle = screenModel.subtitle;
    final spacing = context.appStyle.spacing;
    return AutomationSemantics(
      identifier: AutomationId.join(['survey', screenModel.key, 'screen']),
      child: SizedBox.expand(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.space6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              if (title != null && title.isNotEmpty)
                Text(
                  SurveyTextTemplate.processStoreName(title),
                  style: context.appStyle.text.h4.copyWith(
                    color: context.palette.textOnSurfacePrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              if (subtitle != null && subtitle.isNotEmpty) ...[
                SizedBox(height: spacing.space3),
                Text(
                  SurveyTextTemplate.processStoreName(subtitle),
                  style: context.appStyle.text.p1.copyWith(
                    color: context.palette.textOnSurfaceSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              SizedBox(height: spacing.space12),
              _EmojisRow(screenModel: screenModel, onRatingSelected: cubit.onRatingSelected),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmojisRow extends StatelessWidget {
  const _EmojisRow({required this.screenModel, required this.onRatingSelected});

  final RatingSurveyScreenModel screenModel;
  final ValueChanged<int> onRatingSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final option in screenModel.options)
          ClickDetector(
            semanticsIdentifier: AutomationId.join([
              'survey',
              screenModel.key,
              'rating',
              option.value.toString(),
              'button',
            ]),
            onClick: () => onRatingSelected(option.value),
            child: Text(option.emoji, style: const TextStyle(fontSize: SurveyDimens.emojiFontSize)),
          ),
      ],
    );
  }
}
