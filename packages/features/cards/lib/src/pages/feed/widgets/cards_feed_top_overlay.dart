import 'dart:math';

import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../constants/cards_dimens.dart';

class FeedTopOverlay extends StatelessWidget {
  const FeedTopOverlay({super.key});

  static double topInsetOf(BuildContext context) => max(
    MediaQuery.paddingOf(context).top + CardsDimens.topOverlaySafeAreaInset,
    CardsDimens.topOverlayMinInset,
  );

  static double bottomEdgeOf(BuildContext context) =>
      topInsetOf(context) + CardsDimens.topOverlayContentHeight;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Positioned(
      top: topInsetOf(context),
      left: context.appStyle.spacing.space5,
      right: context.appStyle.spacing.space5,
      child: AutomationSemantics(
        identifier: 'cards_feed_top_overlay',
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            context.l10n.cardsFeedTitle,
            style: context.appStyle.text.h5.copyWith(color: palette.textOnSurfaceFixedWhite),
          ),
        ),
      ),
    );
  }
}
