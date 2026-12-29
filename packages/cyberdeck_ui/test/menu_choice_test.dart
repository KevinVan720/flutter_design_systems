// A menu of choices: the one in force has a check at the end of its row, so every
// row's words begin on one edge, and a screen reader says that it is chosen.
import 'dart:ui' show CheckedState;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

const _names = ['System', 'Light', 'Dark'];
const _target = SizedBox(width: 60, height: 40);

void main() {
  testWidgets('the chosen row of a menu', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      CyberdeckApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: CyberdeckMenu(
            items: [
              for (final name in _names)
                CyberdeckMenuItem(
                  label: Text(name),
                  checked: name == 'Light',
                  onPressed: () {},
                ),
            ],
            anchorBuilder: (context, anchor) => GestureDetector(
              onTap: anchor.toggle,
              behavior: HitTestBehavior.opaque,
              child: _target,
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(30, 20));
    await tester.pumpAndSettle();
    final edges = {
      for (final name in _names) tester.getTopLeft(find.text(name)).dx,
    };
    expect(edges, hasLength(1));
    // The words of the chosen row leave room for the check.
    double end(String name) => tester
        .getTopRight(
          find
              .ancestor(of: find.text(name), matching: find.byType(Expanded))
              .first,
        )
        .dx;
    expect(end('Light'), lessThan(end('Dark') - 16));
    SemanticsNode row(String name) => tester.getSemantics(find.text(name));
    expect(row('Light').flagsCollection.isChecked, CheckedState.isTrue);
    expect(row('Dark').flagsCollection.isChecked, CheckedState.isFalse);
    semantics.dispose();
  });
}
