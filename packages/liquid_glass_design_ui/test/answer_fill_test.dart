import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What fills an alert's answers is a fixed step from its glass, darker in the light and lighter in the dark, whatever lies behind the alert.
void main() {
  SceneBinding.instance;
  const phone = Size(400, 600);

  for (final brightness in Brightness.values) {
    final by = brightness == Brightness.light ? -31 : 28;

    testWidgets('an answer stands off from the glass by $by, '
        '${brightness.name}', (t) async {
      await ready(t, size: phone);
      for (final page in const [
        Color(0xFFFFFFFF),
        Color(0xFF000000),
        Color(0xFF808080),
        Color(0xFF6E823C),
      ]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          stage(
            Center(
              child: GlassAlert(
                title: 'Delete walk?',
                actions: [
                  GlassAlertAction(
                    label: 'Cancel',
                    cancel: true,
                    onPressed: () {},
                  ),
                  GlassAlertAction(label: 'Delete', onPressed: () {}),
                ],
              ),
            ),
            color: page,
            brightness: brightness,
            size: phone,
          ),
        );
        await t.pumpAndSettle();
        // The glass halfway between the two answers, and the fill beside it.
        final seen = await see(t),
            left = t.getRect(find.text('Cancel')),
            right = t.getRect(find.text('Delete')),
            middle = (left.center.dx + right.center.dx) / 2,
            glass = seen.colour(Offset(middle, left.center.dy)),
            fill = seen.colour(Offset(middle - 16, left.center.dy)),
            step = [for (var i = 0; i < 3; i++) fill[i] - glass[i]];
        for (final channel in step) {
          expect(channel, closeTo(by, 2), reason: '$page: $step');
        }
      }
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
  }
}
