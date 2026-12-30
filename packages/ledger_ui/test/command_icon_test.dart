// A command stands in the search window with its icon and its own words.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCommand;

const _sign = ValueKey('sign');

void main() {
  testWidgets('a command is drawn with its icon and its own words', (
    tester,
  ) async {
    await tester.pumpWidget(
      LedgerApp(
        currency: 'EUR',
        debugShowCheckedModeBanner: false,
        home: Center(
          child: Builder(
            builder: (context) => LedgerButton(
              const Text('Open'),
              onPressed: () => LedgerCommandPalette.show(
                context,
                commands: [
                  RawCommand(
                    label: 'Descale',
                    labelWidget: const Text('Descale the kettle'),
                    leading: const SizedBox.square(key: _sign, dimension: 16),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final sign = tester.getRect(find.byKey(_sign));
    final words = tester.getRect(find.text('Descale the kettle'));
    expect(find.text('Descale'), findsNothing);
    expect(sign.right, lessThan(words.left));
    expect((sign.center.dy - words.center.dy).abs(), lessThan(2));
  });
}
