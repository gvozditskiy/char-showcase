import 'package:characters_api/characters_api.dart';
import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../constants/cyoc_dimens.dart';
import '../../../model/cyoc_character_choice.dart';
import '../../../model/cyoc_relationship_type.dart';

class CyocGenderSelector extends StatelessWidget {
  const CyocGenderSelector({required this.selected, required this.onSelected, super.key});

  static const creationGenders = [
    CharacterGender.female,
    CharacterGender.male,
    CharacterGender.nonBinary,
  ];

  final CharacterGender selected;
  final ValueChanged<CharacterGender> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final style = context.appStyle;
    return Wrap(
      spacing: style.spacing.space1,
      runSpacing: style.spacing.space1,
      children: [
        for (final gender in creationGenders)
          CyocPillSelector(
            icon: switch (gender) {
              CharacterGender.female => Icons.female_rounded,
              CharacterGender.male => Icons.male_rounded,
              _ => Icons.transgender_rounded,
            },
            label: switch (gender) {
              CharacterGender.female => strings.genderFemale,
              CharacterGender.male => strings.genderMale,
              CharacterGender.nonBinary => strings.genderNonBinary,
              _ => strings.genderUnspecified,
            },
            selected: gender == selected,
            onTap: () => onSelected(gender),
            semanticsIdentifier: 'cyoc_creation_gender_${gender.name}',
          ),
      ],
    );
  }
}

class CyocPillSelector extends StatelessWidget {
  const CyocPillSelector({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.semanticsIdentifier,
    this.icon,
    super.key,
  });

  final IconData? icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String semanticsIdentifier;

  @override
  Widget build(BuildContext context) {
    final style = context.appStyle;
    final palette = context.palette;
    final iconData = icon;
    return AutomationSemantics(
      identifier: semanticsIdentifier,
      button: true,
      selected: selected,
      enabled: true,
      child: ClickDetector(
        onClick: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.surfaceWhite,
                borderRadius: style.radii.pillAll,
                border: Border.all(
                  color: selected ? palette.outlineFixedAccent : palette.surfaceExtraLight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CyocDimens.pillHorizontalPadding,
                  vertical: CyocDimens.pillVerticalPadding,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (iconData != null) ...[
                      Icon(
                        iconData,
                        size: CyocDimens.pillIconSize,
                        color: palette.iconOnSurfacePrimary,
                      ),
                      const SizedBox(width: CyocDimens.pillLabelGap),
                    ],
                    Text(
                      label,
                      style: style.text.subtitle3.copyWith(color: palette.textOnSurfacePrimary),
                    ),
                  ],
                ),
              ),
            ),
            if (selected)
              const Positioned(
                right: 0,
                top: 0,
                child: CheckMark(
                  selected: true,
                  size: CyocDimens.pillCheckSize,
                  tickSize: CyocDimens.pillCheckTickSize,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CyocRelationshipSelector extends StatelessWidget {
  const CyocRelationshipSelector({required this.selected, required this.onSelected, super.key});

  final CyocRelationshipType? selected;
  final ValueChanged<CyocRelationshipType> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final relationship in CyocRelationshipType.values) ...[
          if (relationship != CyocRelationshipType.values.first)
            const SizedBox(height: CyocDimens.relationshipItemSpacing),
          CyocListSelector(
            emoji: relationship.emoji,
            label: switch (relationship) {
              CyocRelationshipType.strangers => strings.cyocCreationRelationshipStrangers,
              CyocRelationshipType.friends => strings.cyocCreationRelationshipFriends,
              CyocRelationshipType.friendsWithBenefits =>
                strings.cyocCreationRelationshipFriendsWithBenefits,
              CyocRelationshipType.dating => strings.cyocCreationRelationshipDating,
              CyocRelationshipType.affair => strings.cyocCreationRelationshipAffair,
              CyocRelationshipType.married => strings.cyocCreationRelationshipMarried,
            },
            selected: relationship == selected,
            onTap: () => onSelected(relationship),
            semanticsIdentifier: 'cyoc_creation_relationship_${relationship.name}',
          ),
        ],
      ],
    );
  }
}

