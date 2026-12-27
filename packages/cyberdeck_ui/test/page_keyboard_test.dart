// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  CyberdeckDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Books'),
  ),
  CyberdeckDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => CyberdeckApp(home: home),
    page: (body) => CyberdeckScreen(scroll: false, body: body),
    overTabBar: (body) => CyberdeckScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: CyberdeckScreen(scroll: false, body: body),
    ),
    field: const CyberdeckTextField(labelText: 'Comment'),
    footerPage: (body, footer) => CyberdeckScreen(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => CyberdeckApp(home: home),
    open: (context, builder) => showCyberdeckBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const CyberdeckTextField(labelText: 'Comment'),
  );
}
