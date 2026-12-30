// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => LedgerApp(currency: 'USD', home: child),
    messageFields: {
      for (final kind in LedgerComposerKind.values)
        'composer, ${kind.name}': (words) =>
            LedgerComposer(controller: words, kind: kind, onSubmitted: () {}),
    },
  );
}
