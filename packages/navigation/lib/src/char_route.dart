import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

import 'constants/transition_defaults.dart';
import 'path_info.dart';
import 'transition_type.dart';

class CharRoute extends GoRoute {
  CharRoute({
    required PathInfo pathInfo,
    required GoRouterWidgetBuilder screenBuilder,
    TransitionType transitionType = const TransitionTypeFade(),
    TransitionType Function(BuildContext context, GoRouterState state)? transitionTypeBuilder,
    bool iosPage = false,
    LocalKey Function(GoRouterState state)? pageKeyBuilder,
    super.routes,
    super.redirect,
    super.parentNavigatorKey,
  }) : super(
         path: pathInfo.path,
         name: pathInfo.name,
         pageBuilder: (context, state) {
           final pageKey = pageKeyBuilder?.call(state) ?? state.pageKey;
           if (iosPage) {
             return CupertinoPage(key: pageKey, child: screenBuilder(context, state));
           }
           final currentTransitionType =
               transitionTypeBuilder?.call(context, state) ?? transitionType;
           return currentTransitionType is! TransitionTypeNone
               ? CustomTransitionPage(
                   key: pageKey,
                   child: screenBuilder(context, state),
                   opaque: false,
                   transitionDuration: currentTransitionType.transitionDuration,
                   reverseTransitionDuration: currentTransitionType.reverseTransitionDuration,
                   transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                       _CharTransition(
                         type: currentTransitionType,
                         animation: animation,
                         child: child,
                       ),
                 )
               : NoTransitionPage(key: pageKey, child: screenBuilder(context, state));
         },
       );
}

class CharShellRoute extends ShellRoute {
  CharShellRoute({
    required ShellRouteBuilder screenBuilder,
    required super.routes,
    GlobalKey<NavigatorState>? key,
    TransitionType transitionType = const TransitionTypeFade(),
    TransitionType Function(BuildContext context, GoRouterState state)? transitionTypeBuilder,
    bool opaque = true,
    super.parentNavigatorKey,
    super.restorationScopeId,
  }) : super(
         navigatorKey: key,
         pageBuilder: (context, state, child) {
           final currentTransitionType =
               transitionTypeBuilder?.call(context, state) ?? transitionType;
           return currentTransitionType is! TransitionTypeNone
               ? CustomTransitionPage(
                   key: state.pageKey,
                   child: screenBuilder(context, state, child),
                   opaque: opaque,
                   transitionDuration: currentTransitionType.transitionDuration,
                   reverseTransitionDuration: currentTransitionType.reverseTransitionDuration,
                   transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                       _CharTransition(
                         type: currentTransitionType,
                         animation: animation,
                         child: child,
                       ),
                 )
               : NoTransitionPage(child: screenBuilder(context, state, child));
         },
       );
}

class _CharTransition extends StatelessWidget {
  const _CharTransition({required this.type, required this.animation, required this.child});

  final TransitionType type;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final transitionType = type;
    final curve = transitionType.curve;
    if (transitionType is TransitionTypeFade) {
      return FadeTransition(
        opacity: curve != null
            ? Tween<double>(
                begin: 0,
                end: 1,
              ).animate(CurvedAnimation(parent: animation, curve: curve))
            : animation,
        child: child,
      );
    } else if (transitionType is TransitionTypeFadeScale) {
      final curvedAnimation = curve != null
          ? CurvedAnimation(parent: animation, curve: curve)
          : animation;
      return FadeTransition(
        opacity: Tween<double>(begin: transitionType.beginOpacity, end: 1).animate(curvedAnimation),
        child: ScaleTransition(
          alignment: transitionType.alignment,
          scale: Tween<double>(begin: transitionType.beginScale, end: 1).animate(curvedAnimation),
          child: child,
        ),
      );
    } else if (transitionType is TransitionTypeScale) {
      return ScaleTransition(
        scale: curve != null
            ? Tween<double>(
                begin: TransitionDefaults.scaleBegin,
                end: 1,
              ).animate(CurvedAnimation(parent: animation, curve: curve))
            : animation,
        child: child,
      );
    } else if (transitionType is TransitionTypeSlide) {
      final beginOffset = switch (transitionType.direction) {
        TransitionTypeSlideDirection.verticalUp => TransitionDefaults.slideFromBottomBegin,
        TransitionTypeSlideDirection.horizontalFromRight => TransitionDefaults.slideFromRightBegin,
      };
      return SlideTransition(
        position: Tween<Offset>(
          begin: beginOffset,
          end: Offset.zero,
        ).animate(curve != null ? CurvedAnimation(parent: animation, curve: curve) : animation),
        child: child,
      );
    } else if (transitionType is TransitionTypeBlur) {
      return FadeTransition(
        opacity: animation,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: TransitionDefaults.blurSigma,
            sigmaY: TransitionDefaults.blurSigma,
          ),
          child: child,
        ),
      );
    } else {
      return child;
    }
  }
}
