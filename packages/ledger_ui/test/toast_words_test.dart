// All toasts have one width, a short one too.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => LedgerApp(currency: 'USD', home: home),
    show: (context, message, action) => LedgerToast.show(
      context,
      message,
      actionLabel: action,
      onActionPressed: () {},
    ),
    oneWidth: (window) => true,
  );
}
