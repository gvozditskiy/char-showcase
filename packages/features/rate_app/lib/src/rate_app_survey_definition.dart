import 'dart:convert';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:survey/survey.dart';

import 'handler/rate_app_negative_feedback_handler.dart';
import 'handler/rate_app_system_rating_handler.dart';
import 'repository/rate_app_repository.dart';
import 'usecase/open_email_composer_use_case.dart';

class RateAppSurveyDefinition implements SurveyDefinition {
  RateAppSurveyDefinition(
    this._bundle,
    this._configSelector,
    this._inAppReview,
    this._repository,
    this._openEmailComposer,
    this._analytics,
    this._logger,
  );

  static const id = 'rate_app';
  static const _configAsset = 'packages/rate_app/assets/feedback_rate_app_localized.json';

  final AssetBundle _bundle;
  final LocalizedConfigSelector _configSelector;
  final InAppReview _inAppReview;
  final RateAppRepository _repository;
  final OpenEmailComposerUseCase _openEmailComposer;
  final AnalyticsService _analytics;
  final Logger _logger;

  @override
  String get surveyId => id;

  @override
  Future<Map<String, dynamic>?> loadConfig() async =>
      _configSelector.selectMap(jsonDecode(await _bundle.loadString(_configAsset)));

  @override
  Map<String, SurveyEventHandler Function(SurveyHandlerContext context)> get eventHandlers => {
    'rate_app_positive': (ctx) =>
        RateAppSystemRatingHandler(_inAppReview, _repository, _analytics, _logger),
    'rate_app_negative_feedback': (ctx) => RateAppNegativeFeedbackHandler(
      _openEmailComposer,
      ctx.answers,
      _repository,
      _analytics,
      _logger,
    ),
  };
}
