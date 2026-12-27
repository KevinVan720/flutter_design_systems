// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  HyperDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  HyperDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => HyperApp(home: home),
    page: (body) => HyperScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      showNavigation: false,
      body: SafeArea(child: body),
    ),
    overTabBar: (body) => HyperScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: SafeArea(child: body),
    ),
    field: const HyperTextField(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => HyperApp(home: home),
    open: (context, builder) => showHyperBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const HyperTextField(labelText: 'Comment'),
  );
}
