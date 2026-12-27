import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final own in [true, false]) {
    testWidgets('what is sent leaves the field, '
        '${own ? 'which keeps its own text' : 'with a controller too'}', (
      tester,
    ) async {
      final text = TextEditingController();
      addTearDown(text.dispose);
      final sent = <String>[];
      await show(
        tester,
        AntSender(
          controller: own ? null : text,
          sendLabel: 'Send',
          onSubmitted: sent.add,
        ),
      );
      EditableText field() => tester.widget(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'On the map now');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(sent, ['On the map now']);
      expect(field().controller.text, isEmpty);
      expect(field().focusNode.hasFocus, isTrue);

      await tester.enterText(find.byType(EditableText), 'And in print');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Send'));
      await tester.pump();
      expect(sent.last, 'And in print');
      expect(field().controller.text, isEmpty);

      // Nothing is sent of nothing.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(sent, hasLength(2));
    });
  }
}
