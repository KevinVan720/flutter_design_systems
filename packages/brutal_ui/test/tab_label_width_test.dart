import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// How far [files] stands behind [tasks] in a bar whose tabs hug their words.
Future<double> _roomOf(WidgetTester tester, Text tasks) async {
  await tester.pumpWidget(
    BrutalApp(
      theme: BrutalThemeData.light(),
      home: Align(
        alignment: Alignment.topLeft,
        child: BrutalTabBar(
          expand: false,
          selectedIndex: 0,
          onTap: (_) {},
          tabs: [tasks, const Text('Files')],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.getTopLeft(find.text('Files')).dx;
}

void main() {
  testWidgets('a tab is as wide as the words it shows, whatever is heard', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(900, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final plain = await _roomOf(tester, const Text('Tasks 2'));
    final named = await _roomOf(
      tester,
      const Text.rich(
        TextSpan(
          text: 'Tasks 2',
          semanticsLabel: 'Tasks, two of them not yet read by anybody',
        ),
      ),
    );
    expect(named, plain);
  });
}
