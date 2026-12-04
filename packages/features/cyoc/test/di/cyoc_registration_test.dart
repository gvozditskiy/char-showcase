import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';
import 'package:cyoc/src/bloc/cyoc_creation/cyoc_creation_cubit.dart';
import 'package:cyoc/src/cyoc_exits.dart';
import 'package:cyoc/src/di/cyoc_component.dart';
import 'package:cyoc/src/route/cyoc_navigation_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';

class _MockCharacterRepository extends Mock implements CharacterRepository {}

class _MockCyocExits extends Mock implements CyocExits {}

class _MockAppNavigator extends Mock implements AppNavigator {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockLogger extends Mock implements Logger {}

class _MockLocalizedConfigSelector extends Mock implements LocalizedConfigSelector {}

void main() {
  late DependencyScope root;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    root = DependencyScope.root((r) {
      r
        ..singleton<CharacterRepository>((_) => _MockCharacterRepository())
        ..singleton<CyocExits>((_) => _MockCyocExits())
        ..singleton<AppNavigator>((_) => _MockAppNavigator())
        ..singleton<AnalyticsService>((_) => _MockAnalyticsService())
        ..singleton<Logger>((_) => _MockLogger())
        ..singleton<LocalizedConfigSelector>((_) => _MockLocalizedConfigSelector());
    });
  });

  tearDown(() => root.dispose());

  test('creation container resolves one cubit and closes it on dispose', () async {
    final creation = root.child(
      CyocComponent.scope,
      (r) => CyocComponent.register(r, source: CyocNavigationSource.navBar),
    );
    final cubit = creation.get<CyocCreationCubit>();

    expect(creation.get<CyocCreationCubit>(), same(cubit));
    creation.dispose();
    await pumpEventQueue();
    expect(cubit.isClosed, isTrue);
  });
}
