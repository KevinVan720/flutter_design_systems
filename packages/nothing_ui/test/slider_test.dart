import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:nothing_ui/src/parts/slider.dart' show NothingValueTrack;

import 'support.dart';

void main() {
  testWidgets('a slider without steps is a thin line with a round knob', (
    tester,
  ) async {
    await show(
      tester,
      NothingSlider(value: 0.5, semanticLabel: 'Volume', onChanged: (_) {}),
    );
    final slider = tester.getRect(find.byType(NothingSlider));
    final line = tester.getRect(
      find.descendant(
        of: find.byType(NothingValueTrack),
        matching: find.byType(CustomPaint),
      ),
    );
    expect((line.height, line.width), (2, slider.width));
    const colors = NothingColors.dark;
    final middle = slider.center;
    expect(await pixel(tester, middle), isSameColorAs(colors.main));
    // The knob is 12 across.
    expect(
      await pixel(tester, middle + const Offset(0, 4)),
      isSameColorAs(colors.main),
    );
    expect(
      await pixel(tester, middle + const Offset(0, 7)),
      isNot(isSameColorAs(colors.main)),
    );
    expect(find.byType(NothingIcon), findsNothing);
  });

  testWidgets('a slider with steps has a minus and a plus that go one step', (
    tester,
  ) async {
    var value = 1.0;
    final ended = <double>[];
    await show(
      tester,
      StatefulBuilder(
        builder: (context, set) => NothingSlider(
          value: value,
          max: 3,
          divisions: 3,
          semanticLabel: 'Text size',
          increaseLabel: 'Larger text',
          onChanged: (next) => set(() => value = next),
          onChangeEnd: ended.add,
        ),
      ),
    );
    final less = find.bySemanticsLabel('Text size −');
    final more = find.bySemanticsLabel('Larger text');
    await tester.tap(more);
    await tester.pump();
    expect(value, 2);
    await tester.tap(more);
    await tester.pump();
    expect(value, 3);
    // There is no step after the last.
    await tester.tap(more);
    await tester.pump();
    expect(value, 3);
    expect(ended, [2, 3]);
    expect(tester.getSemantics(more), isSemantics(isEnabled: false));
    await tester.tap(less);
    await tester.pump();
    expect(value, 2);
  });

  testWidgets('a value between two steps goes to the next on either side', (
    tester,
  ) async {
    final asked = <double>[];
    await show(
      tester,
      NothingSlider(
        value: 1.4,
        max: 3,
        divisions: 3,
        semanticLabel: 'Size',
        onChanged: asked.add,
      ),
    );
    await tester.tap(find.bySemanticsLabel('Size +'));
    await tester.tap(find.bySemanticsLabel('Size −'));
    expect(asked, [2, 1]);
  });

  testWidgets('the keyboard stays with the slider at the last step', (
    tester,
  ) async {
    var value = 2.0;
    await show(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Column(
          children: [
            NothingButton(onPressed: () {}, child: const Text('Before')),
            NothingSlider(
              value: value,
              max: 3,
              divisions: 3,
              semanticLabel: 'Size',
              onChanged: (next) => setState(() => value = next),
            ),
          ],
        ),
      ),
    );
    // Past the button before it, the minus and the slider, to the plus.
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(value, 3);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(value, 2);
  });

  testWidgets('the minus and the plus can be left out', (tester) async {
    await show(
      tester,
      NothingSlider(
        value: 1,
        max: 3,
        divisions: 3,
        stepButtons: false,
        onChanged: (_) {},
      ),
    );
    expect(find.byType(NothingIcon), findsNothing);
  });
}
