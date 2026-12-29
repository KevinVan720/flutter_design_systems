// A split button's menu of choices: the one in force is marked as in the look's
// other menus, and a screen reader says that it is chosen.
import 'dart:ui' show CheckedState;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  testWidgets('the chosen action', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      StudioApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: StudioSplitKey(
            label: const Text('Merge'),
            onPressed: () {},
            actions: [
              for (final name in ['Merge', 'Squash', 'Rebase'])
                StudioMenuItem(
                  label: Text('$name all'),
                  checked: name == 'Squash',
                  onPressed: () {},
                ),
            ],
          ),
        ),
      ),
    );
    final button = tester.getRect(find.byType(StudioSplitKey));
    await tester.tapAt(button.centerRight - const Offset(12, 0));
    await tester.pumpAndSettle();
    final lamps = tester.widgetList<StudioLamp>(find.byType(StudioLamp));
    expect([for (final lamp in lamps) lamp.on], [false, true, false]);
    SemanticsNode row(String name) =>
        tester.getSemantics(find.text('$name all'));
    expect(row('Squash').flagsCollection.isChecked, CheckedState.isTrue);
    expect(row('Rebase').flagsCollection.isChecked, CheckedState.isFalse);
    semantics.dispose();
  });
}
