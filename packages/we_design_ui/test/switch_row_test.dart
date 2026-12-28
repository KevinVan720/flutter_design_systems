import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a row with a switch switches wherever it is pressed', (
    tester,
  ) async {
    bool? asked;
    await show(
      tester,
      WeListTile.toggle(
        title: const Text('Reminders'),
        value: false,
        onChanged: (next) => asked = next,
      ),
    );
    await tester.tap(find.text('Reminders'));
    expect(asked, isTrue);
    expect(
      tester.getSemantics(find.byType(WeListTile)),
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
          (open, change) => WeListTile.toggle(
            title: const Text('Wi-Fi'),
            value: true,
            onTap: open,
            onChanged: change,
          ),
        ),
        (
          'a row that opens a page with a switch at its end',
          (open, change) => WeListTile(
            title: const Text('Wi-Fi'),
            trailing: WeSwitch(value: true, onChanged: change),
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
      await tester.tap(find.byType(WeSwitch));
      expect((opened, asked), (1, false));

      // The line between them.
      final line = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == WeColors.dark.line,
        ),
      );
      expect(line.size, const Size(0.5, 24));
      final track = tester.getRect(
        find
            .descendant(
              of: find.byType(WeSwitch),
              matching: find.byType(WeSurface),
            )
            .first,
      );
      expect(track.left - line.right, 16);
      expect(find.text('Wi-Fi'), findsOne);
    });
  }

  testWidgets('the switch keeps the row\'s name for a screen reader', (
    tester,
  ) async {
    await show(
      tester,
      WeListTile.toggle(
        title: const Text('Wi-Fi'),
        value: true,
        onTap: () {},
        onChanged: (_) {},
      ),
    );
    expect(
      tester.getSemantics(find.byType(WeSwitch)),
      isSemantics(label: 'Wi-Fi', hasToggledState: true, isToggled: true),
    );
  });
}
