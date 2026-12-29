// A menu of choices: the one in force carries its mark in a column of its own, so
// every row's words begin on one edge, and a screen reader says that it is
// chosen. In a context menu and a menu bar too.
import 'dart:ui' show CheckedState;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

const _names = ['System', 'Light', 'Dark'];
const _target = SizedBox(width: 60, height: 40);

final _items = [
  for (final name in _names)
    CarbonMenuItem(label: name, checked: name == 'Light', onPressed: () {}),
];

final _menus = <String, Widget>{
  'menu': CarbonMenu(
    items: _items,
    builder: (context, toggle, open) => GestureDetector(
      onTap: toggle,
      behavior: HitTestBehavior.opaque,
      child: _target,
    ),
  ),
  'context menu': CarbonContextMenu(items: _items, child: _target),
  'menu bar': CarbonMenuBar(
    menus: [CarbonMenuBarMenu(label: 'View', items: _items)],
  ),
};

void main() {
  for (final MapEntry(key: name, value: menu) in _menus.entries) {
    testWidgets('the chosen row of a $name', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        CarbonApp(
          home: Align(alignment: Alignment.topLeft, child: menu),
        ),
      );
      await tester.tapAt(
        name == 'menu bar'
            ? tester.getCenter(find.text('View'))
            : const Offset(30, 20),
        buttons: name == 'context menu' ? kSecondaryButton : kPrimaryButton,
      );
      await tester.pumpAndSettle();
      final edges = {
        for (final name in _names) tester.getTopLeft(find.text(name)).dx,
      };
      expect(edges, hasLength(1));
      // Carbon's own menus keep a column for the checkmark at the start.
      final mark = find.byWidgetPredicate(
        (w) => w is CarbonIcon && w.icon == CarbonIcons.checkmark,
      );
      expect(mark, findsOneWidget);
      expect(
        tester.getCenter(mark).dy,
        closeTo(tester.getCenter(find.text('Light')).dy, 2),
      );
      expect(tester.getTopRight(mark).dx, lessThan(edges.single));
      SemanticsNode row(String name) => tester.getSemantics(find.text(name));
      expect(row('Light').flagsCollection.isChecked, CheckedState.isTrue);
      expect(row('Dark').flagsCollection.isChecked, CheckedState.isFalse);
      semantics.dispose();
    });
  }

  testWidgets('a menu without choices has no column for the mark', (
    tester,
  ) async {
    Future<double> words({required bool choice}) async {
      await tester.pumpWidget(
        CarbonApp(
          key: ValueKey(choice),
          home: Align(
            alignment: Alignment.topLeft,
            child: CarbonMenu(
              items: [
                CarbonMenuItem(label: 'Rename', onPressed: () {}),
                CarbonMenuItem(
                  label: 'Pinned',
                  checked: choice ? false : null,
                  onPressed: () {},
                ),
              ],
              builder: (context, toggle, open) => GestureDetector(
                onTap: toggle,
                behavior: HitTestBehavior.opaque,
                child: _target,
              ),
            ),
          ),
        ),
      );
      await tester.tapAt(const Offset(30, 20));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Pinned')).dx,
        tester.getTopLeft(find.text('Rename')).dx,
      );
      return tester.getTopLeft(find.text('Rename')).dx;
    }

    final plain = await words(choice: false);
    expect(await words(choice: true), plain + 24);
  });
}
