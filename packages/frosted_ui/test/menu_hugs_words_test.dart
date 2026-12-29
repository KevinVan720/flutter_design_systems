// A menu is as wide as its words: two short ones stood in a panel twice as
// wide as they are. Longer words widen it, up to the width it had.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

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

  Future<Rect> open(
    WidgetTester tester,
    List<FrostedMenuItem<int>> items, {
    String? title,
  }) async {
    await page(
      tester,
      FrostedApp(
        home: Align(
          alignment: AlignmentDirectional.topEnd,
          child: Builder(
            builder: (context) => FrostedButton(
              onPressed: () =>
                  FrostedMenu.show<int>(context, items: items, title: title),
              child: const Text('More'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(FrostedButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return tester.getRect(find.byType(FrostedMenu<int>));
  }

  testWidgets('a menu is as wide as its words', (tester) async {
    final short = await open(tester, const [
      FrostedMenuItem(0, Text('Pause')),
      FrostedMenuItem(1, Text('Hide')),
    ]);
    expect(short.width, 180);

    final longer = await open(tester, const [
      FrostedMenuItem(0, Text('Mute the chat')),
    ]);
    final words = tester.getRect(find.text('Mute the chat'));
    expect(longer.width, inExclusiveRange(180, 288));
    expect(longer.right - words.right, lessThan(20), reason: 'no room is left');

    final longest = await open(tester, const [
      FrostedMenuItem(
        0,
        Text('Move this chat and everything in it to another project'),
      ),
    ]);
    expect(longest.width, 288);
  });

  testWidgets('a menu with notes or a caption keeps its width', (tester) async {
    final notes = await open(tester, const [
      FrostedMenuItem(0, Text('October'), trailing: Text('24 h')),
    ]);
    expect(notes.width, 288);
    final caption = await open(tester, const [
      FrostedMenuItem(0, Text('October')),
    ], title: 'Months');
    expect(caption.width, 288);
    // What can't be measured beforehand too.
    final drawn = await open(tester, [
      FrostedMenuItem(
        0,
        LayoutBuilder(builder: (context, _) => const Text('Pause')),
      ),
    ]);
    expect(drawn.width, 288);
  });

  // The panel's rows, its inset left out.
  double row(WidgetTester tester, String words) =>
      tester.getSemantics(find.bySemanticsLabel(words)).rect.width;

  testWidgets('a context menu too', (tester) async {
    await page(
      tester,
      FrostedApp(
        home: FrostedContextMenu(
          items: [
            RawMenuEntry(label: 'Pause', onPressed: () {}),
            RawMenuEntry(label: 'Hide', onPressed: () {}),
          ],
          child: const SizedBox(width: 200, height: 100, child: Text('Chat')),
        ),
      ),
    );
    await tester.tapAt(
      tester.getCenter(find.text('Chat')),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    expect(row(tester, 'Pause'), 168);
  });

  testWidgets('a split button too', (tester) async {
    await page(
      tester,
      FrostedApp(
        home: Center(
          child: FrostedSplitButton(
            label: const Text('Send'),
            onPressed: () {},
            menuLabel: 'More ways to send',
            actions: [
              FrostedSplitAction(label: const Text('Later'), onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('More ways to send'));
    await tester.pumpAndSettle();
    expect(row(tester, 'Later'), 168);
  });
}
