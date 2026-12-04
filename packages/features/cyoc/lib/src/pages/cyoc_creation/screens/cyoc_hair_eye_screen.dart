import 'package:characters_api/characters_api.dart';
import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../model/builder_attributes.dart';
import '../../../model/cyoc_character_choice.dart';
import '../widgets/cyoc_attribute_labels.dart';
import '../widgets/cyoc_color_swatch_selector.dart';
import '../widgets/cyoc_creation_step_layout.dart';
import '../widgets/cyoc_selector_carousel.dart';

class CyocHairEyeScreen extends StatelessWidget {
  const CyocHairEyeScreen({
    required this.choice,
    required this.assetUrl,
    required this.onHairStyleChanged,
    required this.onFacialHairChanged,
    required this.onHairColorChanged,
    required this.onEyeColorChanged,
    super.key,
  });

  final CyocCharacterChoice choice;
  final String Function(String key) assetUrl;
  final ValueChanged<CyocHairStyle> onHairStyleChanged;
  final ValueChanged<CyocFacialHair> onFacialHairChanged;
  final ValueChanged<CyocHairColor> onHairColorChanged;
  final ValueChanged<CyocEyeColor> onEyeColorChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final style = context.appStyle;
    return AutomationSemantics(
      identifier: 'cyoc_creation_hair_eye_screen',
      child: CyocCreationStepLayout(
        contentPadding: EdgeInsets.only(top: context.appStyle.spacing.space5),
        children: [
          CyocSelectorCarousel<CyocHairStyle>(
            title: strings.cyocCreationHairStyleTitle,
            options: CyocHairStyle.valuesFor(choice.gender),
            selected: choice.hairStyle,
            onChanged: onHairStyleChanged,
            titleOf: (value) => value.label(strings),
            imageUrlOf: (value) =>
                assetUrl(value.assetKey(gender: choice.gender, style: choice.style)),
            semanticsPrefix: 'cyoc_creation_hair_style',
            idOf: (value) => value.assetSlug,
            titleGap: style.spacing.space3,
            isCompact: true,
          ),
          if (choice.gender == CharacterGender.male) ...[
            SizedBox(height: style.spacing.space3),
            CyocSelectorCarousel<CyocFacialHair>(
              title: strings.cyocCreationFacialHairTitle,
              options: CyocFacialHair.values,
              selected: choice.facialHair,
              onChanged: onFacialHairChanged,
              titleOf: (value) => value.label(strings),
              imageUrlOf: (value) => assetUrl(value.assetKey(style: choice.style)),
              semanticsPrefix: 'cyoc_creation_facial_hair',
              idOf: (value) => value.assetSlug,
              titleGap: style.spacing.space3,
              isCompact: true,
            ),
          ],
          SizedBox(height: style.spacing.space3),
          CyocColorSwatchSelector<CyocHairColor>(
            title: strings.cyocCreationHairColorTitle,
            options: CyocHairColor.values,
            selected: choice.hairColor,
            onChanged: onHairColorChanged,
            titleOf: (value) => value.label(strings),
            imageUrlOf: (value) => assetUrl(value.assetKey(style: choice.style)),
            semanticsPrefix: 'cyoc_creation_hair_color',
            idOf: (value) => value.assetSlug,
            titleGap: style.spacing.space3,
          ),
          SizedBox(height: style.spacing.space3),
          CyocColorSwatchSelector<CyocEyeColor>(
            title: strings.cyocCreationEyeColorTitle,
            options: CyocEyeColor.values,
            selected: choice.eyeColor,
            onChanged: onEyeColorChanged,
            titleOf: (value) => value.label(strings),
            imageUrlOf: (value) => assetUrl(value.assetKey(style: choice.style)),
            semanticsPrefix: 'cyoc_creation_eye_color',
            idOf: (value) => value.assetSlug,
            titleGap: style.spacing.space3,
          ),
        ],
      ),
    );
  }
}
