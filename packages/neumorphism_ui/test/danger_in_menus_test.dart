// An entry that destroys something is in the danger colour, words and glyph, in a
// menu, a menu of commands and on an action sheet alike: it was in the words'
// own ink, and only its mark told it from the rest.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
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

  Color inkOf(WidgetTester tester, String words) => tester
      .widget<RichText>(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == words,
        ),
      )
      .text
      .style!
      .color!;

  for (final brightness in Brightness.values) {
    testWidgets(
      'a destructive entry is in the danger colour, ${brightness.name}',
      (tester) async {
        await show(tester, brightness: brightness);
        final c = NeumorphicTheme.of(page).colors;
        showNeumorphicMenu<int>(
          page,
          anchor: const Rect.fromLTWH(340, 100, 40, 40),
          items: const [
            NeumorphicMenuItem(0, label: Text('Pause')),
            NeumorphicMenuItem(
              1,
              label: Text('Delete chat'),
              icon: Icon(NeumorphicGlyphs.trash2),
              danger: true,
            ),
            NeumorphicMenuItem(
              2,
              label: Text('Delete all'),
              danger: true,
              enabled: false,
            ),
          ],
        ).ignore();
        await tester.pumpAndSettle();
        expect(inkOf(tester, 'Pause'), c.text);
        expect(inkOf(tester, 'Delete chat'), c.danger);
        expect(inkOf(tester, 'Delete all'), c.textTertiary);
        expect(
          IconTheme.of(tester.element(find.byIcon(NeumorphicGlyphs.trash2)))
              .color,
          c.danger,
        );
      },
    );
  }

  testWidgets('a menu of commands and an action sheet say it so too', (
    tester,
  ) async {
    await tester.pumpWidget(
      NeumorphicApp(
        home: Column(
          children: [
            NeumorphicContextMenu(
              menuChildren: [
                RawMenuEntry(label: 'Pause', onPressed: () {}),
                RawMenuEntry(
                  label: 'Delete chat',
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
              child: const SizedBox(
                width: 200,
                height: 100,
                child: Text('Chat'),
              ),
            ),
            NeumorphicActionSheet<int>(
              actions: const [
                NeumorphicActionSheetAction(0, label: Text('Move it')),
                NeumorphicActionSheetAction(
                  1,
                  label: Text('Cancel it'),
                  destructive: true,
                ),
              ],
              onSelected: (_) {},
            ),
          ],
        ),
      ),
    );
    await tester.tapAt(
      tester.getCenter(find.text('Chat')),
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
    final c = NeumorphicTheme.of(tester.element(find.text('Chat'))).colors;
    expect(inkOf(tester, 'Pause'), c.text);
    expect(inkOf(tester, 'Delete chat'), c.danger);
    expect(inkOf(tester, 'Move it'), c.text);
    expect(inkOf(tester, 'Cancel it'), c.danger);
  });
}
