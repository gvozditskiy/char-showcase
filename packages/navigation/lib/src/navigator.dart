import 'path_info.dart';

/// Navigation entry point for features and cubits.
abstract interface class AppNavigator {
  /// Location of the current route.
  String get currentPath;

  /// Name of the current route.
  String get currentPathName;

  /// Replaces the whole stack with the route [info].
  void goNamed(
    PathInfo info, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
  });

  /// Pushes the route [info] on top of the stack. Skipped when that route is already on top.
  void push(
    PathInfo info, {
    Map<String, String> params = const <String, String>{},
    Map<String, dynamic> queryParams = const <String, dynamic>{},
  });

  /// Pops the top route.
  void goBack();

  /// Whether the route [info] is anywhere in the stack, not only on top.
  bool contains(PathInfo info);
}
