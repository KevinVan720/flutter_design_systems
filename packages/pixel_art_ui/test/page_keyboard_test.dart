// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  PixelDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  PixelDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => PixelApp(home: home),
    page: (body) => PixelScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      showNavigation: false,
      body: body,
    ),
    overTabBar: (body) => PixelScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    field: const PixelTextField(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => PixelApp(home: home),
    open: (context, builder) => showPixelBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const PixelTextField(labelText: 'Comment'),
  );
}
