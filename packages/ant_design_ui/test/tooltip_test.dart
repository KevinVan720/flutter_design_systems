// A tooltip shows its words, plain or rich, and says the plain ones.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final (name, tooltip) in const [
    ('a message', AntTooltip(message: 'Change the words', child: Text('Edit'))),
    (
      'a rich message',
      AntTooltip(
        richMessage: Text.rich(TextSpan(text: 'Change the words')),
        child: Text('Edit'),
      ),
    ),
  ]) {
    testWidgets('a tooltip with $name shows it under a pointer', (
      tester,
    ) async {
      await show(tester, tooltip);
      expect(find.text('Change the words'), findsNothing);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Edit')));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('Change the words'), findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text('Change the words'), findsNothing);
      await mouse.removePointer();
    });
  }

  testWidgets('a screen reader says a tooltip that has a message', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const AntTooltip(message: 'Change the words', child: Text('Edit')),
    );
    expect(
      tester.getSemantics(find.text('Edit')),
      isSemantics(tooltip: 'Change the words'),
    );
    semantics.dispose();
  });
}
