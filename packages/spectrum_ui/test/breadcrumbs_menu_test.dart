// The button that holds the steps left out of a path works over all of itself, up to the row's own edge.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('the menu opens at each end of its button, '
          '${direction.name}, text at $scale', (tester) async {
        final ltr = direction == TextDirection.ltr;
        for (final atStart in [true, false]) {
          await show(
            tester,
            SpectrumBreadcrumbs(
              key: ValueKey(atStart),
              crumbs: [
                for (final step in ['Team', 'Projects', 'Garden', 'Beds'])
                  SpectrumCrumb(label: step, onPressed: () {}),
                const SpectrumCrumb(label: 'Watering'),
              ],
            ),
            direction: direction,
            scale: scale,
            width: 240,
          );
          final row = tester.getRect(find.byType(SpectrumBreadcrumbs));
          final button = tester.getRect(find.byType(SpectrumActionButton));
          expect(
            ltr ? button.left : button.right,
            ltr ? row.left : row.right,
            reason: "the button starts at the row's edge",
          );
          final x = atStart == ltr ? button.left + 2 : button.right - 2;
          await tester.tapAt(Offset(x, button.center.dy));
          await tester.pumpAndSettle();
          expect(find.text('Projects').hitTestable(), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  }
}
