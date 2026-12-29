// The words of a menu start at one edge: where one of its entries has an icon,
// the others keep its place. A menu without any icon keeps none, a submenu by
// its own entries.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

const _glyph = IconData(0xe000);

List<RawMenuEntry> _entries({bool icons = true}) => [
  RawMenuEntry(
    label: 'Rename',
    leading: icons ? const Icon(_glyph) : null,
    onPressed: () {},
  ),
  RawMenuEntry(label: 'Pin', onPressed: () {}),
  RawMenuEntry(
    label: 'Share',
    children: [
      RawMenuEntry(label: 'Link', onPressed: () {}),
      RawMenuEntry(label: 'Copy', onPressed: () {}),
    ],
  ),
];

Future<void> _show(
  WidgetTester tester,
  Widget child,
  TextDirection direction,
) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    CyberdeckApp(
      home: Directionality(
        textDirection: direction,
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// Where the words [text] start.
double _start(WidgetTester tester, String text, TextDirection direction) {
  final words = tester.getRect(find.text(text));
  return direction == TextDirection.ltr ? words.left : -words.right;
}

void main() {
  for (final direction in TextDirection.values) {
    double start(WidgetTester tester, String text) =>
        _start(tester, text, direction);

    testWidgets("a context menu's words, ${direction.name}", (tester) async {
      Future<void> open({required bool icons}) async {
        await _show(
          tester,
          CyberdeckContextMenu(
            entries: _entries(icons: icons),
            child: const SizedBox(width: 200, height: 80, child: Text('Chat')),
          ),
          direction,
        );
        await tester.tapAt(
          tester.getCenter(find.text('Chat')),
          buttons: kSecondaryButton,
        );
        await tester.pumpAndSettle();
        expect(start(tester, 'Pin'), start(tester, 'Rename'));
        expect(start(tester, 'Share'), start(tester, 'Rename'));
        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();
        expect(start(tester, 'Copy'), start(tester, 'Link'));
      }

      await open(icons: true);
      await open(icons: false);
    });

    testWidgets("a menu bar's words, ${direction.name}", (tester) async {
      await _show(
        tester,
        CyberdeckMenuBar(
          menus: [RawMenuEntry(label: 'This chat', children: _entries())],
        ),
        direction,
      );
      await tester.tap(
        find.textContaining(RegExp('this chat', caseSensitive: false)),
      );
      await tester.pumpAndSettle();
      expect(start(tester, 'Pin'), start(tester, 'Rename'));
    });

    testWidgets("a menu's words, ${direction.name}", (tester) async {
      await _show(
        tester,
        CyberdeckMenu(
          items: [
            CyberdeckMenuItem(
              label: const Text('Rename'),
              icon: const Icon(_glyph),
              onPressed: () {},
            ),
            CyberdeckMenuItem(label: const Text('Pin'), onPressed: () {}),
          ],
          anchorBuilder: (context, anchor) =>
              GestureDetector(onTap: anchor.toggle, child: const Text('Open')),
        ),
        direction,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(start(tester, 'Pin'), start(tester, 'Rename'));
    });

    testWidgets("a split button's words, ${direction.name}", (tester) async {
      await _show(
        tester,
        CyberdeckSplitButton(
          label: const Text('Save'),
          menuLabel: 'More ways',
          onPressed: () {},
          actions: [
            RawSplitAction(
              label: 'Rename',
              leading: const Icon(_glyph),
              onPressed: () {},
            ),
            RawSplitAction(label: 'Pin', onPressed: () {}),
          ],
        ),
        direction,
      );
      await tester.tap(find.bySemanticsLabel('More ways'));
      await tester.pumpAndSettle();
      expect(find.byIcon(_glyph), findsOneWidget);
      expect(start(tester, 'Pin'), start(tester, 'Rename'));
    });
  }
}
