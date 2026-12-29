// A menu is as wide as its words: two short ones stood in a panel twice as
// wide as they are. Longer words widen it, up to the width it had.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  Future<void> page(WidgetTester tester, Widget app) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  Future<Rect> show(
    WidgetTester tester,
    List<LedgerMenuItem<int>> items, {
    int? value,
    Widget? head,
  }) async {
    await page(
      tester,
      LedgerApp(
        currency: 'USD',
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: LedgerMenu<int>(
            items: items,
            value: value,
            head: head,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    return tester.getRect(find.byType(LedgerMenu<int>));
  }

  const pause = [
    LedgerMenuItem(value: 0, label: 'Pause'),
    LedgerMenuItem(value: 1, label: 'Hide'),
  ];

  testWidgets('a menu is as wide as its words', (tester) async {
    expect((await show(tester, pause)).width, 180);

    final longer = await show(tester, const [
      LedgerMenuItem(value: 0, label: 'Mute the chat'),
    ]);
    final words = tester.getRect(find.text('Mute the chat'));
    expect(longer.width, inExclusiveRange(180, 300));
    expect(longer.right - words.right, lessThan(20), reason: 'no room is left');

    final longest = await show(tester, const [
      LedgerMenuItem(
        value: 0,
        label: 'Move this chat and everything in it to another project',
      ),
    ]);
    expect(longest.width, 300);
  });

  testWidgets('a menu with figures or a head keeps its width', (tester) async {
    final figures = await show(tester, const [
      LedgerMenuItem(value: 0, label: 'October', amount: 2486.12),
    ]);
    expect(figures.width, 300);
    final head = await show(tester, pause, head: const Text('Chat'));
    expect(head.width, 300);
  });
}
