import 'package:core/core.dart';

import '../cyoc_character_choice.dart';

abstract final class _CyocEventTrackers {
  static const all = [Tracker.log];
}

class CyocCreationOpenEvent extends AnalyticsEvent {
  CyocCreationOpenEvent(String source)
    : super(
        name: 'Character creation open',
        params: {'source': source},
        trackers: _CyocEventTrackers.all,
      );
}

class CyocCreationStepOpenedEvent extends AnalyticsEvent {
  CyocCreationStepOpenedEvent(String step)
    : super(
        name: 'Character creation step opened',
        params: {'step': step},
        trackers: _CyocEventTrackers.all,
      );
}

class CyocCreationGenerateTappedEvent extends AnalyticsEvent {
  CyocCreationGenerateTappedEvent(CyocCharacterChoice choice)
    : super(
        name: 'Character creation generate tapped',
        params: {
          'gender': choice.gender.analyticsName,
          'age': choice.age,
          'style': choice.style.serverId,
          'ethnicity': ?choice.ethnicity?.serverId,
          'body type': ?choice.bodyType?.serverId,
          'hair style': ?choice.hairStyle?.serverId,
          'hair color': ?choice.hairColor?.serverId,
          'eye color': ?choice.eyeColor?.serverId,
          'facial hair': ?choice.facialHair?.serverId,
          'personality': ?choice.personality?.serverId,
        },
        trackers: _CyocEventTrackers.all,
      );
}

class CyocCreationRegenerateTappedEvent extends AnalyticsEvent {
  CyocCreationRegenerateTappedEvent()
    : super(name: 'Character creation regenerate tapped', trackers: _CyocEventTrackers.all);
}

class CyocCreationAutoSuggestTappedEvent extends AnalyticsEvent {
  CyocCreationAutoSuggestTappedEvent.name() : this._('name');

  CyocCreationAutoSuggestTappedEvent._(String source)
    : super(
        name: 'Character creation auto suggest tapped',
        params: {'source': source},
        trackers: _CyocEventTrackers.all,
      );
}

class CyocCreationAbortTappedEvent extends AnalyticsEvent {
  CyocCreationAbortTappedEvent(String step)
    : super(
        name: 'Character creation Abort button tapped',
        params: {'step': step},
        trackers: _CyocEventTrackers.all,
      );
}

class CyocCreationFailedEvent extends AnalyticsEvent {
  CyocCreationFailedEvent(String reason)
    : super(
        name: 'Character creation failed',
        params: {'reason': reason},
        trackers: _CyocEventTrackers.all,
      );
}
