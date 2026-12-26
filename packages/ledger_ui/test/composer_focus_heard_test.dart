// The message field says that it has the focus each time it gains it, not
// only the first.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  for (final kind in LedgerComposerKind.values) {
    testWidgets('${kind.name}: the focus is heard again', (tester) async {
      final semantics = tester.ensureSemantics();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          home: Center(
            child: LedgerComposer(
              kind: kind,
              focusNode: focus,
              hintText: 'Write a reply',
              onVoicePressed: () {},
              onSubmitted: () {},
            ),
          ),
        ),
      );
      Tristate heard() => tester
          .getSemantics(find.byType(EditableText))
          .getSemanticsData()
          .flagsCollection
          .isFocused;
      for (var time = 1; time <= 3; time++) {
        focus.requestFocus();
        await tester.pumpAndSettle();
        expect(heard(), Tristate.isTrue, reason: 'focused, time $time');
        focus.unfocus();
        await tester.pumpAndSettle();
        expect(heard(), Tristate.isFalse, reason: 'left, time $time');
      }
      semantics.dispose();
    });
  }
}
