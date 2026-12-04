import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../bloc/cyoc_flow/cyoc_flow_controller.dart';
import '../bloc/cyoc_flow/cyoc_flow_step.dart';
import '../constants/cyoc_dimens.dart';
import '../constants/cyoc_durations.dart';
import 'segmented_progress_indicator.dart';

class CyocFlowHost extends StatelessWidget {
  const CyocFlowHost({
    required this.state,
    required this.bodyFactory,
    required this.footerFactory,
    required this.onBack,
    required this.onExit,
    this.title,
    super.key,
  });

  final CyocFlowState state;
  final Widget Function(BuildContext context, CyocFlowStep step) bodyFactory;
  final PreferredSizeWidget? Function(BuildContext context, CyocFlowStep step) footerFactory;
  final String? title;
  final VoidCallback onExit;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final footer = footerFactory(context, state.current);
    final bottomInset =
        MediaQuery.paddingOf(context).bottom +
        MediaQuery.viewInsetsOf(context).bottom +
        CyocDimens.footerMaxPlatformBottomPadding;
    return CharPopScope(
      interceptBack: true,
      onPopInvoked: (_, {required systemPopBlocked}) {
        if (systemPopBlocked) {
          _handleBack();
        }
      },
      child: PageScaffold(
        toolbar: _CyocFlowToolbar(state: state, title: title, onBack: _handleBack, onExit: onExit),
        floatingFooterPadding: EdgeInsets.zero,
        floatingFooter: footer == null
            ? null
            : _CyocFooterChrome(
                key: ValueKey<String>(state.current.key),
                bottomInset: bottomInset,
                child: footer,
              ),
        builder: (context, {required keyboardOpened}) {
          return AnimatedSwitcher(
            duration: CyocDurations.flowStepTransition,
            layoutBuilder: (currentChild, previousChildren) => Stack(
              fit: StackFit.expand,
              alignment: Alignment.topCenter,
              children: [...previousChildren, if (currentChild != null) currentChild],
            ),
            child: KeyedSubtree(
              key: ValueKey<String>(state.current.key),
              child: bodyFactory(context, state.current),
            ),
          );
        },
      ),
    );
  }

  void _handleBack() {
    if (state.canGoBack && state.current.allowsBack) {
      onBack();
      return;
    }
    onExit();
  }
}

class _CyocFlowToolbar extends StatelessWidget implements PreferredSizeWidget {
  const _CyocFlowToolbar({
    required this.state,
    required this.title,
    required this.onBack,
    required this.onExit,
  });

  final CyocFlowState state;
  final String? title;
  final VoidCallback onBack;
  final VoidCallback onExit;

  _CyocToolbarCaption get _caption => _CyocToolbarCaption(
    title: title,
    step: state.progressIndex,
    total: state.progressTotal,
    showProgress: state.hasProgress,
  );

  @override
  Size get preferredSize =>
      Size.fromHeight(CyocDimens.toolbarRowHeight + _caption.preferredSize.height);

  @override
  Widget build(BuildContext context) {
    return CharToolbar(
      height: CyocDimens.toolbarRowHeight,
      leadingActions: [if (state.current.allowsBack) _CyocBackButton(onTap: onBack)],
      trailingActions: [
        CharIconButton(
          icon: Icons.close_rounded,
          side: CyocDimens.toolbarButtonSize,
          iconSide: CyocDimens.toolbarIconSize,
          hasCircularBackground: true,
          hasShadow: false,
          color: context.palette.surfaceExtraLight,
          colorFilter: context.palette.iconOnSurfacePrimary,
          onTap: onExit,
          semanticsIdentifier: 'cyoc_flow_close_button',
        ),
      ],
      bottom: _caption,
    );
  }
}

class _CyocFooterChrome extends StatelessWidget implements PreferredSizeWidget {
  const _CyocFooterChrome({required this.child, required this.bottomInset, super.key});

  final PreferredSizeWidget child;
  final double bottomInset;

  @override
  Size get preferredSize =>
      Size.fromHeight(CyocDimens.footerFadeHeight + child.preferredSize.height + bottomInset);

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(left: 0, right: 0, top: 0, bottom: -bottomInset, child: const _CyocFooterMask()),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: CyocDimens.footerFadeHeight),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: CyocDimens.footerHorizontalMargin),
              child: child,
            ),
          ],
        ),
      ],
    );
  }
}

class _CyocFooterMask extends StatelessWidget {
  const _CyocFooterMask();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: CyocDimens.footerFadeHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  palette.surfaceTranslucentWhite.withAlphaPercent(0),
                  palette.surfaceTranslucentWhite.withAlphaPercent(
                    CyocDimens.footerFadeEndAlphaPercent,
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  palette.surfaceTranslucentWhite.withAlphaPercent(
                    CyocDimens.footerFadeEndAlphaPercent,
                  ),
                  palette.surfaceTranslucentWhite,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CyocToolbarCaption extends StatelessWidget implements PreferredSizeWidget {
  const _CyocToolbarCaption({
    required this.title,
    required this.step,
    required this.total,
    required this.showProgress,
  });

  final String? title;
  final int step;
  final int total;
  final bool showProgress;

  bool get _hasProgressBar => showProgress && total > 1;

  @override
  Size get preferredSize {
    var height = CyocDimens.toolbarCaptionBottomPadding;
    if (title != null) {
      height += CyocDimens.toolbarCaptionGap + CyocDimens.toolbarTitleHeight;
    }
    if (_hasProgressBar) {
      height += CyocDimens.toolbarCaptionGap + CyocDimens.toolbarProgressHeight;
    }
    return Size.fromHeight(height);
  }

  @override
  Widget build(BuildContext context) {
    final style = context.appStyle;
    final titleText = title;
    return Padding(
      padding: const EdgeInsets.only(bottom: CyocDimens.toolbarCaptionBottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (titleText != null) ...[
            const SizedBox(height: CyocDimens.toolbarCaptionGap),
            SizedBox(
              height: CyocDimens.toolbarTitleHeight,
              child: Text(
                titleText,
                textAlign: TextAlign.center,
                style: style.text.h6.copyWith(color: context.palette.textOnSurfacePrimary),
              ),
            ),
          ],
          if (_hasProgressBar) ...[
            const SizedBox(height: CyocDimens.toolbarCaptionGap),
            SegmentedProgressIndicator(
              step: step,
              total: total,
              width: MediaQuery.sizeOf(context).width - CyocDimens.toolbarCaptionSideMargin * 2,
            ),
          ],
        ],
      ),
    );
  }
}

class _CyocBackButton extends StatelessWidget {
  const _CyocBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CharIconButton(
      icon: Icons.arrow_back_ios_new_rounded,
      side: CyocDimens.toolbarButtonSize,
      iconSide: CyocDimens.toolbarIconSize,
      hasCircularBackground: true,
      hasShadow: false,
      color: context.palette.surfaceExtraLight,
      colorFilter: context.palette.iconOnSurfacePrimary,
      onTap: onTap,
      semanticsIdentifier: 'cyoc_creation_back_button',
    );
  }
}
