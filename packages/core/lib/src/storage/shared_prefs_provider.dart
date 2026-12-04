abstract interface class SharedPreferencesProvider {
  /// Loads the stored preferences. Must complete once, by the app launcher, before any other
  /// member is used.
  Future<void> init();

  String? getString(String key);
  Future<bool> setString(String key, String value);

  bool? getBool(String key);
  Future<bool> setBool(String key, {required bool value});
}
