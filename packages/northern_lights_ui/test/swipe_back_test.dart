// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: AuroraApp.new,
    route: (builder) => AuroraPageRoute<void>(builder: builder),
  );
}
