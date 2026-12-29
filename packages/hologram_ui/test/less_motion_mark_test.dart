// With less motion a tick and a radio's point are there with the choice. They
// were drawn over the whole time of the move, so a pressed box stood empty for a
// while.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadSora);

  Widget choices({required bool chosen}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      HologramCheckbox(value: chosen, onChanged: (_) {}, semanticLabel: 'Post'),
      HologramRadioGroup<int>(
        options: const [
          HologramRadioOption(value: 1, label: 'By day'),
          HologramRadioOption(value: 2, label: 'By week'),
        ],
        groupValue: chosen ? 1 : null,
        onChanged: (_) {},
      ),
    ],
  );

  /// How far the tick is drawn, and how large the first radio's point is.
  (double, double) marks(WidgetTester tester) {
    final tick = tester.widget<CustomPaint>(
      find
          .descendant(
            of: find.descendant(
              of: find.byType(HologramCheckIndicator),
              matching: find.byType(TweenAnimationBuilder<double>),
            ),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    final point = tester.widget<ScaleTransition>(
      find
          .descendant(
            of: find.byType(HologramRadioGroup<int>),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    // The painter is the file's own; its share of the way is what is asked.
    return ((tick.painter! as dynamic).t as double, point.scale.value);
  }

  testWidgets('at once with less motion', (tester) async {
    await pumpHost(tester, choices(chosen: false), reduce: true);
    expect(marks(tester), (0, 0));
    await tester.pumpWidget(host(choices(chosen: true), reduce: true));
    await tester.pump(const Duration(milliseconds: 1));
    expect(marks(tester), (1, 1));
    await tester.pumpAndSettle();
  });

  testWidgets('drawn with motion', (tester) async {
    await pumpHost(tester, choices(chosen: false));
    await tester.pumpWidget(host(choices(chosen: true)));
    await tester.pump(const Duration(milliseconds: 30));
    final (tick, point) = marks(tester);
    expect(tick, inExclusiveRange(0, 1));
    expect(point, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(marks(tester), (1, 1));
  });
}
