import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:we_design_ui/src/parts/select.dart';

import 'support.dart';

const _items = [
  WeSelectItem(value: 'all', label: 'All apps'),
  WeSelectItem(value: 'in', label: 'Installed apps'),
  WeSelectItem(value: 'off', label: 'Off'),
];

Finder _row(String label) => find.widgetWithText(WeMenuRow, label);

void main() {
  testWidgets('a small button opens a menu under its start', (tester) async {
    String? chosen;
    await show(
      tester,
      WeSelect<String>.pill(
        semanticLabel: 'Show',
        items: _items,
        value: 'all',
        onChanged: (next) => chosen = next,
      ),
    );
    final button = find.byType(WeSelect<String>);
    expect(tester.getSize(button).width, lessThan(200));
    await tester.tap(button);
    await tester.pumpAndSettle();
    final menu = tester.getRect(find.byType(WeMenuPanel));
    expect(menu.left, closeTo(tester.getRect(button).left, 0.5));
    expect(tester.getSize(_row('Off')).height, 48);
    expect(tester.getRect(find.text('Installed apps')).left - menu.left, 16);
    await tester.tap(find.text('Installed apps'));
    await tester.pumpAndSettle();
    expect(chosen, 'in');
  });

  testWidgets('the choice made has a green tick at its end', (tester) async {
    await show(
      tester,
      WeSelect<String>(
        labelText: 'Show',
        items: _items,
        value: 'in',
        onChanged: (_) {},
      ),
      width: 600,
    );
    await tester.tap(find.byType(WeSelect<String>));
    await tester.pumpAndSettle();
    final tick = find.descendant(
      of: find.byType(WeMenuRow),
      matching: find.byType(WeIcon),
    );
    expect(tick, findsOne);
    expect(
      find.descendant(of: _row('Installed apps'), matching: tick),
      findsOne,
    );
    final menu = tester.getRect(find.byType(WeMenuPanel));
    expect(menu.right - tester.getRect(tick).right, 16);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('under a finger on a phone the choices come in a sheet', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    String? chosen;
    await show(
      tester,
      WeSelect<String>(
        labelText: 'Show',
        items: _items,
        value: 'in',
        onChanged: (next) => chosen = next,
      ),
      width: 402,
    );
    await tester.tap(find.byType(WeSelect<String>));
    await tester.pumpAndSettle();
    expect(find.byType(WeMenuPanel), findsNothing);
    final last = tester.getRect(_row('Off'));
    expect((last.left, last.width), (0, 402));
    expect(last.bottom, greaterThan(700));
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    expect(chosen, 'off');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets("a menu's ticks stand at the end and its groups are parted by a "
      'grey band', (tester) async {
    await show(
      tester,
      WeMenu(
        entries: [
          WeMenuEntry(label: 'Large', checked: true, onPressed: () {}),
          WeMenuEntry(label: 'Small', checked: false, onPressed: () {}),
          const WeMenuEntry.divider(),
          WeMenuEntry(label: 'Hide', onPressed: () {}),
        ],
        builder: (context, anchor) =>
            WeButton(onPressed: anchor.toggle, child: const Text('Size')),
      ),
    );
    await tester.tap(find.text('Size'));
    await tester.pumpAndSettle();
    final menu = tester.getRect(find.byType(WeMenuPanel));
    final words = [
      for (final name in ['Large', 'Small', 'Hide'])
        tester.getRect(find.text(name)).left - menu.left,
    ];
    expect(words, everyElement(16));
    final band = tester.getRect(find.byType(WeMenuLine));
    expect((band.left, band.right, band.height), (menu.left, menu.right, 8));
  });
}
