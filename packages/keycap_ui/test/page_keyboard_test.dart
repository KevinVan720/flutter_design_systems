// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  KeycapDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  KeycapDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => KeycapApp(home: home),
    page: (body) => KeycapScreen(scroll: false, body: body),
    overTabBar: (body) => KeycapScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: KeycapScreen(scroll: false, body: body),
    ),
    field: const KeycapTextField(labelText: 'Comment'),
    footerPage: (body, footer) => KeycapScreen(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => KeycapApp(home: home),
    open: (context, builder) => showKeycapBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const KeycapTextField(labelText: 'Comment'),
  );
}
