// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  WeDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  WeDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => WeApp(home: home),
    page: (body) => WeScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      showNavigation: false,
      body: SafeArea(child: body),
    ),
    overTabBar: (body) => WeScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: SafeArea(child: body),
    ),
    field: const WeTextField(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => WeApp(home: home),
    open: (context, builder) => showWeBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const WeTextField(labelText: 'Comment'),
  );
}
