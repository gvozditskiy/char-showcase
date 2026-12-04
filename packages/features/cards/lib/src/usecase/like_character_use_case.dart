import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';

import '../cards_exits.dart';
import '../model/event/card_events.dart';

class LikeCharacterUseCase {
  LikeCharacterUseCase(this._characterRepository, this._exits, this._analyticsService);

  final CharacterRepository _characterRepository;
  final CardsExits _exits;
  final AnalyticsService _analyticsService;

  Future<Result<void, CharacterError>> like(CharacterModel character) async {
    final result = await _characterRepository.likeFeedCharacter(character.id);
    if (result case Ok()) {
      _analyticsService.trackEvent(CharacterLikedEvent(character));
      _exits.characterLiked(character.id);
    }
    return result;
  }

  Future<Result<void, CharacterError>> unlike(CharacterModel character) async {
    final result = await _characterRepository.unlikeFeedCharacter(character.id);
    if (result case Ok()) {
      _analyticsService.trackEvent(CharacterUnlikedEvent(character));
    }
    return result;
  }
}
