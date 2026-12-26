// Five places of one kind: `raised: false` leaves the green disc out, and the
// middle place stands like its neighbours in every bar.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/plain_page.dart';

const _places = [
  LedgerNavItem(Icon(LucideIcons.house), 'Today'),
  LedgerNavItem(Icon(LucideIcons.listTodo), 'Tasks'),
  LedgerNavItem(Icon(LucideIcons.calendar), 'Plan'),
  LedgerNavItem(Icon(LucideIcons.users), 'People'),
  LedgerNavItem(Icon(LucideIcons.settings), 'Settings'),
];

Future<List<Offset>> _icons(
  WidgetTester tester,
  double width, {
  required bool raised,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 800);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      key: UniqueKey(),
      color: const Color(0xFF000000),
      pageRouteBuilder: ledgerPages,
      builder: (context, page) => LedgerHost(
        currency: 'USD',
        brightness: Brightness.light,
        child: page!,
      ),
      home: LedgerAppShell(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        raised: raised,
        body: const SizedBox.expand(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return [
    for (final place in _places)
      tester.getCenter(find.byIcon((place.icon as Icon).icon!)),
  ];
}

void main() {
  setUpAll(ledgerLoadFonts);

  testWidgets('the tab bar draws five tabs in one row', (tester) async {
    final disc = await _icons(tester, 390, raised: true);
    expect(disc[2].dy, lessThan(disc[1].dy - 4));
    final plain = await _icons(tester, 390, raised: false);
    for (final icon in plain) {
      expect(icon.dy, moreOrLessEquals(plain[0].dy, epsilon: 0.01));
    }
  });

  for (final (name, width) in [('rail', 800.0), ('side bar', 1300.0)]) {
    testWidgets('the $name lists five places in their order', (tester) async {
      final action = await _icons(tester, width, raised: true);
      expect(action[2].dy, lessThan(action[0].dy));
      final plain = await _icons(tester, width, raised: false);
      for (var i = 1; i < plain.length; i++) {
        expect(plain[i].dy, greaterThan(plain[i - 1].dy));
        expect(plain[i].dx, moreOrLessEquals(plain[0].dx, epsilon: 0.01));
      }
    });
  }
}
