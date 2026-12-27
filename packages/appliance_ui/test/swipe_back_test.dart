// On an iPhone a finger from the screen's start edge takes a page back, as the platform's own pages go.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/swipe_back.dart';

void main() {
  testSwipeBack(
    app: ApplianceApp.new,
    route: (builder) => AppliancePageRoute<void>(builder: builder),
  );
}
