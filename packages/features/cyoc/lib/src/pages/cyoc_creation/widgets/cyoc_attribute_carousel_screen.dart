import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import 'cyoc_creation_step_layout.dart';
import 'cyoc_selector_carousel.dart';

class CyocAttributeCarouselScreen<T> extends StatelessWidget {
  const CyocAttributeCarouselScreen({
    required this.title,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.titleOf,
    required this.imageUrlOf,
    required this.idOf,
    required this.semanticsPrefix,
    super.key,
  });

  final String title;
  final List<T> options;
  final T? selected;
  final ValueChanged<T> onChanged;
  final String Function(T value) titleOf;
  final String Function(T value) imageUrlOf;
  final String Function(T value) idOf;
  final String semanticsPrefix;

  @override
  Widget build(BuildContext context) {
    return AutomationSemantics(
      identifier: '${semanticsPrefix}_screen',
      child: CyocCreationStepLayout(
        contentPadding: EdgeInsets.only(top: context.appStyle.spacing.space5),
        children: [
          CyocSelectorCarousel<T>(
            title: title,
            options: options,
            selected: selected,
            onChanged: onChanged,
            titleOf: titleOf,
            imageUrlOf: imageUrlOf,
            semanticsPrefix: semanticsPrefix,
            idOf: idOf,
            isCompact: false,
          ),
        ],
      ),
    );
  }
}
