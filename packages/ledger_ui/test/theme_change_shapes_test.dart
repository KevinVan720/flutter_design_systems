// A theme that changes while the app runs may give a round button corners, or take them away: the button goes from
// the one shape to the other, and every frame between them can be painted.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  const cornered = LedgerStyle(
    borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(6))),
  );
  final book = LedgerThemeData.light();
  final other = book.copyWith(
    components: book.components.copyWith(iconButton: cornered),
  );
  Widget app(LedgerThemeData theme) => LedgerApp(
    theme: theme,
    currency: 'USD',
    home: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LedgerIconButton.outlined(
            const Icon(IconData(0x41)),
            semanticLabel: 'Add',
            onPressed: () {},
          ),
          LedgerIconButton(
            const Icon(IconData(0x42)),
            semanticLabel: 'Bold',
            selected: true,
            onPressed: () {},
          ),
        ],
      ),
    ),
  );

  for (final (name, from, to) in [
    ('gets corners', book, other),
    ('loses its corners', other, book),
  ]) {
    testWidgets('a round button $name as the theme changes', (tester) async {
      await tester.pumpWidget(app(from));
      await tester.pumpAndSettle();
      await tester.pumpWidget(app(to));
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull, reason: 'frame $frame');
      }
    });
  }
}
