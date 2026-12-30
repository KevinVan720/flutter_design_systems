// A chart of one share marks it all the way round for the keyboard.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

void main() {
  testWidgets('the mark of the keys goes round one share', (tester) async {
    await tester.pumpWidget(
      const CyberdeckApp(
        home: Center(
          child: SizedBox(
            width: 320,
            child: CyberdeckDonutChart(
              semanticLabel: 'S',
              slices: [RawPieSlice(label: 'Photos', value: 40)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_ring(tester), _drawnRound);
  });
}

RenderBox _ring(WidgetTester tester) => tester.renderObject(
  find.byWidgetPredicate(
    (w) =>
        w is CustomPaint && w.painter.runtimeType.toString() == '_DonutPainter',
  ),
);

// An outline as large as the ring. An arc of a whole turn has none.
final _drawnRound = paints
  ..something(
    (method, arguments) =>
        method == #drawPath &&
        (arguments.first as Path).getBounds().shortestSide > 80,
  );
