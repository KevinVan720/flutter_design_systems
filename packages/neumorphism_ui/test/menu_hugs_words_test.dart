// A menu is as wide as its words: short ones stood in a panel of 280 and more,
// twice as wide as "Delete chat". A width given is kept, and words too long
// for the widest wrap.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadNeumorphicFonts);

  late BuildContext page;
  Future<void> show(WidgetTester tester, {Brightness? brightness}) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      NeumorphicApp(
        brightness: brightness,
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
  }

  Future<Rect> open(
    WidgetTester tester,
    List<NeumorphicMenuItem<int>> items, {
    double? width,
  }) async {
    await tester.pumpWidget(const SizedBox());
    await show(tester);
    showNeumorphicMenu<int>(
      page,
      anchor: const Rect.fromLTWH(340, 100, 40, 40),
      align: RawPopoverAlign.end,
      items: items,
      width: width,
    ).ignore();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return tester.getRect(find.byType(NeumorphicMenu<int>));
  }

  testWidgets('a menu is as wide as its words', (tester) async {
    final short = await open(tester, const [
      NeumorphicMenuItem(0, label: Text('Pause')),
      NeumorphicMenuItem(1, label: Text('Delete chat'), danger: true),
    ]);
    expect(short.width, 180);
    expect(short.right, 380, reason: 'its end stays at its key');

    final longer = await open(tester, const [
      NeumorphicMenuItem(0, label: Text('Move this chat to a project')),
    ]);
    final words = tester.getRect(find.text('Move this chat to a project'));
    expect(longer.width, greaterThan(180));
    expect(longer.right - words.right, lessThan(24), reason: 'no room is left');

    final longest = await open(tester, const [
      NeumorphicMenuItem(
        0,
        label: Text('Move this chat and everything in it to another project'),
      ),
    ]);
    expect(longest.width, lessThanOrEqualTo(320));
    expect(longest.width, greaterThan(280));

    final given = await open(tester, const [
      NeumorphicMenuItem(0, label: Text('Pause')),
    ], width: 240);
    expect(given.width, 240);

    // What can't be measured beforehand keeps the menu's own width.
    final drawn = await open(tester, [
      NeumorphicMenuItem(
        0,
        label: LayoutBuilder(builder: (context, _) => const Text('Pause')),
      ),
    ]);
    expect(drawn.width, greaterThan(280));
  });

  testWidgets('a menu of commands too', (tester) async {
    await tester.pumpWidget(
      NeumorphicApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: NeumorphicContextMenu(
            menuChildren: [
              RawMenuEntry(label: 'Pause', onPressed: () {}),
              const RawMenuEntry.divider(),
              RawMenuEntry(label: 'Delete chat', onPressed: () {}),
            ],
            child: const SizedBox(width: 200, height: 100, child: Text('Chat')),
          ),
        ),
      ),
    );
    await tester.tapAt(
      tester.getCenter(find.text('Chat')),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .getSize(
            find
                .ancestor(
                  of: find.text('Pause'),
                  matching: find.byType(SingleChildScrollView),
                )
                .first,
          )
          .width,
      180,
    );
  });
}
