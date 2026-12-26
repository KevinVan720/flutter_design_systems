// The grey behind a chosen line and in a field with the focus is drawn by a
// composed filter. Flutter 3.50 on the web drops a colour filter that stands
// alone in a BackdropFilter once the browser cleans up its memory, and the grey
// went with it.
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(FrostedApp(home: Center(child: child)));
    await tester.pumpAndSettle();
  }

  // The grey is there, and no backdrop filter on the screen is a colour filter
  // on its own.
  void composed(WidgetTester tester) {
    expect(
      find.descendant(
        of: find.byType(FrostedClearPatch),
        matching: find.byType(BackdropFilter),
      ),
      findsWidgets,
    );
    for (final backdrop in tester.widgetList<BackdropFilter>(
      find.byType(BackdropFilter),
    )) {
      expect(backdrop.filter, isNot(isA<ui.ColorFilter>()));
    }
  }

  testWidgets('a field with the focus', (tester) async {
    await show(tester, const FrostedTextField(labelText: 'Name'));
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    composed(tester);
  });

  testWidgets('the chosen line of a menu', (tester) async {
    await show(
      tester,
      Builder(
        builder: (anchor) => FrostedButton(
          onPressed: () => FrostedMenu.show<String>(
            anchor,
            items: const [
              FrostedMenuItem('Name', Text('Name')),
              FrostedMenuItem('Date', Text('Date')),
            ],
          ),
          child: const Text('Sort'),
        ),
      ),
    );
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    composed(tester);
  });

  testWidgets('the chosen line of a select', (tester) async {
    await show(
      tester,
      FrostedSelect<String>(
        labelText: 'Paper',
        value: 'A4',
        options: const [
          FrostedSelectOption('A4', Text('A4')),
          FrostedSelectOption('A5', Text('A5')),
        ],
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('A4'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    composed(tester);
  });

  testWidgets('the chosen line of the command palette', (tester) async {
    await show(
      tester,
      Builder(
        builder: (context) => FrostedButton(
          onPressed: () => FrostedCommand.show(
            context,
            commands: [
              RawCommand(label: 'Review note', onPressed: () {}),
              RawCommand(label: 'Reset note', onPressed: () {}),
            ],
          ),
          child: const Text('Commands'),
        ),
      ),
    );
    await tester.tap(find.text('Commands'));
    await tester.pumpAndSettle();
    composed(tester);
  });
}