class CyocListSelector extends StatelessWidget {
  const CyocListSelector({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.semanticsIdentifier,
    super.key,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String semanticsIdentifier;

  @override
  Widget build(BuildContext context) {
    final style = context.appStyle;
    final palette = context.palette;
    return AutomationSemantics(
      identifier: semanticsIdentifier,
      button: true,
      selected: selected,
      enabled: true,
      child: ClickDetector(
        onClick: onTap,
        child: SizedBox(
          height: CyocDimens.listItemHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.surfaceWhite,
              borderRadius: BorderRadius.circular(CyocDimens.listBorderRadius),
              border: Border.all(
                color: selected ? palette.outlineFixedAccent : palette.outlineDefault,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: CyocDimens.listHorizontalPadding),
              child: Row(
                children: [
                  SizedBox(
                    width: CyocDimens.listEmojiSize,
                    height: CyocDimens.listEmojiSize,
                    child: Center(
                      child: Text(
                        emoji,
                        style: const TextStyle(
                          fontSize: CyocDimens.listEmojiFontSize,
                          height: CyocDimens.listEmojiSize / CyocDimens.listEmojiFontSize,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: CyocDimens.listContentGap),
                  Expanded(
                    child: Text(
                      label,
                      style: style.text.subtitle2.copyWith(color: palette.textOnSurfacePrimary),
                    ),
                  ),
                  const SizedBox(width: CyocDimens.listContentGap),
                  CheckMark(selected: selected, unselectedBorderColor: palette.outlineDefault),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CyocAgeSlider extends StatefulWidget {
  const CyocAgeSlider({required this.age, required this.onChanged, super.key});

  final int age;
  final ValueChanged<int> onChanged;

  static const int minAge = CyocCharacterChoice.minAge;
  static const int maxAge = CyocCharacterChoice.maxAge;

  @override
  State<CyocAgeSlider> createState() => _CyocAgeSliderState();
}

class _CyocAgeSliderState extends State<CyocAgeSlider> {
  late int _age = widget.age;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final style = context.appStyle;
    final labelStyle = style.text.p1.copyWith(color: context.palette.textOnSurfacePrimary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('${CyocAgeSlider.minAge}', style: labelStyle),
            SizedBox(width: style.spacing.space2),
            Expanded(
              child: CharSlider(
                height: CyocDimens.ageSliderHeight,
                trackHeight: CyocDimens.ageTrackHeight,
                thumbSize: CyocDimens.ageThumbSize,
                fillFromStart: true,
                thumbStyle: CharSliderThumbStyle.accentElevated,
                min: CyocAgeSlider.minAge,
                max: CyocAgeSlider.maxAge,
                divisions: CyocAgeSlider.maxAge - CyocAgeSlider.minAge + 1,
                value: _age.toDouble(),
                onChanged: (value) {
                  final next = value.round();
                  if (next != _age) {
                    setState(() => _age = next);
                  }
                },
                onDragEnd: (value) {
                  setState(() => _age = value);
                  widget.onChanged(value);
                },
                onDragStart: () {},
                onDragCancel: () {},
              ),
            ),
            SizedBox(width: style.spacing.space2),
            Text(strings.cyocCreationAgeMax, style: labelStyle),
          ],
        ),
        SizedBox(height: style.spacing.space2),
        Text(
          _age >= CyocAgeSlider.maxAge
              ? strings.cyocCreationAgeMax
              : strings.cyocCreationAgeYearsOld(_age),
          textAlign: TextAlign.center,
          style: style.text.subtitle2.copyWith(color: context.palette.textOnSurfacePrimary),
        ),
      ],
    );
  }
}
