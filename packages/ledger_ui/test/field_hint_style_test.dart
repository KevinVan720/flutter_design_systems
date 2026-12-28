// A hint is as large as the words it stands for, also where a style sets them.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  testWidgets('a hint follows the field\'s own type', (tester) async {
    const style = LedgerStyle(
      textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 20)),
    );
    await tester.pumpWidget(
      const LedgerApp(
        currency: 'USD',
        home: Center(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LedgerTextField(
                  labelText: 'Payee',
                  hintText: 'A shop',
                  style: style,
                ),
                LedgerTextArea(
                  labelText: 'Note',
                  hintText: 'What it was',
                  style: style,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final hint in ['A shop', 'What it was']) {
      expect(tester.widget<Text>(find.text(hint)).style!.fontSize, 20);
    }
  });
}
