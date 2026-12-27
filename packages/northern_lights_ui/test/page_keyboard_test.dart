// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  AuroraDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  AuroraDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => AuroraApp(home: home),
    page: (body) => AuroraScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      showNavigation: false,
      body: body,
    ),
    overTabBar: (body) => AuroraScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    field: const AuroraTextField(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => AuroraApp(home: home),
    open: (context, builder) => showAuroraBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const AuroraTextField(labelText: 'Comment'),
  );
}
