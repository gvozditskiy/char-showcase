import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import 'cards_feed_top_overlay.dart';

class FeedScaffold extends StatelessWidget {
  const FeedScaffold({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AutomationSemantics(
      identifier: 'cards_feed_root_screen',
      child: ColoredBox(
        color: context.palette.surfaceFixedBlackBg,
        child: Stack(children: [...children, const FeedTopOverlay()]),
      ),
    );
  }
}
