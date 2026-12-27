// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: KeycapApp.new,
    route: (builder) => KeycapPageRoute<void>(builder: builder),
  );
}
