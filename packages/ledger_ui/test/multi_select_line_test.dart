// The words of a field of several stand where those of a text field do.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  testWidgets('a hint stands as far under its label in both', (tester) async {
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: Center(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LedgerTextField(labelText: 'Payee', hintText: 'A shop'),
                LedgerMultiSelect<String>(
                  labelText: 'Tags',
                  hintText: 'Any tag',
                  options: const ['food', 'rent'],
                  values: const [],
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    double under(String label, String hint) =>
        tester.getCenter(find.text(hint)).dy -
        tester.getCenter(find.text(label)).dy;
    expect(under('TAGS', 'Any tag'), closeTo(under('PAYEE', 'A shop'), 2));
  });
}
