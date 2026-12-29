// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: HyperApp.new,
    route: (builder) => HyperPageRoute<void>(builder: builder),
  );
}
