// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: RetroDesktopApp.new,
    route: (builder) => RetroDesktopPageRoute<void>(builder: builder),
  );
}
