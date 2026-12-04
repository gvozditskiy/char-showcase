part of 'root_bloc.dart';

enum SurveyExit { none, inProgress, awaitingPop }

class RootState {
  const RootState({
    required this.totalScreenNumber,
    required this.currentScreenNumber,
    this.exit = SurveyExit.none,
    this.config,
  });

  const RootState.init()
    : totalScreenNumber = 0,
      currentScreenNumber = 0,
      exit = SurveyExit.none,
      config = null;

  final int totalScreenNumber;
  final int currentScreenNumber;
  final SurveyExit exit;
  final SurveyFlowConfig<SurveyScreenModel>? config;

  bool get finished => exit != SurveyExit.none;

  RootState copyWith({
    int? totalScreenNumber,
    int? currentScreenNumber,
    SurveyExit? exit,
    SurveyFlowConfig<SurveyScreenModel>? config,
  }) {
    return RootState(
      totalScreenNumber: totalScreenNumber ?? this.totalScreenNumber,
      currentScreenNumber: currentScreenNumber ?? this.currentScreenNumber,
      exit: exit ?? this.exit,
      config: config ?? this.config,
    );
  }
}
