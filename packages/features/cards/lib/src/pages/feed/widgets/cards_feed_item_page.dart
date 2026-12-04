import 'package:characters_api/characters_api.dart';
import 'package:flutter/widgets.dart';

import '../../../bloc/cards_feed/cards_feed_state.dart';
import 'cards_feed_card.dart';
import 'cards_feed_create_character_card.dart';
import 'cards_feed_status_views.dart';

class FeedItemPage extends StatelessWidget {
  const FeedItemPage({
    required this.item,
    required this.likeProcessing,
    required this.onCreateCharacterTap,
    required this.onCharacterTap,
    required this.onLike,
    super.key,
  });

  final CardsFeedItem item;
  final bool likeProcessing;
  final VoidCallback onCreateCharacterTap;
  final ValueChanged<CharacterModel> onCharacterTap;
  final ValueChanged<CharacterModel> onLike;

  @override
  Widget build(BuildContext context) {
    return switch (item) {
      CardsFeedLoadingItem() => const FeedLoadingView(),
      CardsFeedCreateCharacterItem() => FeedCreateCharacterCard(onTap: onCreateCharacterTap),
      CardsFeedCharacterItem(:final character) => FeedCharacterCard(
        character: character,
        likeProcessing: likeProcessing,
        liked: character.hasFeedLike,
        onTap: () => onCharacterTap(character),
        onLike: () => onLike(character),
      ),
    };
  }
}
