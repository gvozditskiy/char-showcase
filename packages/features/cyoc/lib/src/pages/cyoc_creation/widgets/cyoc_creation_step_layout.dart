import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

class CyocCreationStepLayout extends StatelessWidget {
  const CyocCreationStepLayout({required this.children, this.contentPadding, super.key});

  final List<Widget> children;
  final EdgeInsets? contentPadding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding:
          (contentPadding ??
              EdgeInsets.symmetric(
                horizontal: context.appStyle.spacing.space5,
                vertical: context.appStyle.spacing.space4,
              )) +
          EdgeInsets.only(bottom: CharPadding.of(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}
