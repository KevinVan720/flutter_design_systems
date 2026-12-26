import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

/// Gives [node] the focus and scrolls the least that shows it, whichever way it
/// lies, as ui_core's own callback does since 3.14.0. Written out here because
/// this package is also analyzed on the oldest ui_core it takes.
void _eitherWay(
  FocusNode node, {
  ScrollPositionAlignmentPolicy? alignmentPolicy,
  double? alignment,
  Duration? duration,
  Curve? curve,
}) {
  node.requestFocus();
  for (final policy in const [
    ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    ScrollPositionAlignmentPolicy.keepVisibleAtStart,
  ]) {
    Scrollable.ensureVisible(node.context!, alignmentPolicy: policy);
  }
}

void main() {
  const check = DesignFocusInViewCheck(label: 'Mine');

  Future<DesignReport> read(
    WidgetTester tester, {
    TraversalRequestFocusCallback? callback,
    Widget? middle,
    Widget? beside,
  }) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(400, 600) * 2;
    addTearDown(tester.view.reset);
    Widget button(int i) => TextButton(onPressed: () {}, child: Text('Row $i'));
    await tester.pumpWidget(
      MaterialApp(
        home: FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(requestFocusCallback: callback),
          child: Scaffold(
            body: Row(
              children: [
                ?beside,
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (var i = 1; i <= 15; i++) button(i),
                        ?middle,
                        for (var i = 16; i <= 30; i++) button(i),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return tester.runDesignCheck(check);
  }

  testWidgets("a page with Flutter's own callback is named", (tester) async {
    final report = await read(tester);
    expect(report.label, 'Mine');
    expect(
      report.problems.first,
      'Tab to a button "Row 2" leaves it out of view (0 of its 40 px show)',
    );
    expect(
      report.problems,
      contains(startsWith('Shift and Tab to a button "Row 29" leaves it out')),
    );
  });

  testWidgets('one that scrolls either way passes', (tester) async {
    expect(await read(tester, callback: _eitherWay), hasNoDesignProblems);
  });

  testWidgets('a part whose group does not hand the callback on is named', (
    tester,
  ) async {
    final report = await read(
      tester,
      callback: _eitherWay,
      middle: FocusTraversalGroup(
        child: TextButton(onPressed: () {}, child: const Text('Alone')),
      ),
    );
    expect(report.problems, isNotEmpty);
    expect(report.problems.first, contains('"Row 16" leaves it out of view'));
  });

  testWidgets('a rail beside the page, however many it holds, is named', (
    tester,
  ) async {
    for (final many in [1, 2, 3]) {
      Widget rail({TraversalRequestFocusCallback? callback}) =>
          FocusTraversalGroup(
            policy: ReadingOrderTraversalPolicy(requestFocusCallback: callback),
            child: Column(
              children: [
                for (var i = 1; i <= many; i++)
                  TextButton(onPressed: () {}, child: Text('Place $i')),
              ],
            ),
          );
      final alone = await read(tester, callback: _eitherWay, beside: rail());
      expect(alone.problems.first, contains('leaves it out of view'));
      expect(
        await read(
          tester,
          callback: _eitherWay,
          beside: rail(callback: _eitherWay),
        ),
        hasNoDesignProblems,
      );
    }
  });

  testWidgets('a page that always moves is named', (tester) async {
    final report = await read(
      tester,
      callback: (node, {alignmentPolicy, alignment, duration, curve}) {
        node.requestFocus();
        Scrollable.ensureVisible(node.context!, alignment: 0.5);
      },
    );
    expect(report.problems, contains(endsWith('px, though it was in sight')));
  });

  testWidgets('a page with nothing to scroll says so', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Text('Short')));
    expect(
      (await tester.runDesignCheck(check)).problems.single,
      startsWith('nothing on the screen scrolls'),
    );
  });
}
