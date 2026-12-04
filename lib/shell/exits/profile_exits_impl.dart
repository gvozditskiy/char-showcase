import 'package:profile/profile.dart';
import 'package:rate_app/rate_app.dart';

class ProfileExitsImpl implements ProfileExits {
  const ProfileExitsImpl(this._rateApp);

  final RateAppInputs _rateApp;

  @override
  void rateAppRequested() => _rateApp.showRatePrompt();
}
