// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  Fluent2NavItem(SizedBox.square(dimension: 20), 'Books'),
  Fluent2NavItem(SizedBox.square(dimension: 20), 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => Fluent2App(home: home),
    page: (body) => Fluent2Scaffold(scroll: false, body: body),
    overTabBar: (body) => Fluent2AppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: Fluent2Scaffold(scroll: false, body: body),
    ),
    field: Fluent2TextField(semanticLabel: 'Comment', onChanged: (_) {}),
    footerPage: (body, footer) => Fluent2Scaffold(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => Fluent2App(home: home),
    open: (context, builder) => showFluent2BottomSheet<void>(
      context,
      builder: (context) => Fluent2BottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    field: Fluent2TextField(semanticLabel: 'Comment', onChanged: (_) {}),
  );
}
