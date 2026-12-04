import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../constants/profile_dimens.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({
    required this.title,
    required this.children,
    super.key,
    this.description,
    this.spacing,
  });

  final String title;
  final String? description;
  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final appStyle = context.appStyle;
    final palette = context.palette;
    final itemSpacing = spacing ?? appStyle.spacing.space5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: appStyle.text.h8.copyWith(color: palette.textOnSurfacePrimary)),
        if (description != null) ...[
          const SizedBox(height: ProfileDimens.sectionDescriptionGap),
          Text(description!, style: appStyle.text.p2.copyWith(color: palette.textOnSurfacePrimary)),
        ],
        SizedBox(height: appStyle.spacing.space4),
        DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surfaceWhite,
            borderRadius: appStyle.radii.lgAll,
          ),
          child: Padding(
            padding: EdgeInsets.all(appStyle.spacing.space5),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) SizedBox(height: itemSpacing),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SettingsToggleTile extends StatelessWidget {
  const SettingsToggleTile({
    required this.title,
    required this.value,
    required this.onChanged,
    super.key,
    this.semanticsIdentifier,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticsIdentifier;

  @override
  Widget build(BuildContext context) {
    final appStyle = context.appStyle;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
            style: appStyle.text.h8.copyWith(color: context.palette.textOnSurfacePrimary),
          ),
        ),
        SizedBox(width: appStyle.spacing.space5),
        ToggleSwitch(value: value, onChanged: onChanged, semanticsIdentifier: semanticsIdentifier),
      ],
    );
  }
}
