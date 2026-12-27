import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a slider is a thin line, green up to a white knob', (
    tester,
  ) async {
    final theme = WeThemeData.light();
    await show(
      tester,
      WeSlider(value: 0.5, semanticLabel: 'Volume', onChanged: (_) {}),
      theme: theme,
    );
    final slider = tester.getRect(find.byType(WeSlider));
    final middle = slider.center;
    // The knob is 28 across, the line 2 high.
    expect(await pixel(tester, middle), isSameColorAs(const Color(0xFFFFFFFF)));
    expect(
      await pixel(tester, middle + const Offset(12, 0)),
      isSameColorAs(const Color(0xFFFFFFFF)),
    );
    expect(
      await pixel(tester, middle - const Offset(40, 0)),
      isSameColorAs(theme.colors.accent),
    );
    expect(
      await pixel(tester, middle + const Offset(40, 0)),
      isNot(isSameColorAs(theme.colors.accent)),
    );
    expect(
      await pixel(tester, middle - const Offset(40, 3)),
      isSameColorAs(const Color(0x00000000)),
    );
  });

  testWidgets('a press on the line takes the knob there', (tester) async {
    final asked = <double>[];
    await show(
      tester,
      WeSlider(value: 0.5, semanticLabel: 'Volume', onChanged: asked.add),
    );
    final slider = tester.getRect(find.byType(WeSlider));
    await tester.tapAt(slider.center + Offset(slider.width / 4, 0));
    expect(asked.last, closeTo(0.77, 0.05));
  });

  testWidgets('the arrow keys go a step, and stop at the last', (tester) async {
    var value = 2.0;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => WeSlider(
          value: value,
          max: 3,
          divisions: 3,
          semanticLabel: 'Size',
          onChanged: (next) => set(() => value = next),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final (key, reached) in [
      (LogicalKeyboardKey.arrowRight, 3.0),
      (LogicalKeyboardKey.arrowRight, 3.0),
      (LogicalKeyboardKey.arrowLeft, 2.0),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(value, reached);
    }
  });
}
