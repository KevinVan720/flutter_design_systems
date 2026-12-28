// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: WeApp.new,
    route: (builder) => WePageRoute<void>(builder: builder),
  );
}
