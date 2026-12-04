import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../constants/cards_dimens.dart';

class FeedLoadingView extends StatelessWidget {
  const FeedLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CharLoader(dimension: CardsDimens.feedLoaderDimension));
  }
}

class FeedEmptyView extends StatelessWidget {
  const FeedEmptyView({
    required this.title,
    required this.description,
    required this.actionTitle,
    required this.onRetry,
    super.key,
  });

  final String title;
  final String description;
  final String actionTitle;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.appStyle.spacing.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: context.appStyle.text.h5.copyWith(color: palette.textOnSurfaceFixedWhite),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: CardsDimens.contentBlockGap),
            Text(
              description,
              style: context.appStyle.text.p2.copyWith(color: palette.textOnSurfaceFixedSecondary),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.appStyle.spacing.space5),
            ThemedButton(
              text: actionTitle,
              onPressed: onRetry,
              theme: ThemedButtonTheme.fixedWhite(context),
              textStyle: context.appStyle.text.subtitle1,
              semanticsIdentifier: 'cards_feed_empty_action_button',
            ),
          ],
        ),
      ),
    );
  }
}
