// What stands round a message: the name over it, the time under it.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

void main() {
  for (final theme in [HyperThemeData.light(), HyperThemeData.dark()]) {
    final c = theme.colors;
    testWidgets('the time is quieter than the name, ${c.brightness.name}', (
      tester,
    ) async {
      await show(
        tester,
        theme: theme,
        HyperChatBubble(
          side: HyperChatSide.incoming,
          text: 'The proofs are on the table.',
          sender: 'Noor Haddad',
          time: DateTime(2026, 11, 18, 17, 10),
          alwaysUse24HourFormat: true,
        ),
      );
      TextStyle of(String words) =>
          tester.renderObject<RenderParagraph>(find.text(words)).text.style!;
      final name = of('Noor Haddad'), time = of('17:10');
      expect(time.color, c.inkMuted);
      expect(name.color, isNot(c.inkMuted));
      expect(time.fontWeight!.value, lessThan(name.fontWeight!.value));
      await clear(tester);
    });
  }
}
