import 'dart:math';

import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import 'floating_navigation_bar.dart';

class RootWithNavBar extends StatelessWidget {
  const RootWithNavBar({required this.body, required this.navBar, super.key});

  final Widget body;
  final Widget? navBar;

  @override
  Widget build(BuildContext context) {
    final navBarWidget = navBar;
    return RootNavBarContextProvider(
      context,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxSize = MediaQuery.sizeOf(context);
          final width = max(0, min(constraints.maxWidth, maxSize.width)).toDouble();
          final height = max(0, min(constraints.maxHeight, maxSize.height)).toDouble();
          return Stack(
            clipBehavior: Clip.none,
            children: [
              const CharBackground(),
              Positioned.fill(
                child: ConstrainedBox(
                  constraints: BoxConstraints.tight(Size(width, height)),
                  child: CharPadding(
                    CharPadding.of(context, includeMedia: false) +
                        EdgeInsets.only(
                          bottom: navBarWidget == null ? 0 : FloatingNavigationBar.reservedHeight,
                        ),
                    child: body,
                  ),
                ),
              ),
              if (navBarWidget != null)
                Positioned(bottom: 0, left: 0, right: 0, child: navBarWidget),
            ],
          );
        },
      ),
    );
  }
}
