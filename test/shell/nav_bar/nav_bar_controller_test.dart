import 'package:cards/cards.dart';
import 'package:char/shell/nav_bar/controller/nav_bar_controller.dart';
import 'package:char/shell/nav_bar/model/event/cyoc_button_tapped_event.dart';
import 'package:char/shell/nav_bar/model/event/nav_bar_tab_open_event.dart';
import 'package:char/shell/nav_bar/model/nav_bar_item.dart';
import 'package:core/core.dart';
import 'package:cyoc/cyoc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockLogger extends Mock implements Logger {}

void main() {
  late _MockAppNavigator navigator;
  late _MockAnalyticsService analytics;
  late NavBarController controller;

  setUpAll(() {
    registerFallbackValue(CardsPath.cardsMain);
    registerFallbackValue(const FeedOpenedEvent());
  });

  setUp(() {
    navigator = _MockAppNavigator();
    analytics = _MockAnalyticsService();
    controller = NavBarController(navigator, analytics, _MockLogger());
  });

  test('onOpened tracks the feed opening once', () {
    controller.onOpened();

    verify(() => analytics.trackEvent(any(that: isA<FeedOpenedEvent>()))).called(1);
    verifyNoMoreInteractions(analytics);
  });

  test('selecting the create item tracks the tap and opens the creation flow', () {
    controller.onItemSelected(NavBarItem.cyoc);

    verify(() => analytics.trackEvent(any(that: isA<CyocButtonTappedEvent>()))).called(1);
    verify(
      () => navigator.push(
        any(),
        queryParams: {'cyocSourceParam': CyocNavigationSource.navBar.analyticsName},
      ),
    ).called(1);
  });

  test('selecting tab items never navigates', () {
    controller
      ..onItemSelected(NavBarItem.cards)
      ..onItemSelected(NavBarItem.settings);

    verifyZeroInteractions(navigator);
  });
}
