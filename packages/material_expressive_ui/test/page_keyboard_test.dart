// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  ExpressiveNavItem(SizedBox.square(dimension: 20), Text('Books')),
  ExpressiveNavItem(SizedBox.square(dimension: 20), Text('Settings')),
];

void main() {
  testPageKeyboard(
    app: (home) => ExpressiveApp(home: home),
    page: (body) => ExpressiveScaffold(scroll: false, body: body),
    overTabBar: (body) => ExpressiveAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: ExpressiveScaffold(scroll: false, body: body),
    ),
    field: const ExpressiveTextField(labelText: 'Comment'),
    footerPage: (body, footer) =>
        ExpressiveScaffold(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => ExpressiveApp(home: home),
    open: (context, builder) => showExpressiveBottomSheet<void>(
      context,
      builder: (context) => SingleChildScrollView(child: builder(context)),
    ),
    field: const ExpressiveTextField(labelText: 'Comment'),
  );
}
