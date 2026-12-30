import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCapCenter;

import 'scene.dart';

const _steps = ['Go', 'Delivery address', 'Pay'];

// The circles of a GlassStepProgress and the line between them, with names of very different lengths under them.
void main() {
  SceneBinding.instance;

  Future<void> show(
    WidgetTester t, {
    TextDirection way = TextDirection.ltr,
    bool mac = false,
  }) async {
    await ready(t);
    const steps = GlassStepProgress(steps: _steps, index: 1);
    await t.pumpWidget(
      stage(
        Directionality(
          textDirection: way,
          child: Center(
            child: SizedBox(
              width: 360,
              child: mac ? const GlassSizes.desktop(child: steps) : steps,
            ),
          ),
        ),
        color: const Color(0xFFFFFFFF),
        brightness: Brightness.light,
      ),
    );
    await t.pumpAndSettle();
  }

  // The circle over a step's name.
  Rect circle(WidgetTester t, String name) => t.getRect(
    find
        .descendant(
          of: find
              .ancestor(of: find.text(name), matching: find.byType(Column))
              .first,
          matching: find.byType(Container),
        )
        .first,
  );

  for (final way in TextDirection.values) {
    for (final mac in [false, true]) {
      testWidgets(
        'the line goes from circle to circle, ${way.name}, ${mac ? 'a Mac' : 'a phone'}',
        (t) async {
          await show(t, way: way, mac: mac);
          final seen = await see(t),
              circles = [for (final name in _steps) circle(t, name)]
                ..sort((a, b) => a.left.compareTo(b.left));
          for (var i = 1; i < circles.length; i++) {
            final from = circles[i - 1].right, to = circles[i].left;
            expect(to - from, greaterThan(20));
            for (var x = from + 1; x < to - 1; x += 1) {
              final at = seen.colour(Offset(x, circles[i].center.dy));
              expect(
                at.reduce((a, b) => a < b ? a : b),
                lessThan(250),
                reason: 'the page shows at $x, from $from to $to',
              );
            }
          }
        },
      );
    }
  }

  testWidgets('a number has its middle in its circle', (t) async {
    await show(t);
    for (final number in ['2', '3']) {
      expect(
        find.ancestor(
          of: find.text(number),
          matching: find.byType(RawCapCenter),
        ),
        findsOneWidget,
      );
    }
  });
}
