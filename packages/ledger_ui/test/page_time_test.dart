// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: ({navigatorKey, builder, home}) => LedgerApp(
      currency: 'EUR',
      navigatorKey: navigatorKey,
      builder: builder,
      home: home,
    ),
    route: (builder) => LedgerPageRoute<void>(builder: builder),
  );
}
