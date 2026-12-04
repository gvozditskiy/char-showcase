import 'dart:async';

import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:navigation/navigation.dart';

import '../bloc/cards_feed/cards_feed_cubit.dart';
import '../cards_exits.dart';
import '../usecase/like_character_use_case.dart';

class CardsModule {
  CardsModule(this._r) {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r
      ..singleton<LikeCharacterUseCase>(
        (r) => LikeCharacterUseCase(
          r.get<CharacterRepository>(),
          r.get<CardsExits>(),
          r.get<AnalyticsService>(),
        ),
      )
      ..singleton<CardsFeedCubit>(
        (r) => CardsFeedCubit(
          r.get<CharacterRepository>(),
          r.get<CardsExits>(),
          r.get<AppNavigator>(),
          r.get<AnalyticsService>(),
          r.get<Logger>(),
          r.get<LikeCharacterUseCase>(),
        ),
        dispose: (c) => unawaited(c.close()),
      );
  }
}
