// The line of a mentions list that Enter takes is marked from the list's first
// frame on, however it was opened and whatever it lists.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

void main() {
  late RawMentionsController text;
  late FocusNode field;
  setUp(() {
    text = RawMentionsController();
    field = FocusNode();
  });
  tearDown(() {
    text.dispose();
    field.dispose();
  });

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      FrostedApp(
        home: Column(
          children: [
            const SizedBox(height: 80),
            FrostedMentions(
              triggers: const [
                RawMentionTrigger(
                  '@',
                  label: 'People',
                  options: [
                    RawMentionOption('Sam Okafor'),
                    RawMentionOption('Priya Nair'),
                    RawMentionOption('Jo Lindqvist'),
                  ],
                ),
              ],
              child: FrostedTextField(
                labelText: 'Comment',
                controller: text,
                focusNode: field,
              ),
            ),
            const SizedBox(height: 240),
            FrostedButton(
              onPressed: () {
                field.requestFocus();
                text.value = const TextEditingValue(
                  text: '@',
                  selection: TextSelection.collapsed(offset: 1),
                );
              },
              child: const Text('Mention'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Only the line of [name] is cleared, and fully.
  void marked(WidgetTester tester, String name) {
    for (final other in ['Sam Okafor', 'Priya Nair', 'Jo Lindqvist']) {
      final line = find.ancestor(
        of: find.text(other),
        matching: find.byType(FrostedCleared),
      );
      if (line.evaluate().isEmpty) continue;
      final patch = tester.widget<FrostedClearPatch>(
        find.descendant(of: line, matching: find.byType(FrostedClearPatch)),
      );
      expect(patch.level, other == name ? 1 : 0, reason: other);
    }
    final line = find.ancestor(
      of: find.text(name),
      matching: find.byType(FrostedCleared),
    );
    final filter = tester.widget<BackdropFilter>(
      find.descendant(of: line, matching: find.byType(BackdropFilter)),
    );
    // One that stands alone is lost on the web while it is still drawn.
    expect(filter.filter, isNot(isA<ui.ColorFilter>()));
  }

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('opened by a button, with a ${kind.name}', (tester) async {
      await open(tester);
      await tester.tap(find.text('Mention'), kind: kind);
      await tester.pump();
      await tester.pump();
      marked(tester, 'Sam Okafor');
      await tester.pumpAndSettle();
      marked(tester, 'Sam Okafor');
    });
  }

  testWidgets('opened by typing, then shorter, longer and moved', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byType(EditableText), '@');
    await tester.pump();
    await tester.pump();
    marked(tester, 'Sam Okafor');
    await tester.enterText(find.byType(EditableText), '@pri');
    await tester.pumpAndSettle();
    marked(tester, 'Priya Nair');
    await tester.enterText(find.byType(EditableText), '@');
    await tester.pumpAndSettle();
    marked(tester, 'Sam Okafor');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    marked(tester, 'Priya Nair');
  });
}
