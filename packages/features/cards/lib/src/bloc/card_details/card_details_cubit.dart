import 'dart:async';

import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:navigation/navigation.dart';

import '../../model/event/card_details_opened_event.dart';
import '../../usecase/like_character_use_case.dart';
import 'card_details_state.dart';

class CardDetailsCubit extends Cubit<CardDetailsState> with SafeCubit<CardDetailsState> {
  CardDetailsCubit(
    this._logger,
    this._navigator,
    this._analyticsService,
    this._characterRepository,
    this._likeCharacter,
  ) : super(const CardDetailsState());

  final Logger _logger;
  final AppNavigator _navigator;
  final AnalyticsService _analyticsService;
  final CharacterRepository _characterRepository;
  final LikeCharacterUseCase _likeCharacter;

  StreamSubscription<CharacterModel?>? _subscription;
  bool _openedTracked = false;

  void onOpened(String characterId) {
    if (_subscription != null) {
      return;
    }
    safeEmit(state.copyWith(loadingInfo: true));
    _subscription = _characterRepository
        .watchCharacter(characterId)
        .listen(
          _onCharacterUpdated,
          onError: (Object e) {
            _logger.e('[CARD_DETAILS] load failed for $characterId', error: e);
            safeEmit(state.copyWith(loadingInfo: false));
          },
        );
  }

  Future<void> onLike() => _toggleLike(_likeCharacter.like, 'like');

  Future<void> onUnlike() => _toggleLike(_likeCharacter.unlike, 'unlike');

  void onToastShown() {
    if (state.toastType == CardDetailsToastType.none) {
      return;
    }
    safeEmit(state.copyWith(toastType: CardDetailsToastType.none));
  }

  void onClose() {
    if (state.processing) {
      return;
    }
    _navigator.goBack();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }

  Future<void> _toggleLike(
    Future<Result<void, CharacterError>> Function(CharacterModel character) action,
    String actionName,
  ) async {
    final character = state.character;
    if (state.processing || character == null) {
      return;
    }
    safeEmit(state.copyWith(processing: true));
    final result = await action(character);
    if (result case Err(:final error)) {
      _logger.e('[CARD_DETAILS] $actionName failed: $error');
      safeEmit(state.copyWith(toastType: CardDetailsToastType.likeError));
    }
    safeEmit(state.copyWith(processing: false));
  }

  void _onCharacterUpdated(CharacterModel? character) {
    safeEmit(
      CardDetailsState(
        character: character,
        toastType: state.toastType,
        processing: state.processing,
      ),
    );
    if (character != null && !_openedTracked) {
      _openedTracked = true;
      _analyticsService.trackEvent(CharacterDetailsOpenedEvent(character));
    }
  }
}
