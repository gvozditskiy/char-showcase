import 'package:cards/cards.dart';
import 'package:cyoc/cyoc.dart';
import 'package:navigation/navigation.dart';

class CyocExitsImpl implements CyocExits {
  const CyocExitsImpl(this._navigator);

  final AppNavigator _navigator;

  @override
  void characterCreated(String characterId) => CardsFeature.openFeature(_navigator);
}
