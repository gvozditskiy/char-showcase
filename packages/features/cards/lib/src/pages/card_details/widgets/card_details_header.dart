import 'package:characters_api/characters_api.dart';
import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../constants/cards_dimens.dart';
import '../../../widgets/character_feed_avatar.dart';
import '../../../widgets/feed_like_button.dart';

class CardDetailsHeader extends StatelessWidget {
  const CardDetailsHeader({
    required this.character,
    required this.height,
    required this.pageController,
    required this.processing,
    required this.onLike,
    super.key,
  });

  final CharacterModel character;
  final double height;
  final PageController pageController;
  final bool processing;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final images = character.images.where((image) => image.isNotEmpty).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _CardMediaCarousel(images: images, pageController: pageController),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        palette.surfaceTranslucentFixedBlack.withAlphaPercent(0),
                        palette.surfaceTranslucentFixedBlack.withAlphaPercent(55),
                      ],
                      stops: const [CardsDimens.detailsGradientStart, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: context.appStyle.spacing.space5,
                right: context.appStyle.spacing.space5,
                bottom: context.appStyle.spacing.space6,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (images.length > 1)
                      Center(
                        child: ListenableBuilder(
                          listenable: pageController,
                          builder: (context, _) {
                            final page = pageController.hasClients
                                ? (pageController.page ?? 0).round()
                                : 0;
                            return CharDotsIndicator(
                              total: images.length,
                              activeIndex: page.clamp(0, images.length - 1),
                            );
                          },
                        ),
                      ),
                    SizedBox(height: context.appStyle.spacing.space4),
                    Row(
                      children: [
                        CharacterFeedAvatar(character: character),
                        SizedBox(width: context.appStyle.spacing.space3),
                        Expanded(
                          child: Text(
                            character.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.appStyle.text.h5.copyWith(
                              color: palette.textOnSurfaceFixedWhite,
                            ),
                          ),
                        ),
                        const SizedBox(width: CardsDimens.contentBlockGap),
                        FeedLikeButton(
                          liked: character.hasFeedLike,
                          processing: processing,
                          onTap: onLike,
                          semanticsIdentifier: 'card_details_like_button',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CardMediaCarousel extends StatelessWidget {
  const _CardMediaCarousel({required this.images, required this.pageController});

  final List<String> images;
  final PageController pageController;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return const CharBackground();
    }
    return PageView.builder(
      controller: pageController,
      itemCount: images.length,
      itemBuilder: (context, index) =>
          Image.asset(images[index], fit: BoxFit.cover, alignment: Alignment.topCenter),
    );
  }
}
