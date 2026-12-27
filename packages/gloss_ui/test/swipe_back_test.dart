// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: GlossApp.new,
    route: (builder) => GlossPageRoute<void>(builder: builder),
  );
}
