// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  CarbonDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  CarbonDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => CarbonApp(home: home),
    page: (body) => CarbonScreen(scroll: false, body: body),
    overTabBar: (body) => CarbonScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: CarbonScreen(scroll: false, body: body),
    ),
    field: const CarbonTextField(labelText: 'Comment'),
    footerPage: (body, footer) => CarbonScreen(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => CarbonApp(home: home),
    open: (context, builder) => showCarbonBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const CarbonTextField(labelText: 'Comment'),
  );
}
