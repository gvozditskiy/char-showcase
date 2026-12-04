import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';
import '../../../constants/cyoc_dimens.dart';

class CyocSectionHeader extends StatelessWidget {
  const CyocSectionHeader({
    required this.title,
    this.info,
    this.trailing,
    this.verticalPadding = CyocDimens.sectionHeaderCompactVerticalPadding,
    super.key,
  });

  final String title;
  final Widget? info;
  final Widget? trailing;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final style = context.appStyle;
    final action = trailing;
    final infoAction = info;
    Widget text = Text(
      title,
      style: style.text.h8.copyWith(color: context.palette.textOnSurfacePrimary),
    );
    if (infoAction != null) {
      text = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: text),
          const SizedBox(width: CyocDimens.sectionHeaderInfoGap),
          infoAction,
        ],
      );
    }
    final vertical = action == null
        ? verticalPadding
        : CyocDimens.sectionHeaderTrailingVerticalPadding;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: style.spacing.space5, vertical: vertical),
      child: action == null
          ? text
          : Row(
              children: [
                Expanded(child: text),
                action,
              ],
            ),
    );
  }
}
