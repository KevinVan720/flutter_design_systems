// A split button's menu of choices: the one in force is marked as in the look's
// other menus, and a screen reader says that it is chosen.
import 'dart:ui' show CheckedState;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';

void main() {
  testWidgets('the chosen action', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      BrutalApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: BrutalSplitButton(
            onPressed: () {},
            actions: [
              for (final name in ['Merge', 'Squash', 'Rebase'])
                BrutalMenuItem(
                  label: Text('$name all'),
                  checked: name == 'Squash',
                  onPressed: () {},
                ),
            ],
            child: const Text('Merge'),
          ),
        ),
      ),
    );
    final button = tester.getRect(find.byType(BrutalSplitButton));
    await tester.tapAt(button.centerRight - const Offset(12, 0));
    await tester.pumpAndSettle();
    final rows = tester.widgetList<BrutalMenuRow>(find.byType(BrutalMenuRow));
    expect([for (final row in rows) row.chosen], [false, true, false]);
    SemanticsNode row(String name) =>
        tester.getSemantics(find.text('$name all'));
    expect(row('Squash').flagsCollection.isChecked, CheckedState.isTrue);
    expect(row('Rebase').flagsCollection.isChecked, CheckedState.isFalse);
    semantics.dispose();
  });
}
