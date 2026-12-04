import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../bloc/survey_cover_cubit.dart';
import '../constants/survey_dimens.dart';
import '../helper/survey_text_template.dart';
import '../model/survey_screen_models.dart';

class SurveyIntroPage extends StatelessWidget {
  const SurveyIntroPage({
    required this.screenModel,
    required this.cubit,
    this.buttonText,
    super.key,
  });

  final SurveyCoverScreenModel screenModel;
  final SurveyCoverCubit cubit;
  final String? buttonText;

  @override
  Widget build(BuildContext context) {
    final styles = context.appStyle.text;
    final spacing = context.appStyle.spacing;
    final palette = context.palette;
    final title = SurveyTextTemplate.processStoreName(screenModel.title ?? '');
    final subtitle = screenModel.subtitle;
    return AutomationSemantics(
      identifier: _automationId('screen'),
      child: PageScaffold(
        floatingFooter: ThemedButton(
          size: ThemedButtonSize.m,
          theme: ThemedButtonTheme.primary(context),
          text: buttonText ?? context.l10n.surveyStartNow,
          semanticsIdentifier: _automationId('continue_button'),
          onPressed: cubit.onContinueTap,
        ),
        builder: (context, {required keyboardOpened}) => SizedBox.expand(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.space10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Icon(
                  Icons.favorite_rounded,
                  size: SurveyDimens.introIconSize,
                  color: palette.iconOnSurfaceAccent,
                ),
                SizedBox(height: spacing.space10),
                Text(
                  title,
                  style: styles.h5.copyWith(color: palette.textOnSurfacePrimary),
                  textAlign: TextAlign.center,
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: SurveyDimens.introSubtitleTopGap),
                    child: Text(
                      SurveyTextTemplate.processStoreName(subtitle),
                      style: styles.subtitle2.copyWith(color: palette.textOnSurfacePrimary),
                      textAlign: TextAlign.center,
                    ),
                  ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _automationId(String suffix) => AutomationId.join(['survey', screenModel.key, suffix]);
}
