// A finger from the screen's start edge takes a page back, on an iPhone and on an Android phone.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: HyperApp.new,
    route: (builder) => HyperPageRoute<void>(builder: builder),
    onAndroid: true,
  );
}
