import 'package:cards/cards.dart';
import 'package:core/core.dart';
import 'package:cyoc/cyoc.dart';
import 'package:navigation/navigation.dart';
import 'package:profile/profile.dart';
import 'package:rate_app/rate_app.dart';

import '../exits/cards_exits_impl.dart';
import '../exits/cyoc_exits_impl.dart';
import '../exits/profile_exits_impl.dart';

class ExitsModule {
  ExitsModule(Registrar r) : _r = r {
    _setup();
  }

  final Registrar _r;

  void _setup() {
    _r
      ..singleton<CardsExits>((r) => CardsExitsImpl(r.get<AppNavigator>(), r.get<RateAppInputs>()))
      ..singleton<CyocExits>((r) => CyocExitsImpl(r.get<AppNavigator>()))
      ..singleton<ProfileExits>((r) => ProfileExitsImpl(r.get<RateAppInputs>()));
  }
}
