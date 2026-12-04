import 'dart:async';

import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:navigation/navigation.dart';

import '../../cards_exits.dart';
import '../../model/event/card_events.dart';
import '../../model/event/feed_gate_events.dart';
import '../../route/cards_paths.dart';
import '../../usecase/like_character_use_case.dart';
import 'cards_feed_state.dart';

class CardsFeedCubit extends Cubit<CardsFeedState> with SafeCubit<CardsFeedState> {
  CardsFeedCubit(
    this._characterRepository,
    this._exits,
    this._appNavigator,
    this._analyticsService,
    this._logger,
    this._likeCharacter,
  ) : super(CardsFeedState(initialLoading: true));

  static const int _feedLimit = 10;
  static const int _createCharacterPromoCardCount = 5;
  static const int _loadMoreThreshold = 3;

  final CharacterRepository _characterRepository;
  final CardsExits _exits;
  final AppNavigator _appNavigator;
  final AnalyticsService _analyticsService;
  final Logger _logger;
  final LikeCharacterUseCase _likeCharacter;

  static const _promoImpressionKey = 'promo:create_character';

  StreamSubscription<List<CharacterModel>>? _charactersSubscription;
  int _loadGeneration = 0;
  final Set<String> _impressions = {};

  Future<void> onOpened() async {
    if (_charactersSubscription != null) {
      return;
    }
    _charactersSubscription = _characterRepository.watchCharacters().listen(
      _onCharactersUpdated,
      onError: (Object e) => _logger.e('[CARDS_FEED] Character updates failed', error: e),
    );
    await _loadFirstPage();
  }

  Future<void> onRefresh() => _loadFirstPage();

  void onToastShown() {
    if (state.toastType == CardsFeedToastType.none) {
      return;
    }
    safeEmit(state.copyWith(toastType: CardsFeedToastType.none, toastCharacterName: ''));
  }

  void onAdvanceHandled() {
    if (state.advanceToCharacterId == null) {
      return;
    }
    safeEmit(state.copyWith(advanceToCharacterId: null));
  }

  void onPageChanged(int pageIndex) {
    switch (state.feedItemAt(pageIndex)) {
      case CardsFeedCharacterItem(:final character, :final characterIndex):
        _onCardShown(character);
        _loadNextPageNearEnd(characterIndex);
      case CardsFeedCreateCharacterItem():
        _onCreateCharacterPromoShown();
      case CardsFeedLoadingItem():
      case null:
        break;
    }
  }

  void onCreateCharacterPromoTap() {
    _analyticsService.trackEvent(FeedCreateCharacterPromoTappedEvent());
    _exits.createCharacterRequested();
  }

  Future<void> onLike(CharacterModel character) async {
    final currentCharacter = state.characterById(character.id) ?? character;
    if (state.isLikeProcessing(currentCharacter.id)) {
      return;
    }

    _setLikeProcessing(currentCharacter.id, processing: true);
    final result = state.isLiked(currentCharacter.id)
        ? await _likeCharacter.unlike(currentCharacter)
        : await _likeCharacter.like(currentCharacter);
    if (result case Err(:final error)) {
      _logger.e('[CARDS_FEED] Feed like toggle failed for ${currentCharacter.id}: $error');
      safeEmit(state.copyWith(toastType: CardsFeedToastType.likeError));
    }
    _setLikeProcessing(currentCharacter.id, processing: false);
  }

  void onCharacterTap(CharacterModel character) {
    final currentCharacter = state.characterById(character.id) ?? character;
    if (state.isLikeProcessing(currentCharacter.id)) {
      return;
    }
    _appNavigator.goNamed(
      CardsPath.cardDetails,
      params: {CardsPath.characterIdParam: currentCharacter.id},
    );
  }

  @override
  Future<void> close() async {
    await _charactersSubscription?.cancel();
    return super.close();
  }

  void _onCreateCharacterPromoShown() {
    if (!_impressions.add(_promoImpressionKey)) {
      return;
    }
    _analyticsService.trackEvent(FeedCreateCharacterPromoShownEvent());
  }

