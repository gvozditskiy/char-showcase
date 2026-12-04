import 'package:flutter/material.dart';

import '../../constants/common_ui_dimens.dart';
import '../../styles.dart';
import '../animated_decoration.dart';
import '../automation_semantics.dart';
import '../click_detector.dart';

class ToggleSwitch extends StatelessWidget {
  const ToggleSwitch({
    required this.value,
    required this.onChanged,
    super.key,
    this.semanticsIdentifier,
  });
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticsIdentifier;

  @override
  Widget build(BuildContext context) {
    final curves = context.appStyle.curves;
    final defaultDuration = context.appStyle.durations.medium;
    final palette = context.palette;
    final trackColor = value ? palette.surfaceFixedAccent : palette.surfaceLight;
    final thumbPosition = value
        ? CommonUiDimens.toggleSwitchTrackWidth -
              CommonUiDimens.toggleSwitchThumbSize -
              CommonUiDimens.toggleSwitchThumbPadding
        : CommonUiDimens.toggleSwitchThumbPadding;
    return AutomationSemantics(
      identifier: semanticsIdentifier,
      button: true,
      selected: value,
      enabled: true,
      child: ClickDetector(
        onClick: () => onChanged(!value),
        child: Stack(
          children: [
            SizedBox(
              width: CommonUiDimens.toggleSwitchTrackWidth,
              height: CommonUiDimens.toggleSwitchTrackHeight,
              child: AnimatedDecoration(
                duration: defaultDuration,
                curve: curves.slowInSlowOutCurve,
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(CommonUiDimens.toggleSwitchTrackHeight / 2),
                  ),
                ),
              ),
            ),
            AnimatedPositionedDirectional(
              top: CommonUiDimens.toggleSwitchThumbPadding,
              start: thumbPosition,
              duration: defaultDuration,
              curve: curves.slowInSlowOutCurve,
              child: SizedBox(
                width: CommonUiDimens.toggleSwitchThumbSize,
                height: CommonUiDimens.toggleSwitchThumbSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.surfaceFixedWhite,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(CommonUiDimens.toggleSwitchThumbSize / 2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
