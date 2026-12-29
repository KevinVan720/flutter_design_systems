// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: ApplianceApp.new,
    route: (builder) => AppliancePageRoute<void>(builder: builder),
  );
}
