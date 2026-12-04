import 'dart:async';
import 'dart:math';

import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:navigation/navigation.dart';

import '../bloc/cyoc_creation/cyoc_creation_cubit.dart';
import '../cyoc_exits.dart';
import '../repository/cyoc_suggestions_repository.dart';
import '../route/cyoc_navigation_source.dart';
import '../service/cyoc_assets_service.dart';
import '../service/cyoc_generation_service.dart';
import '../service/fake_cyoc_assets_service.dart';
import '../service/fake_cyoc_generation_service.dart';
import '../usecase/create_character_from_generation_use_case.dart';

class CyocModule {
  CyocModule(this._r, {required this.source}) {
    _setup();
  }

  final Registrar _r;
  final CyocNavigationSource source;

  void _setup() {
    _r
      ..singleton((r) => CreateCharacterFromGenerationUseCase(r.get<CharacterRepository>()))
      ..singleton(
        (r) => CyocSuggestionsRepository(rootBundle, Random(), r.get<LocalizedConfigSelector>()),
      )
      ..singleton<CyocAssetsService>((r) => const FakeCyocAssetsService())
      ..singleton<CyocGenerationService>(
        (r) => FakeCyocGenerationService(r.get<CyocAssetsService>()),
      )
      ..singleton<CyocCreationCubit>(
        (r) => CyocCreationCubit(
          r.get<CyocGenerationService>(),
          r.get<CyocAssetsService>(),
          r.get<CyocSuggestionsRepository>(),
          r.get<CreateCharacterFromGenerationUseCase>(),
          r.get<CyocExits>(),
          r.get<AppNavigator>(),
          r.get<AnalyticsService>(),
          r.get<Logger>(),
          source,
        ),
        dispose: (c) => unawaited(c.close()),
      );
  }
}
