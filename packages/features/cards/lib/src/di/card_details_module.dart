import 'dart:async';

import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:navigation/navigation.dart';

import '../bloc/card_details/card_details_cubit.dart';
import '../usecase/like_character_use_case.dart';

class CardDetailsModule {
  CardDetailsModule(this._r) {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r.singleton<CardDetailsCubit>(
      (r) => CardDetailsCubit(
        r.get<Logger>(),
        r.get<AppNavigator>(),
        r.get<AnalyticsService>(),
        r.get<CharacterRepository>(),
        r.get<LikeCharacterUseCase>(),
      ),
      dispose: (c) => unawaited(c.close()),
    );
  }
}
