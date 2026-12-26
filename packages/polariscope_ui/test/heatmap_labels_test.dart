// The names over a heatmap's columns never run into each other: where a column is narrower than its name, every second
// or third is named.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

final _hours = [
  for (var h = 7; h < 18; h++) '${h.toString().padLeft(2, '0')}:00',
];

/// Notes where the words of a heatmap's columns are drawn, as they are drawn: the painter gives each paragraph back
/// after it.
class _Words extends TestRecordingCanvas {
  final rects = <Rect>[];

  @override
  void noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #drawParagraph) {
      final words = invocation.positionalArguments[0] as ui.Paragraph;
      final at = invocation.positionalArguments[1] as Offset;
      rects.add(at & Size(words.longestLine, words.height));
    }
    super.noSuchMethod(invocation);
  }
}

void main() {
  for (final rtl in [false, true]) {
    for (final width in [300.0, 354.0, 480.0, 700.0]) {
      testWidgets('at $width${rtl ? ', right to left' : ''}', (tester) async {
        tester.view
          ..physicalSize = const Size(900, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          host(
            Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Center(
                child: SizedBox(
                  width: width,
                  child: PolariscopeHeatmap(
                    semanticLabel: 'Hours worked',
                    values: [
                      for (var day = 0; day < 5; day++)
                        [for (var h = 0; h < _hours.length; h++) h * 5.0],
                    ],
                    rowLabels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
                    columnLabels: _hours,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final paint = find.descendant(
          of: find.byType(PolariscopeHeatmap),
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Cells',
          ),
        );
        final canvas = _Words();
        tester
            .widget<CustomPaint>(paint)
            .painter!
            .paint(canvas, tester.getSize(paint));
        final top = canvas.rects
            .map((r) => r.top)
            .reduce((a, b) => a < b ? a : b);
        final names = [
          for (final r in canvas.rects)
            if (r.top < top + 1) r,
        ]..sort((a, b) => a.left.compareTo(b.left));
        expect(names.length, greaterThan(1));
        for (var i = 1; i < names.length; i++) {
          expect(names[i].left - names[i - 1].right, greaterThan(3));
        }
      });
    }
  }
}
