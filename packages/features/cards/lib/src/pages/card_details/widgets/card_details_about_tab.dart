import 'package:characters_api/characters_api.dart';
import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../constants/cards_dimens.dart';
import '../../../widgets/rounded_interest_item.dart';

class CardDetailsAboutTab extends StatelessWidget {
  const CardDetailsAboutTab({required this.character, required this.bottomInset, super.key});

  final CharacterModel character;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final spacing = context.appStyle.spacing;
    final styles = context.appStyle.text;
    final strings = context.l10n;
    final interests = character.tags.where((tag) => tag.isNotEmpty).toList();
    final attributes = (character.attributes ?? const <String, String>{}).values
        .where((value) => value.isNotEmpty)
        .toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.space5, spacing.space4, spacing.space5, bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (character.publicBio.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: CardsDimens.aboutSectionGap),
              child: SectionItem(
                strings.detailsBioSectionTitle,
                Text(
                  character.publicBio,
                  style: styles.p1.copyWith(color: palette.textOnSurfacePrimary),
                ),
              ),
            ),
          if (interests.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: CardsDimens.aboutSectionGap),
              child: SectionItem(strings.detailsInterestsSectionTitle, _Chips(titles: interests)),
            ),
          if (attributes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: CardsDimens.aboutSectionGap),
              child: SectionItem(strings.detailsAttributesSectionTitle, _Chips(titles: attributes)),
            ),
        ],
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.titles});

  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: CardsDimens.chipSpacing,
      runSpacing: CardsDimens.chipSpacing,
      children: titles.map((title) => RoundedInterestItem(title: title)).toList(),
    );
  }
}
