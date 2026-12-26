import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  const check = DesignPaletteFieldCheck(queries: ['1', 'zzzz']);

  Future<void> open(
    WidgetTester tester,
    Widget Function(Widget panel) place,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              useSafeArea: false,
              builder: (context) => place(const _Finder()),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('a panel placed by its middle is named, typing and clearing', (
    tester,
  ) async {
    await open(tester, (panel) => Center(child: panel));
    // 20 rows of 20, then 11, then none: half of what goes.
    expect((await tester.runDesignCheck(check)).problems, [
      endsWith('the text field moves 90 px down as "1" is typed'),
      endsWith('the text field moves 200 px down as "zzzz" is typed'),
    ]);
  });

  testWidgets('one that keeps its top passes', (tester) async {
    await open(
      tester,
      (panel) => Align(
        alignment: Alignment.topCenter,
        child: Padding(padding: const EdgeInsets.only(top: 200), child: panel),
      ),
    );
    expect(await tester.runDesignCheck(check), hasNoDesignProblems);
  });

  testWidgets('a screen with no overlay says so', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Text('Short')));
    expect(
      (await tester.runDesignCheck(check)).problems.single,
      'no open overlay holds a text field',
    );
  });
}

class _Finder extends StatefulWidget {
  const _Finder();

  @override
  State<_Finder> createState() => _FinderState();
}

class _FinderState extends State<_Finder> {
  String _typed = '';

  @override
  Widget build(BuildContext context) => Material(
    child: SizedBox(
      width: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(onChanged: (text) => setState(() => _typed = text)),
          for (var i = 0; i < 20; i++)
            if ('Row $i'.contains(_typed))
              SizedBox(height: 20, child: Text('Row $i')),
        ],
      ),
    ),
  );
}
