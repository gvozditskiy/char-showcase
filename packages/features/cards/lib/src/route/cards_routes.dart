import 'package:common_ui/common_ui.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:navigation/navigation.dart';

import '../bloc/card_details/card_details_cubit.dart';
import '../bloc/cards_feed/cards_feed_cubit.dart';
import '../di/card_details_component.dart';
import '../di/cards_component.dart';
import '../pages/card_details/card_details_page.dart';
import '../pages/feed/cards_feed_page.dart';
import 'cards_paths.dart';

abstract final class CardsRoutes {
  static const _cardDetailsTransition = TransitionTypeFadeScale(
    beginScale: .94,
    curve: AppCurves.fastInSlowOut,
  );

  static RouteBase featureRoute() => CharShellRoute(
    transitionType: const TransitionTypeNone(),
    screenBuilder: (context, state, child) =>
        FeatureScope(name: CardsComponent.scope, register: CardsComponent.register, child: child),
    routes: [mainCardsRoute()],
  );

  static RouteBase mainCardsRoute() => CharRoute(
    pathInfo: CardsPath.cardsMain,
    screenBuilder: (context, state) => RouteScope<CardsFeedCubit>(
      name: 'cards.feed',
      builder: (context, cubit) => CardsFeedPage(cubit: cubit),
    ),
    routes: [cardDetailsRoute()],
  );

  static RouteBase cardDetailsRoute() => CharRoute(
    pathInfo: CardsPath.cardDetails,
    transitionType: _cardDetailsTransition,
    pageKeyBuilder: (state) => ValueKey('card:${_characterId(state)}'),
    screenBuilder: (context, state) {
      final id = _characterId(state);
      return RouteScope<CardDetailsCubit>(
        name: CardDetailsComponent.scope(id),
        register: CardDetailsComponent.register,
        builder: (context, cubit) => CardDetailsPage(characterId: id, cubit: cubit),
      );
    },
  );

  static String _characterId(GoRouterState state) =>
      state.pathParameters[CardsPath.characterIdParam]!;
}
