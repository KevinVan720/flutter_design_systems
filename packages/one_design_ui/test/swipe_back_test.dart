// A finger from the screen's edge takes a page back: on an iPhone the page goes with it, on an Android phone it gets
// smaller where it is.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: OneApp.new,
    route: (builder) => OnePageRoute<void>(builder: builder),
    onAndroid: true,
  );
}
