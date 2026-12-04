import 'package:core/core.dart';

import 'shell/di/main_component.dart';
import 'shell/launch/app_launcher.dart';

void main() {
  final scope = DependencyScope.root(MainComponent.register);
  scope.get<AppLauncher>().run(scope);
}
