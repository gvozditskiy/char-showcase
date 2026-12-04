import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../constants/cards_dimens.dart';
import 'cards_feed_promo_benefit.dart';

class FeedCreateCharacterCard extends StatelessWidget {
  const FeedCreateCharacterCard({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AutomationSemantics(
      identifier: 'cards_feed_create_character_card',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(CardsDimens.feedCardRadius),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [palette.surfaceFixedAccent, palette.surfaceFixedDarkAccent],
              ),
            ),
            child: _FeedCreateCharacterContent(onTap: onTap),
          ),
        ),
      ),
    );
  }
}

class _FeedCreateCharacterContent extends StatelessWidget {
  const _FeedCreateCharacterContent({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final text = context.appStyle.text;
    final foreground = context.palette.textOnSurfaceFixedWhite;

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: context.appStyle.spacing.space5),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              strings.cardsFeedCreateCharacterTitle,
              textAlign: TextAlign.center,
              style: text.h4.copyWith(color: foreground, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: context.appStyle.spacing.space6),
            FeedPromoBenefit(
              icon: Icons.auto_fix_high_rounded,
              title: strings.cardsFeedCreateCharacterLook,
            ),
            SizedBox(height: context.appStyle.spacing.space5),
            FeedPromoBenefit(
              icon: Icons.local_fire_department_rounded,
              title: strings.cardsFeedCreateCharacterPersonality,
            ),
            const SizedBox(height: CardsDimens.createCardTitleGap),
            ThemedButton(
              text: strings.cardsFeedCreateCharacterButton,
              onPressed: onTap,
              size: ThemedButtonSize.xl,
              theme: ThemedButtonTheme.secondary(context),
              withShimmer: true,
              leadingIcon: const ThemedButtonIcon(icon: Icons.auto_fix_high_rounded),
              textStyle: text.h7.copyWith(fontWeight: FontWeight.w900),
              semanticsIdentifier: 'cards_feed_create_character_button',
            ),
          ],
        ),
      ),
    );
  }
}
