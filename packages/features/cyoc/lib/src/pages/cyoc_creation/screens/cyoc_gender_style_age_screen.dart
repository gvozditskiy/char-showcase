import 'package:characters_api/characters_api.dart';
import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../model/cyoc_character_choice.dart';
import '../../../model/cyoc_photo_style.dart';
import '../widgets/cyoc_attribute_selectors.dart';
import '../widgets/cyoc_creation_step_layout.dart';
import '../widgets/cyoc_section_header.dart';
import '../widgets/cyoc_selector_card.dart';

class CyocGenderStyleAgeScreen extends StatelessWidget {
  const CyocGenderStyleAgeScreen({
    required this.choice,
    required this.assetUrl,
    required this.onGenderChanged,
    required this.onStyleChanged,
    required this.onAgeChanged,
    super.key,
  });

  final CyocCharacterChoice choice;
  final String Function(String key) assetUrl;
  final ValueChanged<CharacterGender> onGenderChanged;
  final ValueChanged<CyocPhotoStyle> onStyleChanged;
  final ValueChanged<int> onAgeChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final style = context.appStyle;
    return AutomationSemantics(
      identifier: 'cyoc_creation_gender_style_age_screen',
      child: CyocCreationStepLayout(
        contentPadding: EdgeInsets.only(top: context.appStyle.spacing.space5),
        children: [
          CyocSectionHeader(title: strings.genderTitle),
          SizedBox(height: style.spacing.space1),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: style.spacing.space5),
            child: CyocGenderSelector(selected: choice.gender, onSelected: onGenderChanged),
          ),
          SizedBox(height: style.spacing.space4),
          CyocSectionHeader(title: strings.cyocCreationStyleTitle),
          SizedBox(height: style.spacing.space1),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: style.spacing.space5),
            child: Row(
              children: [
                for (final photoStyle in CyocPhotoStyle.values) ...[
                  if (photoStyle != CyocPhotoStyle.values.first)
                    SizedBox(width: style.spacing.space3),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: CyocSelectorCard.aspectRatio,
                      child: CyocSelectorCard<CyocPhotoStyle>(
                        width: null,
                        height: null,
                        value: photoStyle,
                        selected: photoStyle == choice.style,
                        onChanged: onStyleChanged,
                        title: switch (photoStyle) {
                          CyocPhotoStyle.realistic => strings.cyocCreationStyleRealistic,
                          CyocPhotoStyle.anime => strings.cyocCreationStyleAnime,
                        },
                        imageUrl: assetUrl(photoStyle.assetKey(gender: choice.gender)),
                        semanticsIdentifier: 'cyoc_creation_style_${photoStyle.assetSlug}',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: style.spacing.space4),
          CyocSectionHeader(title: strings.ageTitle),
          SizedBox(height: style.spacing.space1),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: style.spacing.space5),
            child: CyocAgeSlider(age: choice.age, onChanged: onAgeChanged),
          ),
        ],
      ),
    );
  }
}
