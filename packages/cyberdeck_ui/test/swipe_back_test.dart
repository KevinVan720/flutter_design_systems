// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: CyberdeckApp.new,
    route: (builder) => CyberdeckPageRoute<void>(builder: builder),
  );
}
