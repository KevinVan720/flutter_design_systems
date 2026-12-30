// A chosen row, and the row the arrow keys are at.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:we_design_ui/src/parts/select.dart';

import 'support.dart';

// The rows with a veil: those the pointer or the arrow keys are at.
Finder _veiled() =>
    find.byWidgetPredicate((w) => w is WeSurface && (w.face.veil?.a ?? 0) > 0);

Finder _in(Finder row, Finder what) => find.descendant(of: row, matching: what);

void main() {
  for (final theme in [WeThemeData.light(), WeThemeData.dark()]) {
    final c = theme.colors;
    final name = c.brightness.name;

    testWidgets('a chosen row is grey and keeps its words, $name', (
      tester,
    ) async {
      await show(
        tester,
        theme: theme,
        WeListGroup(
          children: [
            for (final (label, selected) in [('Signs', true), ('Maps', false)])
              WeListTile(selected: selected, title: Text(label), onTap: () {}),
          ],
        ),
      );
      Color ground(String label) => Color.alphaBlend(
        tester
            .widget<WeSurface>(
              find
                  .ancestor(
                    of: find.text(label),
                    matching: find.byType(WeSurface),
                  )
                  .first,
            )
            .face
            .fill,
        c.card,
      );
      Color ink(String label) =>
          DefaultTextStyle.of(tester.element(find.text(label))).style.color!;
      expect(ground('Signs'), Color.alphaBlend(c.line, c.card));
      expect(ground('Maps'), c.card);
      expect(ink('Signs'), ink('Maps'));
    });

    testWidgets('a menu opened from a chosen row looks as anywhere, $name', (
      tester,
    ) async {
      await show(
        tester,
        theme: theme,
        WeListTile(
          selected: true,
          title: const Text('Hang the signs'),
          onTap: () {},
          trailing: WeMenu(
            entries: [WeMenuEntry(label: 'Delete', onPressed: () {})],
            builder: (context, anchor) => WeIconButton(
              icon: const WeIcon(WeIcons.more),
              semanticLabel: 'More',
              onPressed: anchor.toggle,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(WeIconButton));
      await tester.pumpAndSettle();
      final colors = WeTheme.of(tester.element(find.text('Delete'))).colors;
      expect(colors.ink, c.ink);
      expect(colors.accent, c.accent);
    });

    testWidgets('the command the arrow keys are at is grey, $name', (
      tester,
    ) async {
      await show(
        tester,
        theme: theme,
        WeCommandPalette(
          commands: [
            for (final label in ['Today', 'Tasks'])
              WeCommand(label: label, onPressed: () {}),
          ],
        ),
      );
      Finder row(String label) => find.widgetWithText(WeMenuRow, label);
      // Under a finger no row is marked: there is no Return to see it for.
      expect(_in(row('Today'), _veiled()), findsNothing);
      for (final (key, at, other) in const [
        (LogicalKeyboardKey.arrowDown, 'Tasks', 'Today'),
        (LogicalKeyboardKey.arrowUp, 'Today', 'Tasks'),
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(_in(row(at), _veiled()), findsOneWidget);
        expect(_in(row(other), _veiled()), findsNothing);
      }
    });
  }

  testWidgets('the arrow keys move a grey row in a menu and in a combobox', (
    tester,
  ) async {
    await show(
      tester,
      Column(
        children: [
          WeMenu(
            entries: [
              WeMenuEntry(label: 'Rename', onPressed: () {}),
              WeMenuEntry(label: 'Copy', onPressed: () {}),
            ],
            builder: (context, anchor) => WeButton(
              autofocus: true,
              onPressed: anchor.toggle,
              child: const Text('Open'),
            ),
          ),
          WeCombobox<String>(
            options: const ['Lisbon', 'London'],
            displayStringForOption: (city) => city,
            onSelected: (_) {},
          ),
        ],
      ),
    );
    final at = _in(find.byType(WeMenuRow), _veiled());
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(at, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(WeMenuRow), findsNothing);

    await tester.tap(find.byType(WeCombobox<String>));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(at, findsOneWidget);
  });

  testWidgets('a select ticks its choice, and the arrow keys walk past it', (
    tester,
  ) async {
    await show(
      tester,
      WeSelect<String>(
        value: 'Due date',
        items: const [
          WeSelectItem(value: 'Due date', label: 'Due date'),
          WeSelectItem(value: 'Priority', label: 'Priority'),
        ],
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('Due date'));
    await tester.pumpAndSettle();
    Finder row(String label) => find.widgetWithText(WeMenuRow, label);
    final tick = find.byType(WeIcon);
    expect(_in(row('Due date'), tick), findsOneWidget);
    expect(_in(row('Priority'), tick), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(_in(row('Priority'), _veiled()), findsOneWidget);
    expect(_in(row('Due date'), tick), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets("a row's value never touches its words", (tester) async {
    for (final width in [340.0, 402.0, 520.0, 700.0]) {
      await show(
        tester,
        width: width,
        scale: 2,
        const WeListTile(
          title: Text('Objetivo semanal'),
          trailing: Text('20 h 30 min'),
        ),
      );
      final title = tester.renderObject<RenderParagraph>(
        find.text('Objetivo semanal'),
      );
      final words = tester.getRect(find.text('Objetivo semanal'));
      final value = tester.getRect(find.text('20 h 30 min'));
      expect(
        value.top >= words.bottom || value.left - words.left >= 12,
        isTrue,
      );
      expect(
        title.size.width,
        greaterThanOrEqualTo(title.getMinIntrinsicWidth(double.infinity)),
        reason: 'no word is broken at $width',
      );
      if (value.top < words.bottom) {
        expect(value.left, greaterThanOrEqualTo(words.right + 12));
      }
    }
  });
}
