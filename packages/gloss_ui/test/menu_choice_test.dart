// A menu of choices: the one in force carries its mark at the end of its row, so
// every row's words begin on one edge, and a screen reader says that it is
// chosen. In a context menu and a menu bar too.
import 'dart:ui' show CheckedState;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

const _names = ['System', 'Light', 'Dark'];
const _target = SizedBox(width: 60, height: 40);

final _items = [
  for (final name in _names)
    GlossMenuItem(
      label: Text(name),
      checked: name == 'Light',
      onPressed: () {},
    ),
];

final _menus = <String, Widget>{
  'menu': GlossMenu(
    items: _items,
    builder: (context, toggle, open) => GestureDetector(
      onTap: toggle,
      behavior: HitTestBehavior.opaque,
      child: _target,
    ),
  ),
  'context menu': GlossContextMenu(
    entries: [
      for (final name in _names)
        RawMenuEntry(label: name, checked: name == 'Light', onPressed: () {}),
    ],
    child: _target,
  ),
  'menu bar': GlossMenuBar(
    menus: [GlossMenuBarMenu(const Text('View'), _items)],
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
        GlossApp(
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
      final colors = GlossTheme.of(tester.element(find.text('Light'))).colors;
      expect(_style(tester, 'Light')?.color, colors.jadeText);
      expect(_style(tester, 'Dark')?.color, colors.text);
      SemanticsNode row(String name) => tester.getSemantics(find.text(name));
      expect(row('Light').flagsCollection.isChecked, CheckedState.isTrue);
      expect(row('Dark').flagsCollection.isChecked, CheckedState.isFalse);
      semantics.dispose();
    });
  }

  testWidgets('the tick stands after the shortcut', (tester) async {
    await tester.pumpWidget(
      const GlossApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 240,
            child: GlossMenuRow(
              label: Text('Show finished'),
              states: {},
              checked: true,
              trailing: Text('F6'),
            ),
          ),
        ),
      ),
    );
    // The row's padding, the tick and the space before it.
    expect(tester.getTopRight(find.text('F6')).dx, 240 - 12 - 16 - 12);
  });
}
