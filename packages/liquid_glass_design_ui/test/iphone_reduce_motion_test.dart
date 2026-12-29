import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// An iPhone's Reduce Motion reaches the fields too. Flutter hands it over apart from the setting of Android and the web, which
// MediaQuery.disableAnimations has.
void main() {
  void reduceMotion(WidgetTester t) {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  // How many frames go by until nothing moves any more.
  Future<int> frames(WidgetTester t) async {
    var count = 0;
    while (t.binding.hasScheduledFrame && count < 200) {
      await t.pump(const Duration(milliseconds: 16));
      count++;
    }
    return count;
  }

  for (final (name, field, act)
      in <(String, Widget, Future<void> Function(WidgetTester))>[
        (
          "a composer's send key is there at once",
          GlassComposer(onSend: (_) {}),
          (t) => t.enterText(find.byType(EditableText), 'Harbour'),
        ),
        (
          "a password's eye opens at once",
          const GlassPasswordField(),
          (t) => t.tap(
            find
                .bySemanticsLabel(RegExp('password', caseSensitive: false))
                .last,
          ),
        ),
      ]) {
    testWidgets(name, (t) async {
      await ready(t);
      final handle = t.ensureSemantics();
      final taken = <bool, int>{};
      for (final reduced in const [false, true]) {
        if (reduced) reduceMotion(t);
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          stage(
            Overlay.wrap(
              child: Center(child: SizedBox(width: 320, child: field)),
            ),
          ),
        );
        await t.pumpAndSettle();
        await act(t);
        // The caret blinks as long as a field has the focus.
        FocusManager.instance.primaryFocus?.unfocus();
        taken[reduced] = await frames(t);
      }
      expect(taken[true], lessThan(taken[false]!), reason: '$taken');
      handle.dispose();
    });
  }
}
