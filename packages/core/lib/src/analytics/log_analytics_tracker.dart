import '../logger/logger.dart';
import 'analytics_event.dart';
import 'analytics_tracker.dart';
import 'tracker.dart';

class LogAnalyticsTracker implements AnalyticsTracker {
  const LogAnalyticsTracker(this._logger);

  final Logger _logger;

  @override
  Tracker get tracker => Tracker.log;

  @override
  void track(AnalyticsEvent event) {
    _logger.d('[LogAnalyticsTracker] : track ${event.name} ${event.params ?? const {}}');
  }
}
