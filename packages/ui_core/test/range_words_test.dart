// rangeWords: a line of a range ends between its two dates, not in one.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// The lines [start] – [end] takes in a field [width] wide.
Future<List<String>> _lines(
  WidgetTester tester,
  String start,
  String end, {
  required double letters,
  required double width,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(letters)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          child: SizedBox(
            width: width,
            child: Builder(
              builder: (context) => Text(
                rangeWords(context, start, end),
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  final words = tester.renderObject<RenderParagraph>(find.byType(RichText));
  final text = words.text.toPlainText();
  final tops = <double, String>{};
  for (var at = 0; at < text.length; at++) {
    final box = words
        .getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + 1),
        )
        .firstOrNull;
    if (box == null) continue;
    tops[box.top] = '${tops[box.top] ?? ''}${text[at]}';
  }
  return [
    for (final line in tops.values)
      line
          .replaceAll(String.fromCharCode(0x2060), '')
          .replaceAll(String.fromCharCode(0xa0), ' ')
          .trim(),
  ];
}

void main() {
  // The test's letters are as wide as they are high.
  testWidgets('with large letters a line ends between two dates', (
    tester,
  ) async {
    for (final (start, end) in [
      ('Nov 23, 2026', 'Dec 18, 2026'),
      ('2026年11月23日', '2026年12月18日'),
      ('2026년 11월 23일', '2026년 12월 18일'),
    ]) {
      expect(await _lines(tester, start, end, letters: 2, width: 420), [
        '$start –',
        end,
      ], reason: start);
    }
  });

  testWidgets('the words are as given at the usual size', (tester) async {
    await _lines(
      tester,
      'Nov 23, 2026',
      'Dec 18, 2026',
      letters: 1,
      width: 400,
    );
    expect(find.text('Nov 23, 2026 – Dec 18, 2026'), findsOneWidget);
  });

  testWidgets('a date wider than the field breaks at its spaces', (
    tester,
  ) async {
    expect(
      await _lines(
        tester,
        'Nov 23, 2026',
        'Dec 18, 2026',
        letters: 3,
        width: 290,
      ),
      ['Nov 23,', '2026 –', 'Dec 18,', '2026'],
    );
  });
}
