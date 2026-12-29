// A menu of choices: the one in force carries a tick at the end of its row, so
// every row's words begin on one edge; the keys start on it, and a screen
// reader says that it is chosen.
import 'dart:ui' show CheckedState;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

void main() {
  testWidgets('the chosen row of a menu', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      PolariscopeApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: PolariscopeMenu(
            entries: [
              for (final name in ['System', 'Light', 'Dark'])
                PolariscopeMenuEntry(
                  label: name,
                  checked: name == 'Light',
                  onPressed: () {},
                ),
            ],
            builder: (context, anchor) => GestureDetector(
              onTap: anchor.toggle,
              behavior: HitTestBehavior.opaque,
              child: const SizedBox(width: 60, height: 40),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(30, 20));
    await tester.pumpAndSettle();
    final edges = {
      for (final name in ['System', 'Light', 'Dark'])
        tester.getTopLeft(find.text(name)).dx,
    };
    expect(edges, hasLength(1));
    SemanticsNode row(String name) => tester.getSemantics(find.text(name));
    expect(row('Light').flagsCollection.isChecked, CheckedState.isTrue);
    expect(row('Dark').flagsCollection.isChecked, CheckedState.isFalse);
    expect(Focus.of(tester.element(find.text('Light'))).hasFocus, isTrue);
    semantics.dispose();
  });
}
