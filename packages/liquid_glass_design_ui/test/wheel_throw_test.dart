import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// How far a wheel runs on once it is let go of. On iOS 27.2 a gentle flick stops at the row it stands at, and a quicker one runs on as a
// list does.
void main() {
  Future<int> flicked(WidgetTester t, double speed) async {
    await ready(t);
    var at = 0;
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      stage(
        Center(
          child: StatefulBuilder(
            builder: (context, set) => GlassPicker(
              items: [for (var i = 0; i < 60; i++) '$i'],
              value: at,
              onChanged: (i) => set(() => at = i),
            ),
          ),
        ),
      ),
    );
    await t.flingFrom(
      t.getCenter(find.byType(GlassPicker)),
      const Offset(0, -116),
      speed,
    );
    await t.pumpAndSettle();
    return at;
  }

  testWidgets('a gentle flick leaves a wheel at the row it stands at', (
    t,
  ) async {
    expect(await flicked(t, 200), 3);
    expect(await flicked(t, 300), 3);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('a quicker one runs on', (t) async {
    expect(await flicked(t, 340), inInclusiveRange(8, 10));
    expect(await flicked(t, 900), inInclusiveRange(16, 18));
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
}
