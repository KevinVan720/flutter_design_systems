// A chart of one share shows it, as a whole ring.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  testWidgets('one share is a whole ring', (tester) async {
    await tester.pumpWidget(
      RetroDesktopApp(
        home: const Center(
          child: SizedBox(
            width: 320,
            child: RetroDesktopPieChart(
              semanticLabel: 'S',
              series: [
                RetroDesktopChartSeries('Photos', [4]),
              ],
              labels: ['Mon'],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_ring(tester), _drawnRound);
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
