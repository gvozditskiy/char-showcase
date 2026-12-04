import 'package:characters_api/characters_api.dart';
import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n.dart';
import '../../bloc/card_details/card_details_cubit.dart';
import '../../bloc/card_details/card_details_state.dart';
import '../../constants/cards_dimens.dart';
import 'widgets/card_details_about_tab.dart';
import 'widgets/card_details_header.dart';

class CardDetailsPage extends StatefulWidget {
  const CardDetailsPage({required this.characterId, required this.cubit, super.key});

  final String characterId;
  final CardDetailsCubit cubit;

  @override
  State<CardDetailsPage> createState() => _CardDetailsPageState();
}

class _CardDetailsPageState extends State<CardDetailsPage> {
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    widget.cubit.onOpened(widget.characterId);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return BlocConsumer<CardDetailsCubit, CardDetailsState>(
      bloc: widget.cubit,
      listenWhen: (previous, current) => previous.toastType != current.toastType,
      listener: (context, state) {
        switch (state.toastType) {
          case CardDetailsToastType.likeError:
            context.showRootToast(strings.cardsLikeErrorToast);
            widget.cubit.onToastShown();
          case CardDetailsToastType.none:
            break;
        }
      },
      builder: (context, state) {
        final character = state.character;
        return ColoredBox(
          color: context.palette.surfaceWhite,
          child: Stack(
            children: [
              if (character != null)
                Positioned.fill(
                  child: _CardDetailsContent(
                    character: character,
                    processing: state.processing,
                    pageController: _pageController,
                    onLike: character.hasFeedLike ? widget.cubit.onUnlike : widget.cubit.onLike,
                  ),
                )
              else if (state.loadingInfo)
                const Center(
                  child: CharLoader(dark: true, dimension: CardsDimens.detailsLoaderDimension),
                )
              else
                _CardDetailsNotFound(
                  title: strings.detailsNotFoundTitle,
                  description: strings.detailsNotFoundDescription,
                ),
              Positioned(
                top: MediaQuery.paddingOf(context).top + context.appStyle.spacing.space2,
                right: context.appStyle.spacing.space4,
                child: CharCloseButton(
                  onTap: widget.cubit.onClose,
                  withBackground: true,
                  semanticsIdentifier: 'card_details_close_button',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CardDetailsContent extends StatelessWidget {
  const _CardDetailsContent({
    required this.character,
    required this.processing,
    required this.pageController,
    required this.onLike,
  });

  final CharacterModel character;
  final bool processing;
  final PageController pageController;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final imageHeight = MediaQuery.sizeOf(context).height * 2 / 3;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        SliverToBoxAdapter(
          child: CardDetailsHeader(
            character: character,
            height: imageHeight,
            pageController: pageController,
            processing: processing,
            onLike: onLike,
          ),
        ),
        SliverToBoxAdapter(
          child: CardDetailsAboutTab(
            character: character,
            bottomInset: context.appStyle.spacing.space10 + bottomPadding,
          ),
        ),
      ],
    );
  }
}

class _CardDetailsNotFound extends StatelessWidget {
  const _CardDetailsNotFound({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.appStyle.spacing.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: context.appStyle.text.h5.copyWith(color: palette.textOnSurfacePrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: CardsDimens.contentBlockGap),
            Text(
              description,
              style: context.appStyle.text.p2.copyWith(color: palette.textOnSurfaceSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
