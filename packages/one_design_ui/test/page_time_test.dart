// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: OneApp.new,
    route: (builder) => OnePageRoute<void>(builder: builder),
  );

  group('one that fades with motion too:', () {
    testPageTime(
      app: OneApp.new,
      route: (builder) => OnePageRoute<void>.fade(builder: builder),
    );
  });
}
