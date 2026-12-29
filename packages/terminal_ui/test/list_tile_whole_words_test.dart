// Linux and the web set the face's advance a hair wider than a cell (9.00006 px
// at 15 px), so the words at a row's end take a hair of the room beside them.
// What fills that room to the last cell stands there whole all the same; one
// letter more is cut.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

// A hair, whatever platform the test runs on (a smaller one is dropped).
const _hair = TextStyle(letterSpacing: 1 / 2048);

const _cell = 9.0;

Future<void> _show(
  WidgetTester tester,
  int cols,
  Widget row, {
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.runAsync(termLoadFonts);
  await tester.pumpWidget(
    TermApp(
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: cols * _cell, child: row),
        ),
      ),
    ),
  );
}

RenderParagraph _drawn(WidgetTester tester, String words) =>
    tester.renderObject(find.text(words, findRichText: true).last);

void main() {
  // 60 cells: a gutter at each side, the title's 25 and one, the end's 2 and
  // one before it. That leaves the facts 29.
  Widget wide(String facts) => TermListTile(
    title: const Text('Field guide'),
    titleCols: 25,
    subtitle: Text(facts),
    trailing: const Text('!2', style: _hair),
  );

  testWidgets('beside the title and the end', (tester) async {
    final whole = 'Fieldwork 478h'.padRight(29, '.');
    await _show(tester, 60, wide(whole));
    expect(_drawn(tester, whole).didExceedMaxLines, isFalse);
    await _show(tester, 60, wide('$whole.'));
    expect(_drawn(tester, '$whole.').didExceedMaxLines, isTrue);
  });

  testWidgets('beside the end of a narrow row', (tester) async {
    final whole = 'Proof the map'.padRight(25, '.');
    const end = Text('!2', style: _hair);
    await _show(tester, 30, TermListTile(title: Text(whole), trailing: end));
    expect(_drawn(tester, whole).didExceedMaxLines, isFalse);
  });

  testWidgets('right to left, words that are cut begin where others do', (
    tester,
  ) async {
    final starts = <double>[];
    for (final facts in ['478h', ''.padRight(40, '4')]) {
      await _show(tester, 60, wide(facts), direction: TextDirection.rtl);
      starts.add(tester.getRect(find.text(facts)).right);
    }
    expect(starts.last, starts.first);
  });
}
