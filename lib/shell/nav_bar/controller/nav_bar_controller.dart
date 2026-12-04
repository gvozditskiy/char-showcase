import 'package:core/core.dart';
import 'package:cyoc/cyoc.dart';
import 'package:navigation/navigation.dart';

import '../model/event/cyoc_button_tapped_event.dart';
import '../model/event/nav_bar_tab_open_event.dart';
import '../model/nav_bar_item.dart';

class NavBarController {
  NavBarController(this._navigator, this._analyticsService, this._logger);

  final AppNavigator _navigator;
  final AnalyticsService _analyticsService;
  final Logger _logger;

  void onOpened() {
    _analyticsService.trackEvent(const FeedOpenedEvent());
  }

  void onItemSelected(NavBarItem item) {
    _logger.d('[NavBarController] : item selected: $item');
    switch (item) {
      case NavBarItem.cards:
        _analyticsService.trackEvent(const FeedOpenedEvent());
      case NavBarItem.cyoc:
        _analyticsService.trackEvent(const CyocButtonTappedEvent());
        CyocFeature.openCreateCharacter(_navigator, CyocNavigationSource.navBar);
      case NavBarItem.settings:
        break;
    }
  }
}
