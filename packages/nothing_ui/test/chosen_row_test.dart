// What stands in a chosen row, and the row the arrow keys are at.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:nothing_ui/src/parts/select.dart';

import 'support.dart';

Color _iconInk(WidgetTester tester, NothingIconData icon) {
  final found = find.byWidgetPredicate(
    (w) => w is NothingIcon && w.icon == icon,
  );
  return IconTheme.of(tester.element(found)).color!;
}

double _apart(Color a, Color b) =>
    (a.computeLuminance() - b.computeLuminance()).abs();

void main() {
  for (final theme in [NothingThemeData.light(), NothingThemeData.dark()]) {
    final c = theme.colors;
    final name = c.brightness.name;

    testWidgets('what stands in a chosen row can be read, $name', (
      tester,
    ) async {
      await show(
        tester,
        theme: theme,
        NothingListGroup(
          children: [
            NothingListTile(
              selected: true,
              title: const Text('Hang the signs'),
              subtitle: const Text('Open studio'),
              onTap: () {},
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const NothingTag(label: Text('Late')),
                  NothingIconButton.plain(
                    icon: const NothingIcon(NothingIcons.more),
                    semanticLabel: 'More',
                    onPressed: () {},
                  ),
                  NothingSwitch(value: true, onChanged: (_) {}),
                ],
              ),
            ),
          ],
        ),
      );
      expect(_iconInk(tester, NothingIcons.more), c.onMain);
      final own = NothingTheme.of(tester.element(find.byType(NothingSwitch)))
          .colors;
      expect(own.card, c.main);
      expect(_apart(own.trackOn, own.card), greaterThan(0.4));
      expect(_apart(own.trackOn, own.knobOn), greaterThan(0.4));
      for (final words in ['Open studio', 'Late']) {
        final ink = tester
            .renderObject<RenderParagraph>(find.text(words))
            .text
            .style!
            .color!;
        expect(
          _apart(Color.alphaBlend(ink, c.main), c.main),
          greaterThan(0.18),
          reason: words,
        );
      }
    });

    testWidgets('and in a tree, a table and a rail, $name', (tester) async {
      final folders = NothingTreeController<String>(
        roots: ['Signs', 'Prints'],
        childrenOf: (_) => const [],
      );
      final stock = NothingDataTableController<String>(
        rows: ['Canvas', 'Linen'],
        rowKey: (item) => item,
        columns: const [NothingDataColumn(id: 'name', label: 'Name')],
      );
      addTearDown(folders.dispose);
      addTearDown(stock.dispose);
      await show(
        tester,
        theme: theme,
        width: 700,
        Column(
          children: [
            NothingTree<String>(
              controller: folders,
              labelOf: (folder) => folder,
              iconOf: (_, {required expanded}) =>
                  const NothingIcon(NothingIcons.folder),
            ),
            NothingDataTable<String>(
              controller: stock,
              cellBuilder: (context, item, column) => Text(item),
            ),
            SizedBox(
              height: 300,
              child: NothingNavigationRail(
                extended: true,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                destinations: const [
                  NothingDestination(
                    icon: NothingIcon(NothingIcons.home),
                    label: 'Today',
                    badge: '3',
                  ),
                  NothingDestination(
                    icon: NothingIcon(NothingIcons.settings),
                    label: 'Settings',
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      await tester.tap(find.text('Prints'));
      stock.toggle('Canvas');
      await tester.pumpAndSettle();
      for (final words in ['Prints', 'Canvas', 'Today', '3']) {
        final own = tester.element(find.text(words));
        final ink = tester
            .renderObject<RenderParagraph>(find.text(words))
            .text
            .style!
            .color!;
        final under = tester
            .widgetList<NothingSurface>(
              find.ancestor(
                of: find.text(words),
                matching: find.byType(NothingSurface),
              ),
            )
            .map((piece) => piece.face.fill)
            .firstWhere((fill) => fill.a > 0.1);
        expect(NothingTheme.of(own).colors, isNot(c), reason: words);
        final ground = Color.alphaBlend(under, c.main);
        expect(
          _apart(Color.alphaBlend(ink, ground), ground),
          greaterThan(0.18),
          reason: words,
        );
      }
    });

    testWidgets('a menu opened from a chosen row looks as anywhere, $name', (
      tester,
    ) async {
      await show(
        tester,
        theme: theme,
        NothingListTile(
          selected: true,
          title: const Text('Hang the signs'),
          onTap: () {},
          trailing: NothingMenu(
            entries: [NothingMenuEntry(label: 'Delete', onPressed: () {})],
            builder: (context, anchor) => NothingIconButton.plain(
              icon: const NothingIcon(NothingIcons.more),
              semanticLabel: 'More',
              onPressed: anchor.toggle,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(NothingIconButton));
      await tester.pumpAndSettle();
      expect(NothingTheme.of(tester.element(find.text('Delete'))).colors, c);
    });

    testWidgets('the command the arrow keys are at is a pale pill, $name', (
      tester,
    ) async {
      await show(
        tester,
        theme: theme.copyWith(density: NothingDensity.compact),
        NothingCommandPalette(
          commands: [
            for (final label in ['Today', 'Tasks'])
              NothingCommand(label: label, onPressed: () {}),
          ],
        ),
      );
      final panel = tester.getRect(find.byType(NothingCommandPalette));
      Finder pill(String label) => find.descendant(
        of: find.widgetWithText(NothingMenuRow, label),
        matching: find.byWidgetPredicate(
          (w) => w is NothingSurface && w.face.fill == c.plate,
        ),
      );
      expect(tester.getRect(pill('Today')).left, panel.left + 8);
      expect(tester.getRect(pill('Today')).right, panel.right - 8);
      expect(
        tester.getRect(pill('Today')).top,
        greaterThan(tester.getRect(find.byType(NothingTextField)).bottom),
      );
      expect(pill('Tasks'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(pill('Today'), findsNothing);
      expect(pill('Tasks'), findsOneWidget);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Tasks'))).style.color,
        c.onPlate,
      );
      expect(
        tester
            .widgetList<NothingSurface>(find.byType(NothingSurface))
            .where((piece) => piece.face.focus > 0),
        isEmpty,
      );
    });

    testWidgets('what opens over a dimmed page stands out from it, $name', (
      tester,
    ) async {
      await show(tester, theme: theme, const Text('Page'));
      final page = tester.element(find.text('Page'));
      final Color dimmed = Color.alphaBlend(c.scrim, c.card);
      expect((c.panel.r - dimmed.r).abs(), greaterThan(0.08));
      for (final (label, open) in <(String, void Function())>[
        (
          'Tasks',
          () => showNothingCommandPalette(
            page,
            commands: [NothingCommand(label: 'Tasks', onPressed: () {})],
          ),
        ),
        (
          'Delete',
          () => showNothingActionSheet(
            context: page,
            actions: [NothingSheetAction('Delete', onPressed: () {})],
          ),
        ),
      ]) {
        open();
        await tester.pumpAndSettle();
        expect(
          find.ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate(
              (w) => w is NothingSurface && w.face.fill == c.panel,
            ),
          ),
          findsOneWidget,
          reason: label,
        );
        Navigator.of(page, rootNavigator: true).pop();
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('the arrow keys move a pill in a menu and in a combobox', (
    tester,
  ) async {
    final c = NothingColors.dark;
    await show(
      tester,
      Column(
        children: [
          NothingMenu(
            entries: [
              NothingMenuEntry(label: 'Rename', onPressed: () {}),
              NothingMenuEntry(label: 'Copy', onPressed: () {}),
            ],
            builder: (context, anchor) => NothingButton(
              autofocus: true,
              onPressed: anchor.toggle,
              child: const Text('Open'),
            ),
          ),
          NothingCombobox<String>(
            options: const ['Lisbon', 'London'],
            displayStringForOption: (city) => city,
            onSelected: (_) {},
          ),
        ],
      ),
    );
    Finder pills() => find.byWidgetPredicate(
      (w) => w is NothingSurface && w.face.fill == c.plate,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(pills(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(pills(), findsNothing);

    await tester.tap(find.byType(NothingCombobox<String>));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(pills(), findsOneWidget);
  });

  testWidgets('one row of a select has the pill: where the arrow keys are', (
    tester,
  ) async {
    final c = NothingColors.dark;
    await show(
      tester,
      NothingSelect<String>(
        value: 'Due date',
        items: const [
          NothingSelectItem(value: 'Due date', label: 'Due date'),
          NothingSelectItem(value: 'Priority', label: 'Priority'),
        ],
        onChanged: (_) {},
      ),
    );
    Color fill(String words) => tester
        .widget<NothingSurface>(
          find
              .ancestor(
                of: find.text(words).last,
                matching: find.byType(NothingSurface),
              )
              .first,
        )
        .face
        .fill;
    await tester.tap(find.text('Due date'));
    await tester.pumpAndSettle();
    expect(fill('Due date'), c.plate);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(fill('Priority'), c.plate);
    expect(fill('Due date'), c.disc);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(fill('Due date'), c.plate);
  });

  testWidgets('a row\'s value never touches its words', (tester) async {
    for (final width in [340.0, 402.0, 520.0, 700.0]) {
      await show(
        tester,
        width: width,
        scale: 2,
        const NothingListTile(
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
