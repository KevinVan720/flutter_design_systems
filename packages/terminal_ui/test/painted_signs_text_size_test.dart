// Signs painted on a canvas are letters: at 200 % text they are as large as the words beside them. They kept their size.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';

/// The heights of the lines [part] is written in, at [scale] of the reader's
/// text: its words and its painted signs.
Future<Set<double>> _lines(
  WidgetTester tester,
  Widget part, {
  required double scale,
}) async {
  await tester.pumpWidget(
    TermApp(
      theme: TermThemeData.light().copyWith(
        bars: TermBarGlyphs.ascii,
        box: TermBoxSet.ascii,
        spinner: TermSpinnerFrames.line,
      ),
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: Center(
          child: SizedBox(
            key: const ValueKey('part'),
            width: 480,
            child: Center(child: part),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  final canvas = _Lines();
  tester
      .renderObject(find.byKey(const ValueKey('part')))
      .paint(TestRecordingPaintingContext(canvas), Offset.zero);
  return canvas.heights;
}

class _Lines extends TestRecordingCanvas {
  final heights = <double>{};

  @override
  void noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #drawParagraph) {
      // Measured now: a painter lets go of its paragraphs. To the pixel, as a
      // line's height is rounded in its face.
      final line = invocation.positionalArguments.first as ui.Paragraph;
      heights.add(line.height.roundToDouble());
    }
    super.noSuchMethod(invocation);
  }
}

void main() {
  setUpAll(loadFaces);
  for (final (name, part) in <(String, Widget)>[
    (
      'the bars of a chart',
      const TermBarChart(
        semanticLabel: 'Tests',
        bars: [('unit', 12), ('widget', 7)],
      ),
    ),
    ('a progress bar', const TermProgressBar(value: 0.4, cols: 12)),
    (
      'a progress bar without a value',
      const TermProgressBar(value: null, cols: 12),
    ),
    ('a spinner', const TermSpinner()),
    ('a frame', const TermPane(title: Text('Build'), child: Text('Ready'))),
  ]) {
    testWidgets('$name in ASCII grows with the text', (tester) async {
      final once = await _lines(tester, part, scale: 1);
      final twice = await _lines(tester, part, scale: 2);
      // Words and signs have one size, and grow together (a bar chart keeps
      // its words from growing past what its columns hold).
      expect(once, hasLength(1));
      expect(twice, hasLength(1));
      expect(twice.single, greaterThan(once.single * 1.25));
    });
  }
}
