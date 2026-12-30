// A chart of one share shows it where lines are ruled.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('one share is a whole ring', (tester) async {
    final theme = SketchThemeData.light();
    await tester.pumpWidget(
      SketchApp(
        theme: theme.copyWith(effects: theme.effects.copyWith(wobble: 0)),
        home: const Center(
          child: SizedBox(
            width: 320,
            child: SketchPieChart(
              semanticLabel: 'S',
              slices: [RawPieSlice(label: 'Photos', value: 40)],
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
        w is CustomPaint && w.painter.runtimeType.toString() == '_PiePainter',
  ),
);

// An outline as large as the ring. An arc of a whole turn has none.
final _drawnRound = paints
  ..something(
    (method, arguments) =>
        method == #drawPath &&
        (arguments.first as Path).getBounds().shortestSide > 80,
  );
