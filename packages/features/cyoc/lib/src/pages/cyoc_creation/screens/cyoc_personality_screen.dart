import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../model/builder_attributes.dart';
import '../../../model/cyoc_character_choice.dart';
import '../widgets/cyoc_attribute_labels.dart';
import '../widgets/cyoc_creation_step_layout.dart';
import '../widgets/cyoc_selector_carousel.dart';

class CyocPersonalityScreen extends StatelessWidget {
  const CyocPersonalityScreen({
    required this.choice,
    required this.assetUrl,
    required this.onChanged,
    super.key,
  });

  final CyocCharacterChoice choice;
  final String Function(String key) assetUrl;
  final ValueChanged<CyocPersonality> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final style = context.appStyle;
    final selected = choice.personality;
    final activeIndex = selected == null ? 0 : CyocPersonality.values.indexOf(selected);
    return AutomationSemantics(
      identifier: 'cyoc_creation_personality_screen',
      child: CyocCreationStepLayout(
        contentPadding: EdgeInsets.only(top: context.appStyle.spacing.space5),
        children: [
          CyocSelectorCarousel<CyocPersonality>(
            title: strings.cyocCreationPersonalityTitle,
            options: CyocPersonality.values,
            selected: choice.personality,
            onChanged: onChanged,
            titleOf: (value) => value.label(strings),
            imageUrlOf: (value) =>
                assetUrl(value.assetKey(gender: choice.gender, style: choice.style)),
            semanticsPrefix: 'cyoc_creation_personality',
            idOf: (value) => value.assetSlug,
            titleGap: style.spacing.space5,
            isCompact: true,
          ),
          SizedBox(height: style.spacing.space5),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: style.spacing.space5),
            child: Center(
              child: CharDotsIndicator(
                total: CyocPersonality.values.length,
                activeIndex: activeIndex,
                activeColor: context.palette.iconOnSurfacePrimary,
                inactiveColor: context.palette.surfaceLight,
              ),
            ),
          ),
          SizedBox(height: style.spacing.space5),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: style.spacing.space5),
            child: IndexedStack(
              index: activeIndex,
              alignment: Alignment.topCenter,
              children: [
                for (final personality in CyocPersonality.values)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        personality.label(strings),
                        textAlign: TextAlign.center,
                        style: style.text.subtitle2.copyWith(
                          color: context.palette.textOnSurfacePrimary,
                        ),
                      ),
                      Text(
                        personality.description(strings),
                        textAlign: TextAlign.center,
                        style: style.text.p2.copyWith(
                          color: context.palette.textOnSurfaceSecondary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
