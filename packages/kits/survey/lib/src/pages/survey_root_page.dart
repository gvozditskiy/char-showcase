import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/root_bloc.dart';
import '../constants/survey_dimens.dart';
import '../flow/flow_host.dart';
import '../flow/survey_screen_factory.dart';
import '../model/survey_screen_model.dart';

class SurveyRootPage extends StatefulWidget {
  const SurveyRootPage({
    required this.bloc,
    required this.flowController,
    required this.screenFactory,
    super.key,
  });

  final BaseSurveyRootBloc<SurveyScreenModel> bloc;
  final FlowHostController<SurveyScreenModel> flowController;
  final SurveyScreenFactory<SurveyScreenModel> screenFactory;

  @override
  State<SurveyRootPage> createState() => _SurveyRootPageState();
}

class _SurveyRootPageState extends State<SurveyRootPage> {
  BaseSurveyRootBloc<SurveyScreenModel> get _bloc => widget.bloc;
  FlowHostController<SurveyScreenModel> get _flowController => widget.flowController;

  @override
  void initState() {
    super.initState();
    _bloc.add(const RootStartedEvent());
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final flow = BlocBuilder<BaseSurveyRootBloc<SurveyScreenModel>, RootState>(
      bloc: _bloc,
      buildWhen: (previous, current) => previous.config != current.config,
      builder: (context, state) {
        final config = state.config;
        if (config == null) {
          return const SizedBox.shrink();
        }
        return FlowHost<SurveyScreenModel>(
          controller: _flowController,
          config: config,
          screenFactory: widget.screenFactory,
          navigator: _bloc,
        );
      },
    );

    return CharPopScope(
      interceptBack: true,
      onPopInvoked: (_, {required systemPopBlocked}) => _onBack(),
      child: Stack(
        children: [
          const Positioned.fill(child: CharBackground()),
          Positioned.fill(
            child: CharPadding(
              CharPadding.of(context, includeMedia: false) +
                  const EdgeInsets.only(top: SurveyDimens.contentTopInset),
              child: flow,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: BlocBuilder<BaseSurveyRootBloc<SurveyScreenModel>, RootState>(
              bloc: _bloc,
              buildWhen: (previous, current) =>
                  previous.currentScreenNumber != current.currentScreenNumber ||
                  previous.totalScreenNumber != current.totalScreenNumber,
              builder: (context, state) => CharToolbar(
                height: SurveyDimens.toolbarHeight,
                padding: const EdgeInsets.only(top: SurveyDimens.toolbarTopPadding),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.8, 1],
                    colors: [
                      palette.surfaceTranslucentWhite,
                      palette.surfaceTranslucentWhite.withAlphaPercent(0),
                    ],
                  ),
                ),
                onBackClick: state.currentScreenNumber > 1 ? _onBack : null,
                onCloseClick: () => _bloc.add(const RootScreenClosePressedEvent()),
                titleWidget: SizedBox(
                  width: SurveyDimens.progressBarWidth,
                  child: CharLinearProgressBar(progress: _progress(state)),
                ),
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(SurveyDimens.toolbarBottomHeight),
                  child: SizedBox(height: SurveyDimens.toolbarBottomHeight),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onBack() => _bloc.add(RootScreenBackPressedEvent(screenKey: _flowController.currentKey));

  double _progress(RootState state) {
    final progress = state.currentScreenNumber / state.totalScreenNumber;
    return progress.isNaN ? 0 : progress;
  }
}
