abstract interface class CompletionHandler {
  Future<void> execute(String surveyId, Map<String, dynamic> answers);
}
