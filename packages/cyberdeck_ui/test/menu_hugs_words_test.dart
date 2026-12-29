// A menu is as wide as its words: two short ones stood in a panel twice as
// wide as they are. Longer words widen it, up to the width it had.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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

  // The panel's: its scrolling rows', to the panel's rim.
  double rows(WidgetTester tester, String words) => tester
      .getSize(
        find
            .ancestor(
              of: find.text(words),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      )
      .width;

  Future<double> menu(WidgetTester tester, List<Widget> labels) async {
    await page(
      tester,
      CyberdeckApp(
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: CyberdeckMenu(
            items: [
              for (final label in labels)
                CyberdeckMenuItem(label: label, onPressed: () {}),
            ],
            anchorBuilder: (context, anchor) => CyberdeckButton(
              onPressed: anchor.toggle,
              child: const Text('More'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(CyberdeckButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return rows(tester, (labels.first as Text).data!);
  }

  const entries = [
    RawMenuEntry(label: 'Pause'),
    RawMenuEntry.divider(),
    RawMenuEntry(label: 'Hide'),
  ];

  testWidgets('a menu is as wide as its words', (tester) async {
    expect(await menu(tester, const [Text('Pause'), Text('Hide')]), 180);

    final longer = await menu(tester, const [Text('Mute the chat')]);
    final words = tester.getSize(find.text('Mute the chat')).width;
    expect(longer, greaterThan(180));
    expect(longer - words, lessThan(40), reason: 'no room is left');

    // What can't be measured beforehand keeps the width a menu may have.
    final drawn = await menu(tester, [
      const Text('Pause'),
      LayoutBuilder(builder: (context, _) => const Text('Hide')),
    ]);
    expect(drawn, greaterThan(280));
  });

  testWidgets('a context menu too', (tester) async {
    await page(
      tester,
      const CyberdeckApp(
        home: CyberdeckContextMenu(
          entries: entries,
          child: SizedBox(width: 200, height: 100, child: Text('Chat')),
        ),
      ),
    );
    await tester.tapAt(
      tester.getCenter(find.text('Chat')),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    expect(rows(tester, 'Pause'), 180);
  });

  testWidgets('a menu bar too', (tester) async {
    await page(
      tester,
      const CyberdeckApp(
        home: Align(
          alignment: AlignmentDirectional.topStart,
          child: CyberdeckMenuBar(
            menus: [RawMenuEntry(label: 'Chat', children: entries)],
          ),
        ),
      ),
    );
    await tester.tap(find.text('CHAT'));
    await tester.pumpAndSettle();
    expect(rows(tester, 'Pause'), 180);
  });

  testWidgets('a split button too', (tester) async {
    await page(
      tester,
      CyberdeckApp(
        home: Center(
          child: CyberdeckSplitButton(
            label: const Text('Send'),
            onPressed: () {},
            menuLabel: 'More ways to send',
            actions: [RawSplitAction(label: 'Later', onPressed: () {})],
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('More ways to send'));
    await tester.pumpAndSettle();
    expect(rows(tester, 'Later'), 180);
  });
}
