// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => WeApp(home: home),
    tooltip: (message, child) => WeTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        WeTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => WeTooltip(
      message: name,
      child: WeIconButton(
        icon: const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );

  for (final direction in TextDirection.values) {
    testWidgets('beside a button it covers none under it, ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        WeApp(
          home: Directionality(
            textDirection: direction,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: WeTooltip(
                message: 'New',
                side: WeSide.end,
                child: WeIconButton(
                  icon: const SizedBox.square(dimension: 20),
                  semanticLabel: 'New',
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      );
      final button = tester.getRect(find.byType(WeIconButton));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(button.center);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      final words = tester.getRect(find.text('New'));
      expect(words.center.dy, moreOrLessEquals(button.center.dy, epsilon: 1));
      switch (direction) {
        case TextDirection.ltr:
          expect(words.left, greaterThan(button.right));
        case TextDirection.rtl:
          expect(words.right, lessThan(button.left));
      }
    });
  }
}
