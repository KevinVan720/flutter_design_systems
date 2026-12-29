// What a menu's entry is given is drawn, in a context menu and in a menu bar's:
// its `leading` before its words and in their colour, its `labelWidget` in
// place of its label, and its check.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

const _glyph = IconData(0xe000);

List<RawMenuEntry> _entries() => [
  RawMenuEntry(label: 'Rename', leading: const Icon(_glyph), onPressed: () {}),
  RawMenuEntry(
    label: 'Pin',
    labelWidget: const Text('Pin to the top'),
    onPressed: () {},
  ),
  RawMenuEntry(label: 'Muted', checked: true, onPressed: () {}),
  RawMenuEntry(label: 'Archived', checked: false, onPressed: () {}),
];

Future<void> _show(
  WidgetTester tester,
  Widget child, [
  TextDirection direction = TextDirection.ltr,
]) async {
  await tester.pumpWidget(
    NeumorphicApp(
      home: Directionality(
        textDirection: direction,
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Color? _ink(WidgetTester tester, Finder of) => tester
    .widget<RichText>(find.descendant(of: of, matching: find.byType(RichText)))
    .text
    .style
    ?.color;

// The icons in the row that says [words].
int _icons(WidgetTester tester, String words) => find
    .descendant(
      of: find.ancestor(of: find.text(words), matching: find.byType(Row)).first,
      matching: find.byType(Icon),
    )
    .evaluate()
    .length;

void _check(WidgetTester tester, {bool rtl = false}) {
  final glyph = find.byIcon(_glyph), words = find.text('Rename');
  expect(glyph, findsOneWidget);
  final at = tester.getRect(glyph), text = tester.getRect(words);
  expect(
    rtl ? at.left - text.right : text.left - at.right,
    inInclusiveRange(4, 24),
    reason: 'the glyph stands before the words',
  );
  expect(at.center.dy, moreOrLessEquals(text.center.dy, epsilon: 2));
  expect(_ink(tester, glyph), _ink(tester, words));
  expect(find.text('Pin to the top'), findsOneWidget);
  expect(find.text('Pin'), findsNothing);
  expect(_icons(tester, 'Muted'), _icons(tester, 'Archived') + 1);
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a context menu draws its entries, ${direction.name}', (
      tester,
    ) async {
      await _show(
        tester,
        NeumorphicContextMenu(
          menuChildren: _entries(),
          child: const SizedBox(width: 200, height: 80, child: Text('Chat')),
        ),
        direction,
      );
      await tester.tapAt(
        tester.getCenter(find.text('Chat')),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      _check(tester, rtl: direction == TextDirection.rtl);
    });
  }

  testWidgets("a menu bar's menu draws its entries", (tester) async {
    await _show(
      tester,
      NeumorphicMenuBar(
        menus: [
          RawMenuEntry(
            label: 'Chat',
            labelWidget: const Text('This chat'),
            children: _entries(),
          ),
        ],
      ),
    );
    await tester.tap(
      find.textContaining(RegExp('this chat', caseSensitive: false)),
    );
    await tester.pumpAndSettle();
    _check(tester);
  });
}
