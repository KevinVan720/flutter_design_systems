// A sign before a menu item's words: in the menu, the menu bar, and in the
// place of a destructive item's cross.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart' show RawMenuEntry;
import 'package:terminal_ui/terminal_ui.dart';

import 'support/part_frame.dart';

void main() {
  void before(WidgetTester tester, String sign, String words) {
    final at = tester.getRect(find.text(sign));
    final text = tester.getRect(find.text(words));
    expect(at.right, lessThan(text.left), reason: '$sign, $words');
    expect((at.center.dy - text.center.dy).abs(), lessThan(1));
  }

  testWidgets('a menu item shows its sign before its words', (tester) async {
    await showPart(
      tester,
      TermMenu(
        items: [
          TermMenuItem(
            label: const Text('rerun'),
            leading: const Text('+'),
            onPressed: () {},
          ),
          TermMenuItem(
            label: const Text('delete'),
            leading: const Text('#'),
            isDestructiveAction: true,
            onPressed: () {},
          ),
        ],
        anchorBuilder: (context, anchor) =>
            TermButton(label: const Text('open'), onPressed: anchor.toggle),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    before(tester, '+', 'rerun');
    before(tester, '#', 'delete');
    expect(find.text('✗'), findsNothing);
  });

  testWidgets('a menu bar draws the sign and the widget it is given', (
    tester,
  ) async {
    await showPart(
      tester,
      TermMenuBar(
        menus: [
          RawMenuEntry(
            label: 'Edit',
            children: [
              RawMenuEntry(
                label: 'Copy',
                labelWidget: const Text('copy it'),
                leading: const Text('+'),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    before(tester, '+', 'copy it');
  });
}
