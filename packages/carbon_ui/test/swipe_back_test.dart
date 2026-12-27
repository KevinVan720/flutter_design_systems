// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: CarbonApp.new,
    route: (builder) => CarbonPageRoute<void>(builder: builder),
  );
}
