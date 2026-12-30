// The gauge's status colours are as light in dark mode as a progress bar's: the deep ones are lost on a dark track.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The colours [finder]'s part paints with.
Set<int> _painted(WidgetTester tester, Finder finder) {
  final canvas = TestRecordingCanvas();
  tester
      .renderObject(finder)
      .paint(TestRecordingPaintingContext(canvas), Offset.zero);
  return {
    for (final call in canvas.invocations)
      for (final argument in call.invocation.positionalArguments)
        if (argument is Paint) argument.color.toARGB32(),
  };
}

void main() {
  for (final (reading, tone) in [
    (0.3, Fluent2Tone.success),
    (0.95, Fluent2Tone.danger),
  ]) {
    testWidgets(
      'in dark mode a gauge shows ${tone.name} in the lighter colour',
      (tester) async {
        await tester.pumpWidget(
          Fluent2App(
            brightness: Brightness.dark,
            home: Center(
              child: Fluent2Gauge(
                value: reading,
                low: 0.5,
                high: 0.8,
                optimum: 0.2,
                semanticLabel: 'Load',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final gauge = find.byType(Fluent2Gauge);
        final theme = tester.element(gauge).fluent2Theme;
        expect(
          _painted(tester, gauge),
          contains(theme.tone(tone).foreground.toARGB32()),
        );
      },
    );
  }
}
