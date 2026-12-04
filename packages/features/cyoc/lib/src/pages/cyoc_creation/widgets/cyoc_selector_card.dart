import 'dart:math';

import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../constants/cyoc_dimens.dart';

class CyocSelectorCard<T> extends StatelessWidget {
  const CyocSelectorCard({
    required this.value,
    required this.selected,
    required this.onChanged,
    required this.title,
    required this.imageUrl,
    this.semanticsIdentifier,
    this.width = CyocDimens.selectorCardWidth,
    this.height = CyocDimens.selectorCardHeight,
    this.borderRadius,
    this.titleBottomPadding = CyocDimens.selectorCardTitleInset,
    this.titleHorizontalPadding = CyocDimens.selectorCardTitleInset,
    super.key,
  });

  final T value;
  final bool selected;
  final ValueChanged<T> onChanged;
  final String title;
  final String imageUrl;
  final String? semanticsIdentifier;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final double titleBottomPadding;
  final double titleHorizontalPadding;

  static const aspectRatio = CyocDimens.selectorCardWidth / CyocDimens.selectorCardHeight;
  static const gradientStops = [0.0, 0.635, 1.0];
  static const glowCenter = Alignment(0.0125, -0.0846);

  @override
  Widget build(BuildContext context) {
    final style = context.appStyle;
    final palette = context.palette;
    final radius = borderRadius ?? style.radii.xlAll;
    return AutomationSemantics(
      identifier: semanticsIdentifier,
      button: true,
      selected: selected,
      enabled: true,
      child: ClickDetector(
        onClick: () => onChanged(value),
        child: SizedBox(
          width: width,
          height: height,
          child: CyocCardSurface(
            borderRadius: radius,
            glowCenter: glowCenter,
            glowRadius: CyocDimens.selectorCardGlowRadius,
            title: title,
            titleStyle: style.text.subtitle2.copyWith(color: palette.textOnSurfaceFixedWhite),
            titlePadding: EdgeInsets.fromLTRB(
              titleHorizontalPadding,
              0,
              titleHorizontalPadding,
              titleBottomPadding,
            ),
            artwork: CyocCardArtwork(imageUrl: imageUrl),
            selected: selected,
            showSelectedBorder: true,
            checkMark: CheckMark(
              selected: selected,
              overImg: true,
              tickSize: CyocDimens.selectorCardTickSize,
              unselectedBorderColor: palette.outlineFixedMedium,
            ),
          ),
        ),
      ),
    );
  }
}

class CyocChoiceCard extends StatelessWidget {
  const CyocChoiceCard({
    required this.title,
    this.imageUrl = '',
    this.image,
    this.semanticsIdentifier,
    super.key,
  });

  final String title;
  final String imageUrl;
  final Widget? image;
  final String? semanticsIdentifier;

  static const glowCenter = Alignment(0, 0.0058);
  static const aspectRatio = CyocDimens.choiceCardWidth / CyocDimens.choiceCardHeight;

  @override
  Widget build(BuildContext context) {
    final style = context.appStyle;
    final palette = context.palette;
    return AutomationSemantics(
      identifier: semanticsIdentifier,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: CyocCardSurface(
          borderRadius: style.radii.lgAll,
          glowCenter: glowCenter,
          glowRadius: CyocDimens.choiceCardGlowRadius,
          title: title,
          titleStyle: style.text.subtitle4.copyWith(color: palette.textOnSurfaceFixedWhite),
          titlePadding: const EdgeInsets.fromLTRB(
            CyocDimens.choiceCardTitleInset,
            0,
            CyocDimens.choiceCardTitleInset,
            CyocDimens.choiceCardTitleInset,
          ),
          artwork: image ?? CyocCardArtwork(imageUrl: imageUrl),
        ),
      ),
    );
  }
}

class CyocCardSurface extends StatelessWidget {
  const CyocCardSurface({
    required this.borderRadius,
    required this.glowCenter,
    required this.glowRadius,
    required this.title,
    required this.titleStyle,
    required this.titlePadding,
    required this.artwork,
    this.selected = false,
    this.showSelectedBorder = false,
    this.checkMark,
    super.key,
  });

  final BorderRadius borderRadius;
  final Alignment glowCenter;
  final double glowRadius;
  final String title;
  final TextStyle titleStyle;
  final EdgeInsets titlePadding;
  final Widget artwork;
  final bool selected;
  final bool showSelectedBorder;
  final Widget? checkMark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final mark = checkMark;
    return DecoratedBox(
      decoration: BoxDecoration(color: palette.surfaceFixedBlackBg, borderRadius: borderRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: RadialGradient(
            center: glowCenter,
            radius: glowRadius,
            colors: [palette.surfaceFixedAccent, palette.surfaceFixedAccent.withAlphaPercent(0)],
          ),
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: CyocSelectorCard.gradientStops,
                      colors: [
                        palette.surfaceFixedBlackBg.withAlphaPercent(0),
                        palette.surfaceFixedBlackBg.withAlphaPercent(0),
                        palette.surfaceFixedBlackBg.withAlphaPercent(
                          CyocDimens.selectorCardFadeAlphaPercent,
                        ),
                      ],
                    ),
                  ),
                  child: artwork,
                ),
              ),
              if (showSelectedBorder && selected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: borderRadius,
                      border: Border.all(color: palette.outlineFixedAccent),
                    ),
                  ),
                ),
              Positioned(
                bottom: titlePadding.bottom,
                left: titlePadding.left,
                right: titlePadding.right,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: titleStyle,
                  maxLines: CyocDimens.selectorCardTitleMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (mark != null)
                Positioned(
                  top: CyocDimens.cardCheckMarkInset,
                  right: CyocDimens.cardCheckMarkInset,
                  child: mark,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class CyocCardArtwork extends StatelessWidget {
  const CyocCardArtwork({required this.imageUrl, super.key});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return const SizedBox.expand();
    }
    return Image.asset(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );
  }
}

class CyocAgeCardArt extends StatelessWidget {
  const CyocAgeCardArt({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.palette.iconOnSurfaceFixedBlack;
    final arrow = Icon(
      Icons.north_east_rounded,
      size: CyocDimens.ageArtArrowSize.height,
      color: color,
    );
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: CyocDimens.choiceCardWidth,
        height: CyocDimens.choiceCardHeight,
        child: Stack(
          children: [
            Positioned(
              left: CyocDimens.upArrowOffset.dx,
              top: CyocDimens.upArrowOffset.dy,
              child: arrow,
            ),
            Positioned(
              left: CyocDimens.downArrowOffset.dx,
              top: CyocDimens.downArrowOffset.dy,
              child: Transform.rotate(angle: pi, child: arrow),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: CyocDimens.ageArtLabelTop,
              child: Text(
                context.l10n.cyocCreationAgeArtLabel,
                textAlign: TextAlign.center,
                style: context.appStyle.text.h5.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
