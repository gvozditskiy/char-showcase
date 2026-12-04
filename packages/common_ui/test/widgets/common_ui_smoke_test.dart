import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppStyle(
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('ThemedButton renders', (tester) async {
    await pump(tester, ThemedButton(text: 'Go', onPressed: () {}));
    expect(tester.takeException(), isNull);
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('ThemedButton renders loading state', (tester) async {
    await pump(tester, const ThemedButton(text: 'Go', isLoading: true));
    expect(tester.takeException(), isNull);
  });

  testWidgets('CharToolbar renders', (tester) async {
    await pump(tester, const CharToolbar(title: 'Title'));
    expect(tester.takeException(), isNull);
    expect(find.text('Title'), findsOneWidget);
  });

  testWidgets('PageScaffold renders', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppStyle(
          child: CharPadding(
            EdgeInsets.zero,
            child: PageScaffold(
              builder: (context, {required keyboardOpened}) => const Text('Body'),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Body'), findsOneWidget);
  });

  testWidgets('CharIconButton renders', (tester) async {
    await pump(tester, const CharIconButton(icon: Icons.add));
    expect(tester.takeException(), isNull);
  });

  testWidgets('CharCloseButton renders', (tester) async {
    await pump(tester, const CharCloseButton());
    expect(tester.takeException(), isNull);
  });

  testWidgets('CharBackButton renders', (tester) async {
    await pump(tester, CharBackButton(onBackClick: () {}));
    expect(tester.takeException(), isNull);
  });

  testWidgets('CharSlider renders', (tester) async {
    await pump(
      tester,
      CharSlider(
        min: 0,
        max: 9,
        value: 3,
        divisions: 10,
        onChanged: (_) {},
        onDragEnd: (_) {},
        onDragStart: () {},
        onDragCancel: () {},
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ToggleSwitch renders', (tester) async {
    await pump(tester, ToggleSwitch(value: true, onChanged: (_) {}));
    expect(tester.takeException(), isNull);
  });

  testWidgets('CheckMark renders', (tester) async {
    await pump(tester, const CheckMark(selected: true));
    expect(tester.takeException(), isNull);
  });

  testWidgets('CharDotsIndicator renders', (tester) async {
    await pump(tester, const CharDotsIndicator(total: 3, activeIndex: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('CharLinearProgressBar renders', (tester) async {
    await pump(tester, const SizedBox(width: 200, child: CharLinearProgressBar(progress: 0.5)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('SurveyFreeInput renders', (tester) async {
    await pump(
      tester,
      SurveyFreeInput(
        focusNode: null,
        textEditingController: TextEditingController(),
        placeholder: 'Type',
        autofocus: false,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('SectionItem renders', (tester) async {
    await pump(tester, const SectionItem('Title', Text('Section')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('CharLoader renders', (tester) async {
    await pump(tester, const CharLoader());
    expect(tester.takeException(), isNull);
  });
}
