// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: Fluent2App.new,
    route: (builder) => Fluent2PageRoute<void>(builder: builder),
  );
}
