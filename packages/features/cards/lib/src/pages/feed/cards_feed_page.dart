import 'dart:async';

import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n.dart';
import '../../bloc/cards_feed/cards_feed_cubit.dart';
import '../../bloc/cards_feed/cards_feed_state.dart';
import 'widgets/cards_feed_item_page.dart';
import 'widgets/cards_feed_scaffold.dart';
import 'widgets/cards_feed_status_views.dart';

class CardsFeedPage extends StatefulWidget {
  const CardsFeedPage({required this.cubit, super.key});

  final CardsFeedCubit cubit;

  @override
  State<CardsFeedPage> createState() => _CardsFeedPageState();
}

class _CardsFeedPageState extends State<CardsFeedPage> {
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    unawaited(widget.cubit.onOpened());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CardsFeedCubit, CardsFeedState>(
      bloc: widget.cubit,
      listenWhen: (previous, current) =>
          previous.advanceToCharacterId != current.advanceToCharacterId ||
          previous.toastType != current.toastType,
      listener: (context, state) {
        _handleToast(context, state);
        _handleAdvanceRequest(state);
      },
      builder: (context, state) {
        final strings = context.l10n;
        if (state.initialLoading && state.characters.isEmpty) {
          return const FeedScaffold(children: [FeedLoadingView()]);
        }

        if (state.loadFailed && state.characters.isEmpty) {
          return FeedScaffold(
            children: [
              FeedEmptyView(
                title: strings.cardsFeedErrorTitle,
                description: strings.cardsFeedErrorDescription,
                actionTitle: strings.cardsFeedRetryButtonTitle,
                onRetry: widget.cubit.onRefresh,
              ),
            ],
          );
        }

        if (state.characters.isEmpty) {
          return FeedScaffold(
            children: [
              FeedEmptyView(
                title: strings.cardsFeedEmptyTitle,
                description: strings.cardsFeedEmptyDescription,
                actionTitle: strings.cardsFeedCreateCharacterButton,
                onRetry: widget.cubit.onCreateCharacterPromoTap,
              ),
            ],
          );
        }

        final feedItems = state.feedItems;
        return FeedScaffold(
          children: [
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              onPageChanged: widget.cubit.onPageChanged,
              itemCount: feedItems.length,
              itemBuilder: (context, index) {
                final item = feedItems[index];
                return FeedItemPage(
                  key: _feedPageKey(item),
                  item: item,
                  likeProcessing: switch (item) {
                    CardsFeedCharacterItem(:final character) => state.isLikeProcessing(
                      character.id,
                    ),
                    _ => false,
                  },
                  onCreateCharacterTap: widget.cubit.onCreateCharacterPromoTap,
                  onCharacterTap: widget.cubit.onCharacterTap,
                  onLike: widget.cubit.onLike,
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  ValueKey<String> _feedPageKey(CardsFeedItem item) {
    return switch (item) {
      CardsFeedLoadingItem() => const ValueKey('cards_feed_loading'),
      CardsFeedCreateCharacterItem() => const ValueKey('cards_feed_create_character'),
      CardsFeedCharacterItem(:final character) => ValueKey('cards_feed_character_${character.id}'),
    };
  }

  void _handleToast(BuildContext context, CardsFeedState state) {
    final strings = context.l10n;
    final text = switch (state.toastType) {
      CardsFeedToastType.none => null,
      CardsFeedToastType.error => strings.cardsErrorToast,
      CardsFeedToastType.likeError => strings.cardsLikeErrorToast,
      CardsFeedToastType.characterJoined => strings.cardsCharacterJoinedToast(
        state.toastCharacterName,
      ),
    };
    if (text == null) {
      return;
    }
    context.showRootToast(text);
    widget.cubit.onToastShown();
  }

  void _handleAdvanceRequest(CardsFeedState state) {
    final targetCharacterId = state.advanceToCharacterId;
    if (targetCharacterId == null) {
      return;
    }
    final page = state.feedPageIndexForCharacterId(targetCharacterId);
    if (page != null && _pageController.hasClients) {
      _pageController.jumpToPage(page);
    }
    widget.cubit.onAdvanceHandled();
  }
}
