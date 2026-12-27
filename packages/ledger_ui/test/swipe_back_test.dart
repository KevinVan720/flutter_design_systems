// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: ({navigatorKey, builder, home}) => LedgerApp(
      currency: 'EUR',
      navigatorKey: navigatorKey,
      builder: builder,
      home: home,
    ),
    route: (builder) => LedgerPageRoute<void>(builder: builder),
  );
}
