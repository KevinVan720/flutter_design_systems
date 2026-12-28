// A long hint stays in an empty text field.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    field: (hint, minLines, maxLines) =>
        LedgerTextField(hintText: hint, minLines: minLines, maxLines: maxLines),
  );
}
