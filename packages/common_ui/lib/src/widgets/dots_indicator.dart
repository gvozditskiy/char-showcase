import 'package:flutter/material.dart';

import '../constants/common_ui_dimens.dart';
import '../curves.dart';
import '../styles.dart';
import 'animated_decoration.dart';

class CharDotsIndicator extends StatelessWidget {
  const CharDotsIndicator({
    required this.total,
    required this.activeIndex,
    this.maxVisible,
    this.activeColor,
    this.inactiveColor,
    super.key,
  });

  final int total;
  final int activeIndex;
  final int? maxVisible;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    if (total <= 1) {
      return const SizedBox.shrink();
    }
    final palette = context.palette;
    final visible = maxVisible == null ? total : (maxVisible! < total ? maxVisible! : total);
    final maxStart = total - visible;
    var start = activeIndex - visible ~/ 2;
    if (start < 0) {
      start = 0;
    }
    if (start > maxStart) {
      start = maxStart;
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(visible, (offset) {
        final index = start + offset;
        final active = index == activeIndex;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: CommonUiDimens.dotsIndicatorHalfSpacing),
          child: SizedBox(
            height: CommonUiDimens.dotsIndicatorActiveSize,
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                  end: active
                      ? CommonUiDimens.dotsIndicatorActiveSize
                      : CommonUiDimens.dotsIndicatorInactiveSize,
                ),
                duration: context.appStyle.durations.short,
                curve: AppCurves.easeOut,
                builder: (context, dotSize, child) =>
                    SizedBox(width: dotSize, height: dotSize, child: child),
                child: AnimatedDecoration(
                  duration: context.appStyle.durations.short,
                  curve: AppCurves.easeOut,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? (activeColor ?? palette.iconOnSurfaceFixedWhite)
                        : (inactiveColor ?? palette.iconOnSurfaceFixedLightGrey),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
