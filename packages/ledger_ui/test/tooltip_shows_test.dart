// A tooltip shows under a resting mouse, whatever it holds, and goes when the mouse leaves.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/tooltip.dart';

void main() {
  testTooltip(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    tooltip: (message, child) => LedgerTooltip(message: message, child: child),
    iconButton: (name) => LedgerTooltip(
      message: name,
      child: LedgerIconButton(
        const SizedBox.square(dimension: 20),
        semanticLabel: name,
        onPressed: () {},
      ),
    ),
  );
}
