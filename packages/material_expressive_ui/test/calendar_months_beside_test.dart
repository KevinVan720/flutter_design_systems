// Two months stand side by side where there is room, and one under the other on
// a phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  for (final (width, beside) in const [(720.0, true), (360.0, false)]) {
    testWidgets('two months at $width', (tester) async {
      tester.view
        ..physicalSize = const Size(1000, 1200)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ExpressiveApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: ExpressiveCalendar(
                firstDate: DateTime(2025),
                lastDate: DateTime(2027),
                currentDate: DateTime(2026, 11, 18),
                months: 2,
              ),
            ),
          ),
        ),
      );
      final first = tester.getTopLeft(find.text('November 2026'));
      final second = tester.getTopLeft(find.text('December 2026'));
      if (beside) {
        expect(second.dy, first.dy);
        expect(second.dx, first.dx + 7 * 48 + 24);
      } else {
        expect(second.dx, first.dx);
        expect(second.dy, greaterThan(first.dy + 6 * 48));
      }
    });
  }
}
