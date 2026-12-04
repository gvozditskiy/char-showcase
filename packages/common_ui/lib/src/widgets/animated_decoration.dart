import 'package:flutter/widgets.dart';

class AnimatedDecoration extends StatelessWidget {
  const AnimatedDecoration({
    required this.decoration,
    required this.duration,
    required this.curve,
    this.child,
    super.key,
  });

  final Decoration decoration;
  final Duration duration;
  final Curve curve;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Decoration>(
      tween: DecorationTween(end: decoration),
      duration: duration,
      curve: curve,
      builder: (context, value, child) => DecoratedBox(decoration: value, child: child),
      child: child,
    );
  }
}
