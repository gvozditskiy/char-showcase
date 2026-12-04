import 'package:core/core.dart';

import '../model/character.dart';
import '../model/character_error.dart';
import '../model/character_feed_model.dart';

abstract interface class CharacterRepository {
  /// Returns one page of the feed. [limit] must be greater than 0. [cursor] is
  /// opaque: pass null for the first page and [CharacterFeedModel.nextCursor] for
  /// the next one. Created characters appear on the first page only.
  /// Returns [CharacterError.failed] when the data cannot be loaded. Never throws.
  Future<Result<CharacterFeedModel, CharacterError>> fetchCharacterFeed({
    required int limit,
    String? cursor,
  });

  /// Returns [CharacterError.notFound] for an unknown id and
  /// [CharacterError.failed] when the data cannot be loaded. Never throws.
  Future<Result<void, CharacterError>> likeFeedCharacter(String characterId);

  /// Same errors as [likeFeedCharacter].
  Future<Result<void, CharacterError>> unlikeFeedCharacter(String characterId);

  /// Emits the current list of characters on subscribe, then a new list after
  /// every like, unlike and create. Consecutive equal lists are not emitted.
  Stream<List<CharacterModel>> watchCharacters();

  /// Emits the current character on subscribe, then a new value after every
  /// like, unlike and create that changes it. Consecutive equal values are not
  /// emitted. Emits null for an unknown id.
  Stream<CharacterModel?> watchCharacter(String characterId);

  /// Returns the id of the created character, or [CharacterError.failed].
  /// The new character reaches everyone through [watchCharacters]. Never throws.
  Future<Result<String, CharacterError>> createCharacterFromGeneration(CharacterModel character);
}
