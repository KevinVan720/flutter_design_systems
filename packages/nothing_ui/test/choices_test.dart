import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:nothing_ui/src/parts/select.dart';

import 'support.dart';

const _items = [
  NothingSelectItem(value: 'all', label: 'All apps'),
  NothingSelectItem(value: 'in', label: 'Installed apps'),
  NothingSelectItem(value: 'off', label: 'Off'),
];

void main() {
  testWidgets('a pill opens a menu as wide as its longest choice', (
    tester,
  ) async {
    String? chosen;
    await show(
      tester,
      NothingSelect<String>.pill(
        semanticLabel: 'Show',
        items: _items,
        value: 'all',
        onChanged: (next) => chosen = next,
      ),
    );
    final button = find.byType(NothingSelect<String>);
    expect(tester.getSize(button).width, lessThan(200));
    await tester.tap(button);
    await tester.pumpAndSettle();
    final menu = tester.getRect(find.byType(NothingMenuPanel));
    final longest = tester.getRect(find.text('Installed apps'));
    expect(menu.left, tester.getRect(button).left);
    // 8 round the rows, 12 in them.
    expect(longest.left - menu.left, 20);
    expect(menu.right - longest.right, moreOrLessEquals(20, epsilon: 1));
    await tester.tap(find.text('Installed apps'));
    await tester.pumpAndSettle();
    expect(chosen, 'in');
  });

  testWidgets('the choice made has a tick before its words', (tester) async {
    await show(
      tester,
      NothingSelect<String>(
        labelText: 'Show',
        items: _items,
        value: 'in',
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.byType(NothingSelect<String>));
    await tester.pumpAndSettle();
    final menu = tester.getRect(find.byType(NothingMenuPanel));
    // A field's menu is as wide as the field.
    expect(
      menu.width,
      tester.getSize(find.byType(NothingSelect<String>)).width,
    );
    final rows = find.byType(NothingMenuRow);
    final row = find.ancestor(
      of: find.text('Installed apps').last,
      matching: rows,
    );
    final tick = find.descendant(of: row, matching: find.byType(NothingIcon));
    expect(tick, findsOne);
    expect(
      tester.getRect(tick).right,
      lessThan(tester.getRect(find.text('Installed apps').last).left),
    );
    expect(
      find.descendant(of: rows, matching: find.byType(NothingIcon)),
      findsOne,
    );
    // On the list's own ground, as in every list a field opens.
    expect(
      DefaultTextStyle.of(tester.element(find.text('Installed apps').last))
          .style
          .color,
      NothingColors.dark.ink,
    );
  });

  testWidgets('a menu\'s ticks stand before the words, and the line between '
      'its groups stops short of the edges', (tester) async {
    await show(
      tester,
      NothingMenu(
        entries: [
          NothingMenuEntry(label: 'Large', checked: true, onPressed: () {}),
          NothingMenuEntry(label: 'Small', checked: false, onPressed: () {}),
          const NothingMenuEntry.divider(),
          NothingMenuEntry(label: 'Hide', onPressed: () {}),
        ],
        builder: (context, anchor) =>
            NothingButton(onPressed: anchor.toggle, child: const Text('Size')),
      ),
    );
    await tester.tap(find.text('Size'));
    await tester.pumpAndSettle();
    final menu = tester.getRect(find.byType(NothingMenuPanel));
    final words = [
      for (final name in ['Large', 'Small', 'Hide'])
        tester.getRect(find.text(name)).left,
    ];
    expect(words.toSet(), hasLength(1));
    expect(
      tester
          .getRect(
            find.descendant(
              of: find.byType(NothingMenuPanel),
              matching: find.byType(NothingIcon),
            ),
          )
          .right,
      lessThan(words.first),
    );
    final line = tester.getRect(
      find.descendant(
        of: find.byType(NothingMenuLine),
        matching: find.byType(ColoredBox),
      ),
    );
    expect((line.left - menu.left, menu.right - line.right), (4, 4));
  });

  test('in light a menu is as light as a card', () {
    final colors = NothingThemeData.light().colors;
    expect(colors.menu, colors.card);
  });
}
