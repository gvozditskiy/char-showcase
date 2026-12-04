import 'package:flutter/material.dart';
import 'package:flutter_styled_toast/flutter_styled_toast.dart';

import 'styles.dart';

abstract final class _ToastRegistry {
  static final Map<String, ToastFuture> futures = {};
}

extension ToastX on BuildContext {
  void showToast(String text, {Duration? duration}) {
    if (_ToastRegistry.futures.containsKey(text)) {
      _ToastRegistry.futures[text]?.dismiss();
    }
    final style = appStyle;
    final toast = showToastWidget(
      Padding(
        padding: EdgeInsets.all(style.spacing.space5),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: style.radii.mdAll,
                  color: palette.surfaceMedium,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: style.spacing.space4,
                vertical: style.spacing.space3,
              ),
              child: Text(
                text,
                style: style.text.p2.copyWith(color: palette.textOnSurfaceFixedWhite),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
      context: this,
      alignment: Alignment.topCenter,
      position: StyledToastPosition.top,
      animation: StyledToastAnimation.fade,
      reverseAnimation: StyledToastAnimation.fade,
      dismissOtherToast: true,
      duration: duration,
      onDismiss: () {
        _ToastRegistry.futures.remove(text);
      },
    );
    _ToastRegistry.futures[text] = toast;
  }
}
