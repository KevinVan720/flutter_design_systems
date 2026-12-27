// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: ExpressiveApp.new,
    route: (builder) => ExpressivePageRoute<void>(builder: builder),
  );
}
