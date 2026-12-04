import 'package:flutter/painting.dart';

abstract final class TransitionDefaults {
  static const defaultDuration = Duration(milliseconds: 400);
  static const scaleBegin = 0.5;
  static const blurSigma = 60.0;
  static const slideFromBottomBegin = Offset(0, 1);
  static const slideFromRightBegin = Offset(1, 0);
}
