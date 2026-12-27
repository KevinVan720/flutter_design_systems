// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: TermApp.new,
    route: (builder) => TermPageRoute<void>(builder: builder),
  );
}
