// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  NothingDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  NothingDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => NothingApp(home: home),
    page: (body) => NothingScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      showNavigation: false,
      body: SafeArea(child: body),
    ),
    overTabBar: (body) => NothingScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: SafeArea(child: body),
    ),
    field: const NothingTextField(labelText: 'Comment'),
  );

  testSheetKeyboard(
    app: (home) => NothingApp(home: home),
    open: (context, builder) => showNothingBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const NothingTextField(labelText: 'Comment'),
  );
}
