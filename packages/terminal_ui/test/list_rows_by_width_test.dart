// A row's width decides its lines, whatever the pointer: a narrow row (a
// phone in a browser) stacks its subtitle under its title; a wide one under a
// finger keeps the subtitle beside it, two lines tall. The words at the end
// take at most half the row.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'faces.dart';
import 'support/plain_page.dart';

Widget _row(RawInput input, double width, {String end = '4m', bool? stacked}) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: termPages,
      home: TermTheme(
        data: TermThemeData.dark(),
        child: Builder(
          builder: (context) => RawTapTargetScope(
            targets: RawTapTargets.of(context).copyWith(input: input),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: TermListTile(
                  title: const Text('Middlemarch'),
                  subtitle: const Text('George Eliot'),
                  trailing: Text(end),
                  stacked: stacked,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  setUpAll(loadFaces);

  testWidgets('a narrow row under a pointer stacks its subtitle', (
    tester,
  ) async {
    await tester.pumpWidget(_row(RawInput.pointer, 390));
    final lh = TermThemeData.dark().grid.lineHeight;
    expect(
      tester.getSize(find.byType(TermListTile)).height,
      closeTo(lh * 2, 0.5),
    );
    expect(
      tester.getTopLeft(find.text('George Eliot')).dy,
      greaterThan(tester.getBottomLeft(find.text('Middlemarch')).dy - 0.5),
    );
  });

  testWidgets('a wide row that says so stacks its subtitle, its end at the '
      'row\'s', (tester) async {
    await tester.pumpWidget(_row(RawInput.pointer, 700, stacked: true));
    final grid = TermThemeData.dark().grid;
    final row = tester.getRect(find.byType(TermListTile));
    expect(row.width, 700);
    expect(row.height, closeTo(grid.lineHeight * 2, .5));
    expect(
      tester.getTopLeft(find.text('George Eliot')).dy,
      greaterThan(tester.getBottomLeft(find.text('Middlemarch')).dy - .5),
    );
    expect(
      row.right - tester.getRect(find.text('4m')).right,
      closeTo(grid.cellWidth, .5),
    );
  });

  testWidgets('a narrow row that says so keeps its subtitle beside', (
    tester,
  ) async {
    await tester.pumpWidget(_row(RawInput.pointer, 390, stacked: false));
    expect(
      tester.getCenter(find.text('George Eliot')).dy,
      closeTo(tester.getCenter(find.text('Middlemarch')).dy, .5),
    );
  });

  testWidgets('a wide row under a finger keeps its subtitle beside', (
    tester,
  ) async {
    await tester.pumpWidget(_row(RawInput.touch, 900));
    final lh = TermThemeData.dark().grid.lineHeight;
    expect(
      tester.getSize(find.byType(TermListTile)).height,
      closeTo(lh * 2, 0.5),
    );
    expect(
      tester.getCenter(find.text('George Eliot')).dy,
      closeTo(tester.getCenter(find.text('Middlemarch')).dy, 0.5),
    );
    expect(
      tester.getTopLeft(find.text('George Eliot')).dx,
      greaterThan(tester.getTopRight(find.text('Middlemarch')).dx),
    );
  });

  testWidgets('a wide row under a pointer is one line', (tester) async {
    await tester.pumpWidget(_row(RawInput.pointer, 900));
    final lh = TermThemeData.dark().grid.lineHeight;
    expect(tester.getSize(find.byType(TermListTile)).height, closeTo(lh, 0.5));
  });

  testWidgets('the words at the end take at most half the row', (tester) async {
    await tester.pumpWidget(_row(RawInput.pointer, 900, end: 'x' * 200));
    expect(tester.getSize(find.text('x' * 200)).width, lessThanOrEqualTo(450));
    expect(tester.getSize(find.text('Middlemarch')).width, greaterThan(0));
  });
}