  void _onCharactersUpdated(List<CharacterModel> dbCharacters) {
    final characters = state.characters;
    if (state.initialLoading || dbCharacters.isEmpty) {
      return;
    }

    final updatedById = {for (final character in dbCharacters) character.id: character};
    var changed = false;
    final updatedCharacters = <CharacterModel>[];
    for (final character in characters) {
      final updated = updatedById[character.id];
      if (updated != null && updated != character) {
        changed = true;
        updatedCharacters.add(updated);
      } else {
        updatedCharacters.add(character);
      }
    }

    final feedIds = characters.map((character) => character.id).toSet();
    final createdCharacters = dbCharacters
        .where((character) => character.cyoc && !feedIds.contains(character.id))
        .toList();
    if (createdCharacters.isNotEmpty) {
      final firstCharacter = createdCharacters.first;
      safeEmit(
        state.copyWith(
          characters: [...createdCharacters, ...updatedCharacters],
          advanceToCharacterId: firstCharacter.id,
          toastType: CardsFeedToastType.characterJoined,
          toastCharacterName: firstCharacter.name,
        ),
      );
      return;
    }
    if (!changed) {
      return;
    }

    safeEmit(state.copyWith(characters: updatedCharacters));
  }

  Future<void> _loadFirstPage() async {
    _loadGeneration++;
    _impressions.clear();
    safeEmit(CardsFeedState(initialLoading: true));
    await _loadPage(cursor: null);
  }

  Future<void> _loadNextPage() async {
    if (state.initialLoading || state.loadingNext || state.endReached) {
      return;
    }
    safeEmit(
      state.copyWith(loadingNext: true, loadFailed: false, toastType: CardsFeedToastType.none),
    );
    await _loadPage(cursor: state.nextCursor);
  }

  Future<void> _loadPage({required String? cursor}) async {
    final generation = _loadGeneration;
    final isFirstPage = cursor == null;
    final result = await _characterRepository.fetchCharacterFeed(limit: _feedLimit, cursor: cursor);
    if (isClosed || generation != _loadGeneration) {
      return;
    }
    switch (result) {
      case Ok(value: final response):
        final previousCharacters = state.characters;
        final characters = isFirstPage || previousCharacters.isEmpty
            ? response.characters
            : [...previousCharacters, ..._newCharacters(previousCharacters, response.characters)];
        final endReached = response.nextCursor == null;

        safeEmit(
          state.copyWith(
            characters: characters,
            nextCursor: response.nextCursor,
            initialLoading: false,
            loadingNext: false,
            endReached: endReached,
            loadFailed: false,
            createCharacterPromoAfterCharacterId: _resolveCreateCharacterPromoAfterCharacterId(
              characters,
              endReached: endReached,
            ),
          ),
        );
        if (characters.isNotEmpty && isFirstPage) {
          _onCardShown(characters.first);
        }
      case Err(:final error):
        _logger.e('[CARDS_FEED] Feed load failed: $error');
        safeEmit(
          state.copyWith(
            initialLoading: false,
            loadingNext: false,
            loadFailed: state.characters.isEmpty,
            toastType: state.characters.isEmpty
                ? CardsFeedToastType.none
                : CardsFeedToastType.error,
          ),
        );
    }
  }

  void _loadNextPageNearEnd(int index) {
    if (state.characters.isEmpty) {
      return;
    }
    if (index >= state.characters.length - _loadMoreThreshold) {
      unawaited(_loadNextPage());
    }
  }

  List<CharacterModel> _newCharacters(
    List<CharacterModel> existingCharacters,
    List<CharacterModel> candidateCharacters,
  ) {
    final existingIds = existingCharacters.map((character) => character.id).toSet();
    return candidateCharacters.where((character) => existingIds.add(character.id)).toList();
  }

  String? _resolveCreateCharacterPromoAfterCharacterId(
    List<CharacterModel> characters, {
    required bool endReached,
  }) {
    if (characters.isEmpty) {
      return null;
    }
    final currentAnchorId = state.createCharacterPromoAfterCharacterId;
    if (currentAnchorId != null) {
      return characters.any((character) => character.id == currentAnchorId)
          ? currentAnchorId
          : null;
    }
    if (characters.length >= _createCharacterPromoCardCount) {
      return characters[_createCharacterPromoCardCount - 1].id;
    }
    return endReached ? characters.last.id : null;
  }

  void _setLikeProcessing(String characterId, {required bool processing}) {
    final likeProcessingIds = Set<String>.from(state.likeProcessingIds);
    if (processing) {
      likeProcessingIds.add(characterId);
    } else {
      likeProcessingIds.remove(characterId);
    }
    safeEmit(state.copyWith(likeProcessingIds: likeProcessingIds));
  }

  void _onCardShown(CharacterModel character) {
    if (!_impressions.add('character:${character.id}')) {
      return;
    }
    _logger.d('[CARDS_FEED] Card shown ${character.id}');
    _analyticsService.trackEvent(CharacterShownEvent(character));
  }
}
