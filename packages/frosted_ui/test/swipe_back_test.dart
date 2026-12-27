// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: FrostedApp.new,
    route: (builder) => FrostedPageRoute<void>(builder: builder),
  );
}
