import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a row with a switch switches wherever it is pressed', (
    tester,
  ) async {
    bool? asked;
    await show(
      tester,
      NothingListTile.toggle(
        title: const Text('Reminders'),
        value: false,
        onChanged: (next) => asked = next,
      ),
    );
    await tester.tap(find.text('Reminders'));
    expect(asked, isTrue);
    expect(
      tester.getSemantics(find.byType(NothingListTile)),
      isSemantics(
        label: 'Reminders',
        hasToggledState: true,
        isToggled: false,
        hasTapAction: true,
      ),
    );
  });

  for (final (name, row)
      in <
        (String, Widget Function(VoidCallback open, ValueChanged<bool> change))
      >[
        (
          'a row that opens a page and has a switch',
          (open, change) => NothingListTile.toggle(
            title: const Text('Wi-Fi'),
            value: true,
            onTap: open,
            onChanged: change,
          ),
        ),
        (
          'a row that opens a page with a switch at its end',
          (open, change) => NothingListTile(
            title: const Text('Wi-Fi'),
            trailing: NothingSwitch(value: true, onChanged: change),
            onTap: open,
          ),
        ),
      ]) {
    testWidgets('$name keeps the two apart', (tester) async {
      var opened = 0;
      bool? asked;
      await show(tester, row(() => opened++, (next) => asked = next));
      await tester.tap(find.text('Wi-Fi'));
      expect((opened, asked), (1, null));
      await tester.tap(find.byType(NothingSwitch));
      expect((opened, asked), (1, false));

      // The line between them, 20 before the switch.
      final line = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == NothingColors.dark.rim,
        ),
      );
      expect(line.size, const Size(1, 26));
      final track = tester.getRect(
        find
            .descendant(
              of: find.byType(NothingSwitch),
              matching: find.byType(NothingSurface),
            )
            .first,
      );
      expect(track.left - line.right, 20);
      expect(find.text('Wi-Fi'), findsOne);
    });
  }

  testWidgets('the switch keeps the row\'s name for a screen reader', (
    tester,
  ) async {
    await show(
      tester,
      NothingListTile.toggle(
        title: const Text('Wi-Fi'),
        value: true,
        onTap: () {},
        onChanged: (_) {},
      ),
    );
    expect(
      tester.getSemantics(find.byType(NothingSwitch)),
      isSemantics(label: 'Wi-Fi', hasToggledState: true, isToggled: true),
    );
  });

  for (final theme in [NothingThemeData.dark(), NothingThemeData.light()]) {
    testWidgets('the main switch of a ${theme.colors.brightness.name} page '
        'stands on a card of its own', (tester) async {
      for (final on in [true, false]) {
        await show(
          tester,
          NothingListTile.toggle(
            title: const Text('Use location'),
            isMain: true,
            value: on,
            onChanged: (_) {},
          ),
          theme: theme,
        );
        final row = tester.getRect(find.byType(NothingListTile));
        expect(
          row.height,
          theme.textTheme.density == NothingDensity.compact ? 56 : 76,
        );
        expect(
          await pixel(tester, row.centerLeft + const Offset(6, 0)),
          isSameColorAs(theme.colors.plate),
        );
        expect(
          DefaultTextStyle.of(tester.element(find.text('Use location')))
              .style
              .color,
          theme.colors.onPlate,
        );
      }
    });
  }
}
