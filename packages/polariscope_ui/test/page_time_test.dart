// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: PolariscopeApp.new,
    route: (builder) => PolariscopePageRoute<void>(builder: builder),
  );
}
