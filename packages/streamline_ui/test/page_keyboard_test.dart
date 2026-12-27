// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  StreamlineDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  StreamlineDestination(
    icon: SizedBox.square(dimension: 20),
    label: 'Settings',
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => StreamlineApp(home: home),
    page: (body) => StreamlineScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      showNavigation: false,
      body: body,
    ),
    overTabBar: (body) => StreamlineScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    field: const StreamlineTextField(label: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => StreamlineApp(home: home),
    open: (context, builder) => showStreamlineBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const StreamlineTextField(label: 'Comment'),
  );
}
