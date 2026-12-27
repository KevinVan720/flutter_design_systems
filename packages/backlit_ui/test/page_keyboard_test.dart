// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  BacklitDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  BacklitDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => BacklitApp(home: home),
    page: (body) => BacklitScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      showNavigation: false,
      body: body,
    ),
    overTabBar: (body) => BacklitScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    field: const BacklitTextField(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => BacklitApp(home: home),
    open: (context, builder) => showBacklitBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const BacklitTextField(labelText: 'Comment'),
  );
}
