// A menu of choices: the one in force carries its mark at the end of its row, so
// every row's words begin on one edge, and a screen reader says that it is
// chosen. In a menu bar's menu too.
import 'dart:ui' show CheckedState;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

const _names = ['System', 'Light', 'Dark'];
const _target = SizedBox(width: 60, height: 40);

final _items = [
  for (final name in _names)
    StudioMenuItem(
      label: Text(name),
      checked: name == 'Light',
      onPressed: () {},
    ),
];

final _menus = <String, Widget>{
  'menu': StudioMenu(
    items: _items,
    builder: (context, toggle, open) => GestureDetector(
      onTap: toggle,
      behavior: HitTestBehavior.opaque,
      child: _target,
    ),
  ),
  'menu bar': StudioMenuBar(
    menus: [StudioMenuBarMenu(const Text('View'), _items)],
  ),
};

TextStyle? _style(WidgetTester tester, String name) => tester
    .widget<RichText>(
      find.descendant(of: find.text(name), matching: find.byType(RichText)),
    )
    .text
    .style;

void main() {
  for (final MapEntry(key: name, value: menu) in _menus.entries) {
    testWidgets('the chosen row of a $name', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        StudioApp(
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
      // A lamp at the end of each choice, lit on the one in force.
      final lamps = tester.widgetList<StudioLamp>(find.byType(StudioLamp));
      expect([for (final lamp in lamps) lamp.on], [false, true, false]);
      expect(_style(tester, 'Light')?.fontWeight, FontWeight.w600);
      expect(_style(tester, 'Dark')?.fontWeight, FontWeight.w400);
      SemanticsNode row(String name) => tester.getSemantics(find.text(name));
      expect(row('Light').flagsCollection.isChecked, CheckedState.isTrue);
      expect(row('Dark').flagsCollection.isChecked, CheckedState.isFalse);
      semantics.dispose();
    });
  }
}
